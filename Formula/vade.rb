class Vade < Formula
  desc "Exact LLM inference from scratch in Rust (macOS Apple Silicon CLI)"
  homepage "https://vade.lol"
  url "https://dl.vade.lol/vade/main/vade-0.4.2-e5c9504-macos-arm64.tar.gz"
  version "0.4.2"
  sha256 "b0f0516e9e9269c09a689d50e1065cc9040661f16e0063a69b182f3269a9b734"

  depends_on :macos
  depends_on arch: :arm64

  def install
    bin.install "vade"
    bin.install "vade-harness"
    doc.install "README-BUNDLE", "THIRD-PARTY-NOTICES.txt", "MANIFEST"
  end

  def caveats
    <<~EOS
      This installs the macOS Apple Silicon Vade CLI and harness (v0.4.2).
      To install GPU inference on Linux (DGX Spark, RTX PRO 6000, RTX 5090, B200, B300, or H100), run:
        curl -fsSL https://vade.lol/install.sh | sh

      Docs: https://vade.lol/docs/
    EOS
  end

  test do
    assert_match "0.4.2", shell_output("#{bin}/vade --version")
  end
end
