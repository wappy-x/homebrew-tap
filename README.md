# Homebrew Tap for Vade 2.3.0

Vade 2.3.0 is a standalone pure-Rust LLM inference engine built on Rust `std` only (no third-party crates, Docker, Python, or `sudo`). It serves untouched official checkpoints with bit-exact raw token IDs across repeats, batch sizes, prefix caching, speculative drafting, and multi-GPU runs.

## What Is New in Vade 2.3.0

- **Model-recommended sampling defaults:** Requests that omit `temperature` (or pass `null`) use the checkpoint's `generation_config.json` over family defaults, with `reasoning_effort` set to `high` and a deterministic request-derived seed.
- **Byte-exact legacy greedy path:** Explicit `temperature: 0` preserves the v2.2.0 greedy output token for token.
- **Default port `18080`**. Use `127.0.0.1:18080` for a local server or a managed cluster. When running a separate gateway on the same machine, give it another port such as `18081`.
- **SHA-256 pinned installer:** Linux installs verify the installer checksum and refuse bare shell pipes.

## Supported Models in Vade 2.3.0

| Model | Target Hardware |
| --- | --- |
| **DeepSeek-V4.1-Flash** | 4x DGX Spark (GB10) |
| **Inkling 2 Mini** | One DGX Spark, or a Linux PC with an RTX 5090 or RTX PRO 6000 Blackwell (`--context 4096` for a short request) |
| **Inkling 2 Small** | 4x DGX Spark (GB10) only |
| **Qwen4-35B-A3B** | FP8 on 1, 2, or 4 DGX Sparks; NVFP4 on 1 DGX Spark only |
| **Qwen3.8 Flash-Next** | 1 to 2 DGX Sparks |
| **olmOCR 2 preview** (`vade ocr`) | 1x DGX Spark |

## Install on macOS (Apple Silicon Controller)

This tap ships the **macOS Apple Silicon (`arm64`, macOS 14.0 Sonoma or newer)** remote controller bundle (`vade`, `vade-harness`, and `vade-gateway`). Your Mac acts as the SSH controller for Linux NVIDIA Blackwell GPU servers and exposes the local API tunnel on `127.0.0.1:18080`. Local Apple Silicon Metal GPU serving is not included in Vade 2.3.

Install:

```bash
brew install wappy-x/tap/vade
```

Upgrade:

```bash
brew update && brew upgrade vade
```

Uninstall:

```bash
brew uninstall vade
```

Verify:

```bash
vade --version
vade --help
vade-harness setup --help
vade-gateway replay --help
```

### Start a 4-Spark Cluster From Your Mac Controller

[Install Vade on every Spark](#install-and-run-on-linux-nvidia-blackwell-gpu-servers). Run `vade pull deepseek` on each Spark with about 510 GB free per host. Homebrew supplies the controller only (skip `vade setup` for preinstalled Sparks). Use your four passwordless SSH aliases in cable order on the Mac:

```bash
vade cable --hosts spark-a,spark-b,spark-c,spark-d &&
vade up deepseek --sparks spark-a,spark-b,spark-c,spark-d
```

Wait for the command to return. The controller opens the detached tunnel on `127.0.0.1:18080`. Run `vade chat --direct --thinking off --prompt "Say hello."` on the Mac, and stop the cluster with `vade down`.

## Install and Run on Linux NVIDIA Blackwell GPU Servers

Linux GPU servers use the SHA-256 pinned installer instead of Homebrew. Each Blackwell target ships a dedicated sealed CUDA build verified at install time for GPU compute capability, CUDA 13.0+ driver, glibc compatibility, and archive SHA-256.

Supported Linux targets in Vade 2.3.0:

- **DGX Spark (GB10):** `linux-aarch64-gb10` (Ubuntu 24.04 or later; 1 to 4 Sparks over direct RDMA; Inkling 2 Small runs on 4 Sparks)
- The Linux PC installer selects `linux-x86_64-sm120a` for an **RTX 5090 or RTX PRO 6000 Blackwell**. The RTX 5090 test used `Inkling 2 Mini` at `--context 4096` and `vade-v2-verify` with `Inkling 2 Mini` at 512 tokens.

Check that `nvidia-smi` shows an idle GPU and a driver supporting CUDA 13.0 or later (on a PC, confirm `x86-64-v3`, compatible glibc, and the supported GPU at index 0). Compare the pin below with the [independent release record](https://vade.lol/changelog/#v2-3-0-files), then download, verify SHA-256, and install on each Linux GPU server:

```bash
(
  set -eu
  umask 077
  for tool in curl mktemp sh; do
    command -v "$tool" >/dev/null || { echo "Install $tool first." >&2; exit 1; }
  done
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/vade.XXXXXXXX") || exit 1
  trap 'rm -f "$tmp/vade-install.sh"; rmdir "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM
  cd "$tmp" || exit 1
  curl -qfsSL --proto '=https' --proto-redir '=https' --max-time 60 --max-filesize 1048576 \
    https://dl.vade.lol/vade/main/install-2.3.0.sh -o vade-install.sh || exit 1
  pin=efc8b21a237b1dd2732a950e1bd97b5f6d99c54072b6306becc1ec3f89e8bae1
  if command -v sha256sum >/dev/null; then
    printf '%s  vade-install.sh\n' "$pin" | sha256sum -c - || exit 1
  elif command -v shasum >/dev/null; then
    printf '%s  vade-install.sh\n' "$pin" | shasum -a 256 -c - || exit 1
  else
    echo "Install sha256sum or shasum first." >&2
    exit 1
  fi
  VADE_INSTALLER_SHA256="$pin" sh vade-install.sh
)
```

After installation, run `export PATH="${VADE_HOME:-$HOME/.vade}/bin:$PATH"` in each Linux shell and confirm `vade --version`. The installer may suggest Inkling 2 Mini. Run only the download command for the model you chose.

### Quick Start on a Linux RTX 5090 or RTX PRO 6000 Blackwell PC

`vade up` runs in the foreground on Linux. Keep Terminal 1 open while serving, and send requests from Terminal 2.

Use Terminal 1 to download and serve Inkling 2 Mini. A 4,096-token context is enough for this text request. Coding chat needs at least 8,192 tokens.

```bash
vade pull inkling && vade up inkling --context 4096
```

Once Terminal 1 reports `VADE2_SERVE_READY`, send a request in Terminal 2 on the same host (omit `"model"` so the active loaded model answers):

```bash
curl -qfsSN http://127.0.0.1:18080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","content":"Say hello."}],"enable_thinking":false,"max_tokens":64,"stream":true}'
```

Look for `delta.content`. Omit sampling fields for model-recommended settings and a request-derived seed, or add `"temperature": 0` for greedy decoding. For a remote PC, keep `ssh -N -o ExitOnForwardFailure=yes -L 127.0.0.1:18080:127.0.0.1:18080 gpu-host` open on your Mac and run the `curl` request in another Mac terminal. Stop the Linux server with Ctrl+C.

## SHA-256 Verification

- `Formula/vade.rb` pins the SHA-256 of the **macOS Apple Silicon controller archive** only.
- `https://dl.vade.lol/vade/main/SHA256SUMS` publishes the SHA-256 checksums for all platform release tarballs (`macos-arm64`, `linux-aarch64-gb10`, `linux-x86_64-sm120a`).
- Each unpacked bundle's `MANIFEST` hashes its individual bundle members.

Compare the installer pin with the [independent release record](https://vade.lol/changelog/#v2-3-0-files). Use the [verified download command](#install-and-run-on-linux-nvidia-blackwell-gpu-servers) above. It picks `sha256sum` or `shasum` and stops on a mismatch. The checksum beside the download alone cannot establish the trusted pin.

## Links

- Website: https://vade.lol
- Docs: https://vade.lol/docs/
- Models: https://vade.lol/docs/models/
- Changelog: https://vade.lol/changelog/
