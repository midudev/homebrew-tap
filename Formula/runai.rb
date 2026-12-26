class Runai < Formula
  desc "Find and run local AI models that fit your hardware"
  homepage "https://canirun.ai/"
  url "https://github.com/midudev/canirun.ai/releases/download/runai-v0.3.0/runai-source.tar.gz"
  sha256 "65249017ad45b4a46f6fcd7c9283ea581d255033a8cad70aa710c7aceca54595"

  depends_on "pnpm" => :build
  depends_on "bun"

  on_macos do
    on_arm do
      depends_on "cmake" => :build
      depends_on "node" => :build

      # The prebuilt Metal binding lacks the Inkling 2 and Qwen4 tokenizers.
      resource "llama.cpp" do
        url "https://github.com/ggml-org/llama.cpp/archive/refs/tags/v1.2.0.tar.gz"
        sha256 "37b7738ab4410424bc0534720c39b9cfd0157f2ee99f971b2428f512c386f895"
      end
    end
  end

  def install
    # Exclude the Astro app while retaining the CLI's frozen dependency graph.
    root = JSON.parse((buildpath/"package.json").read)
    (buildpath/"package.json").atomic_write JSON.generate(root.slice("name", "private", "packageManager"))
    inreplace "pnpm-lock.yaml", %r{^  \.:\n    dependencies:.*?(?=^  packages/compatibility:)}m, "  .: {}\n\n"
    system "pnpm", "install", "--prod", "--frozen-lockfile", "--ignore-scripts", "--config.node-linker=hoisted"

    # Let GitHub handle version checks and Homebrew handle installation.
    inreplace "packages/runai/src/commands/update.ts" do |s|
      s.gsub! %r{curl -fsSL https://canirun.ai/runai/install.sh \| bash}, "brew upgrade midudev/tap/runai"
      s.gsub! "This is a source checkout. Reinstall using the verified release installer:", "Upgrade with Homebrew:"
    end

    metal = OS.mac? && Hardware::CPU.arm?
    if metal
      binding_dir = buildpath/"node_modules/node-llama-cpp"
      source = binding_dir/"llama"
      llama = resource("llama.cpp")
      llama.stage source/"llama.cpp"
      # Use the binding's own GGUF metadata patch for virtual tensor sizing.
      cd source/"llama.cpp" do
        system "patch", "-p1", "-i", source/"patches/PR-22566.diff"
      end
      # Adapt node-llama-cpp 3.22.4 to the upstream Jinja object and string accessors.
      inreplace source/"addon/AddonJinjaRenderer.cpp" do |s|
        s.gsub! "converted->unordered.reserve", "converted->key_index.reserve"
        s.gsub! "value->val_str.parts", "value->as_string().parts"
      end
      system "cmake", "-S", source, "-B", "build", *std_cmake_args,
                      "-DCMAKE_JS_INC=#{formula_opt_include("node")}/node",
                      "-DCMAKE_SHARED_LINKER_FLAGS=-undefined dynamic_lookup",
                      "-DCMAKE_CXX_STANDARD=20", "-DBUILD_SHARED_LIBS=OFF", "-DGGML_NATIVE=ON",
                      "-DGGML_METAL=ON", "-DGGML_METAL_EMBED_LIBRARY=ON", "-DGGML_OPENMP=OFF",
                      "-DLLAMA_OPENSSL=OFF", "-DGGML_CCACHE=OFF"
      system "cmake", "--build", "build", "--target", "llama-addon"
      # node-llama-cpp looks in its own bins directory before optional platform packages.
      target = binding_dir/"bins/mac-arm64-metal"
      target.install "build/llama-addon.node"
      target.install source/"llama.cpp/LICENSE" => "LICENSE-llama.cpp"
      prebuilt = buildpath/"node_modules/@node-llama-cpp/mac-arm64-metal/bins/mac-arm64-metal"
      metadata = JSON.parse((prebuilt/"_nlcBuildMetadata.json").read)
      metadata["buildOptions"]["llamaCpp"]["release"] = "v#{llama.version}"
      (target/"_nlcBuildMetadata.json").write JSON.generate(metadata)
      rm_r source/"llama.cpp"
    end

    entry = libexec/"packages/runai/dist/cli.js"
    system "bun", "build", "packages/runai/src/cli.ts", "--target", "bun", "--conditions", "source",
                  "--define", "RUNAI_LLAMA_12=#{metal}",
                  "--external", "node-llama-cpp", "--external", "@clack/prompts", "--external", "fast-string-width",
                  "--outfile", entry
    # Workspace packages are now embedded in the bundle.
    rm_r %w[node_modules/@canirun node_modules/.bin node_modules/.pnpm]
    libexec.install "node_modules"
    (bin/"runai").write <<~SH
      #!/bin/bash
      export NODE_LLAMA_CPP_SKIP_DOWNLOAD=true
      exec "#{formula_opt_bin("bun")}/bun" "#{entry}" "$@"
    SH
    bin.install_symlink "runai" => "run-ai"
  end

  test do
    ENV["RUNAI_TELEMETRY_DISABLED"] = "1"
    ENV["RUNAI_UPDATE_CHECK"] = "0"
    assert_equal "runai #{version}", shell_output("#{bin}/runai --version").strip
    models = JSON.parse(shell_output("#{bin}/run-ai browse qwen --json"))
    refute_empty models.fetch("matches")
    if OS.mac? && Hardware::CPU.arm?
      inkling = JSON.parse(shell_output("#{bin}/runai browse inkling-2-mini --json")).fetch("matches").first
      assert_equal "IQ4_NL", inkling.fetch("quant")
      assert_equal "2026-11", inkling.fetch("releaseDate")
      assert_operator inkling.fetch("intelligenceIndex"), :>, 0
      assert_match "llama.cpp v1.2.0", shell_output("#{bin}/runai doctor --json")
    end
  end
end
