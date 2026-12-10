class Vade < Formula
  desc "Exact LLM inference from scratch in Rust (macOS Apple Silicon CLI)"
  homepage "https://vade.lol"
  url "https://dl.vade.lol/vade/main/vade-0.4.0-58ac4d7-macos-arm64.tar.gz"
  version "0.4.0"
  sha256 "15c8af087fa0b0202a05b9e22d9ea1cd1022abe1c8852589c86466d08c82e97d"

  depends_on :macos
  depends_on arch: :arm64

  def install
    bin.install "vade"
    bin.install "vade-harness"
    doc.install "README-BUNDLE", "THIRD-PARTY-NOTICES.txt", "MANIFEST"
  end

  def caveats
    <<~EOS
      This installs the macOS Apple Silicon Vade CLI and harness (v0.4.0).
      To install GPU inference on Linux (DGX Spark or Blackwell GPUs), run:
        curl -fsSL https://vade.lol/install.sh | sh

      Docs: https://vade.lol/docs/
    EOS
  end

  test do
    assert_match "0.4.0", shell_output("#{bin}/vade --version")
  end
end
