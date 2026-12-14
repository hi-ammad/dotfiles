# ◈ Arche AI

Private local intelligence powered by llama.cpp.

An optional, CPU-based local AI environment for Arch Linux,
integrated with the Spectral Glass desktop.

## Configuration

| Component | Value |
|---|---|
| Runtime | llama.cpp |
| Model | Qwen3.5-9B HauhauCS Aggressive |
| Quantization | Q4_K_M |
| Model size | 5.23 GiB |
| Context | 32768 tokens |
| CPU threads | 12 |
| GPU offloading | Disabled |
| Parallel requests | 1 |
| Interface | http://localhost:8081 |
| Service | arche-ai.service |
| Theme | Spectral Glass |

## Installation

Install the runtime:

```bash
curl -LsSf https://llama.app/install.sh | sh
```

The tested runtime is v1.1.1-dev, build 13219,
commit e3473aa5c. The installer may provide a newer version.

### Model

Repository:

https://huggingface.co/HauhauCS/Qwen3.5-9B-Uncensored-HauhauCS-Aggressive

Download the pinned model:

```bash
MODEL_DIR="$HOME/.local/share/arche-ai/models/general"
MODEL="Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-Q4_K_M.gguf"
REPO="HauhauCS/Qwen3.5-9B-Uncensored-HauhauCS-Aggressive"
REV="0a41c68809d375475f954be12ba7c40efa56c2a9"

mkdir -p "$MODEL_DIR"

curl -fL -C - \
    "https://huggingface.co/$REPO/resolve/$REV/$MODEL" \
    -o "$MODEL_DIR/$MODEL"

chmod 600 "$MODEL_DIR/$MODEL"
```

Verify integrity:

```bash
cd "$HOME/.local/share/arche-ai/models/general"

echo "2ca636d9e81d3d23ca9b60c234fe185d30ec082eeba69ce770fdb0c76559a4f5  Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-Q4_K_M.gguf" |
    sha256sum -c -
```

### Systemd

Review the service before installation.

The supplied configuration uses the username `openSource`
and absolute paths under `/home/openSource`.

Adjust these paths for other machines.

```bash
sudo install -m 644 systemd/arche-ai.service \
    /etc/systemd/system/arche-ai.service

sudo systemctl daemon-reload
```

## Usage

Start:

```bash
sudo systemctl start arche-ai
```

Stop:

```bash
sudo systemctl stop arche-ai
```

Restart:

```bash
sudo systemctl restart arche-ai
```

Status and logs:

```bash
systemctl status arche-ai
journalctl -u arche-ai -f
```

Open http://localhost:8081 in your browser.

The service is manually managed and does not start at boot.

## Performance

Reference hardware:

- AMD Ryzen 9 7900X
- 12 physical cores / 24 logical threads
- 32 GB DDR5-6000
- Integrated Radeon graphics

CPU benchmark results:

| Threads | Prompt tokens/s | Generation tokens/s |
|---:|---:|---:|
| 6 | 109.46 | 10.83 |
| 12 | 193.12 | 11.34 |
| 16 | 193.83 | 11.17 |
| 24 | 189.95 | 9.19 |

CPU-only inference with 12 threads was selected based on
local benchmark results.

Full-context performance may differ from these benchmarks.

## Security

- Dedicated systemd sandbox.
- Unprivileged service process.
- Loopback-only server binding.
- Non-loopback IP traffic restricted through systemd.
- Read-only model and executable mounts.
- Home directory isolation.
- Private temporary files and devices.
- No Linux capabilities.
- Agent and UI MCP proxy disabled.

Direct external network access was tested using a temporary
unit with the same IP restrictions.

These restrictions do not isolate the browser or prevent
communication through other permitted localhost services.

The WebUI is not an authentication boundary. Other local
processes may access the server.

Treat model output as untrusted.

## Spectral Glass

Open WebUI settings, enable advanced settings, and paste
the contents of `spectral-glass.css` into Custom CSS.

Design:

- Tokyo Night inspired palette.
- Maple Mono NF.
- Square corners.
- Purple Arche identity.
- Neutral #1e1e1e borders.
- Shadow-free composer.
- Native syntax highlighting.

The favicon remains unchanged.

## Repository policy

This module is installed manually.

Model weights, runtime binaries, browser storage, personal
conversations and logs are not tracked.

## References

- https://llama.app/docs/installation
- https://github.com/ggml-org/llama.cpp
- https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html
- https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html
