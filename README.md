# Homebrew Tap for Vade 2.0

Vade 2.0 is a closed-source, standalone Rust LLM inference engine (Rust `std` only, with no third-party crates, Docker, Python, or `sudo`). It serves untouched official weights with identical raw token IDs across repeats, batch sizes, prefix caching, drafting, and multi-GPU runs.

## Vade 2.0 Model Lineup

- **DeepSeek-V4.1-Flash 763B** (4x DGX Spark)
- **Inkling 2 Mini** (1x DGX Spark / single discrete Blackwell; multi-Spark Inkling and Inkling 2 Small move to Vade 2.0.1)
- **Qwen4-35B-A3B** (1 to 4 DGX Sparks + discrete Blackwell)
- **Qwen3.8 Flash-Next** (1 to 2 DGX Sparks)
- **olmOCR 2 preview** (`vade ocr` on 1x DGX Spark)

## Install on macOS (Apple Silicon Controller)

This Homebrew tap ships the **macOS Apple Silicon (arm64, macOS 14.0 Sonoma or newer)** remote controller bundle (`vade`, `vade-harness`, and `vade-gateway`). Use it on your Mac to manage Linux NVIDIA Blackwell GPU servers over SSH, run `vade chat`, and operate local gateways. Local Apple Silicon Metal GPU serving is not included in Vade 2.0.

Install directly:

```bash
brew install wappy-x/tap/vade
```

Or tap first, then install:

```bash
brew tap wappy-x/tap
brew install vade
```

Upgrade to the latest release:

```bash
brew update
brew upgrade vade
```

Uninstall:

```bash
brew uninstall vade
```

Verify the installation:

```bash
vade --version
vade --help
vade-harness setup --help
vade-gateway replay --help
```

Install the matching Vade 2.0 release on each Linux GPU host below before connecting from your Mac (for example via `vade up --sparks ...`).

## Install on Linux GPU Servers

Linux GPU nodes use the official `curl` installer instead of Homebrew. Each NVIDIA Blackwell GPU architecture ships a dedicated sealed CUDA build, and the installer checks GPU compute capability, NVIDIA driver (CUDA 13.0+), glibc compatibility, and SHA-256 checksums before unpacking.

Supported NVIDIA Blackwell GPUs on Linux in Vade 2.0:

- **DGX Spark (GB10)** (`linux-aarch64-gb10`, 1 to 8 Sparks over direct RDMA)
- **RTX 5090 & RTX PRO 6000** (`linux-x86_64-sm120a`)

Datacenter B200 and B300 bundles move to the post-2.0 enterprise roadmap.

Run on each Linux GPU machine:

```bash
curl -fsSL https://vade.lol/install.sh | sh
```

## SHA-256 Verification

Every Vade 2.0 release tarball is pinned by SHA-256 in this formula (`Formula/vade.rb`), in the release `SHA256SUMS` file on `dl.vade.lol`, and inside each bundle's `MANIFEST` file.

Before running the Linux `curl` installer, you can verify its SHA-256 against the published checksum file:

```bash
curl -fsSL https://vade.lol/install.sh -o vade-install.sh
curl -fsSL https://dl.vade.lol/install.sh.sha256
shasum -a 256 vade-install.sh
```

Published release checksums for every target are listed in the changelog.

## Links

- Website: https://vade.lol
- Docs: https://vade.lol/docs/
- Models: https://vade.lol/docs/models/
- Changelog: https://vade.lol/changelog/
