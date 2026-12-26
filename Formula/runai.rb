class Runai < Formula
  desc "Find and run local AI models that fit your hardware"
  homepage "https://canirun.ai/"
  url "https://github.com/midudev/canirun.ai/releases/download/runai-v0.3.1/runai-source.tar.gz"
  sha256 "2c126e88eb6d4b59b988e61fa5476894deb6a952d784143e2b8f3cae8a567b7e"

  depends_on "cmake" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build
  depends_on "bun"

  resource "llama.cpp" do
    url "https://github.com/ggml-org/llama.cpp/archive/refs/tags/v1.2.0.tar.gz"
    sha256 "37b7738ab4410424bc0534720c39b9cfd0157f2ee99f971b2428f512c386f895"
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

    # Use the same reviewed source, binding patch and loader as the npm release.
    ENV["RUNAI_LLAMA_ARCHIVE"] = resource("llama.cpp").cached_download.to_s
    ENV["RUNAI_NODE_INCLUDE"] = (formula_opt_include("node")/"node").to_s
    system "bun", "packages/runai/scripts/build-native.ts"
    # Drop the binding's old source bundle and describe only the installed runtime.
    native = JSON.parse((buildpath/"packages/runai/native.json").read)
    llama = buildpath/"node_modules/node-llama-cpp/llama"
    rm llama/"gitRelease.bundle"
    (llama/"binariesGithubRelease.json").atomic_write JSON.generate(release: native.fetch("release"))
    (llama/"llama.cpp.info.json").atomic_write JSON.generate(
      tag: native.fetch("release"), llamaCppGithubRepo: native.fetch("repository"),
    )

    entry = libexec/"packages/runai/dist/cli.js"
    system "bun", "build", "packages/runai/src/cli.ts", "--target", "bun", "--conditions", "source",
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
    inkling = JSON.parse(shell_output("#{bin}/runai browse inkling-2-mini --json")).fetch("matches").first
    assert_equal "IQ4_NL", inkling.fetch("quant")
    assert_equal "2026-11", inkling.fetch("releaseDate")
    assert_operator inkling.fetch("intelligenceIndex"), :>, 0
    assert_match "llama.cpp v1.2.0", shell_output("#{bin}/runai doctor --json")
    refute_path_exists libexec/"node_modules/@node-llama-cpp"
    refute_path_exists libexec/"node_modules/node-llama-cpp/llama/gitRelease.bundle"
  end
end
