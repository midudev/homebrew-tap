class Runai < Formula
  desc "Find and run local AI models that fit your hardware"
  homepage "https://canirun.ai/"
  url "https://github.com/midudev/canirun.ai/releases/download/runai-v0.3.1/runai-source.tar.gz"
  sha256 "2c126e88eb6d4b59b988e61fa5476894deb6a952d784143e2b8f3cae8a567b7e"

  depends_on "cmake" => :build
  depends_on "node" => :build

  # runai needs Bun 1.5, which homebrew/core does not ship yet. Keep a private copy.
  resource "bun" do
    on_macos do
      on_arm do
        url "https://github.com/oven-sh/bun/releases/download/bun-v1.5.0/bun-darwin-aarch64.zip"
        sha256 "f194c2c97c18cf3b1e55b5be86bcc6f31d8fb614e196da266986df44027e6e67"
      end
      on_intel do
        url "https://github.com/oven-sh/bun/releases/download/bun-v1.5.0/bun-darwin-x64-baseline.zip"
        sha256 "4a680c67c2534ead464546ef32f541a74de6559790ff9876e029e937d0dfc4ec"
      end
    end
    on_linux do
      on_arm do
        url "https://github.com/oven-sh/bun/releases/download/bun-v1.5.0/bun-linux-aarch64.zip"
        sha256 "24f0230bcb70747cf48920197a22ba4e057d67636381a3a764b6a77f7062f159"
      end
      on_intel do
        url "https://github.com/oven-sh/bun/releases/download/bun-v1.5.0/bun-linux-x64-baseline.zip"
        sha256 "95e57eecbe15d4570b0353bad0e9eee33656c8a4e533aee867781adbe2da701d"
      end
    end
  end

  resource "llama.cpp" do
    url "https://github.com/ggml-org/llama.cpp/archive/refs/tags/v1.2.0.tar.gz"
    sha256 "37b7738ab4410424bc0534720c39b9cfd0157f2ee99f971b2428f512c386f895"
  end

  def install
    resource("bun").stage { (libexec/"bin").install "bun" }
    ENV.prepend_path "PATH", libexec/"bin"

    # Install only the CLI's dependency graph, with the versions pinned in the lockfile.
    # The 0.3.1 source ships a pnpm lockfile, which Bun converts without changing versions.
    system "bun", "install", "--lockfile-only", "--ignore-scripts" unless File.exist?("bun.lock")
    system "bun", "install", "--production", "--ignore-scripts", "--linker", "hoisted",
                  "--filter", "@canirun/runai"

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
    rm_r %w[node_modules/@canirun node_modules/.bin]
    libexec.install "node_modules"
    (bin/"runai").write <<~SH
      #!/bin/bash
      export NODE_LLAMA_CPP_SKIP_DOWNLOAD=true
      exec "#{libexec}/bin/bun" "#{entry}" "$@"
    SH
    bin.install_symlink "runai" => "run-ai"
  end

  test do
    ENV["RUNAI_TELEMETRY_DISABLED"] = "1"
    ENV["RUNAI_UPDATE_CHECK"] = "0"
    assert_equal "1.5.0", shell_output("#{libexec}/bin/bun --version").strip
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
