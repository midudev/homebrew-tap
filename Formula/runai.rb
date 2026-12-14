class Runai < Formula
  desc "Find and run local AI models that fit your hardware"
  homepage "https://canirun.ai/"
  url "https://github.com/midudev/canirun.ai/releases/download/runai-v0.2.4/runai-source.tar.gz"
  sha256 "3770a3883c2e72f60b1bd6c55322127754add7d25d8af2b5c12aa28d74de1079"

  depends_on "pnpm" => :build
  depends_on "bun"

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
  end
end
