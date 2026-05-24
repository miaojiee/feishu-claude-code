# 🚀 Feishu + cc-connect + Claude Code: Your AI Coding Agent in a Chat Box

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![cc-connect](https://img.shields.io/badge/cc--connect-v1.3.2-green)](https://github.com/chenhg5/cc-connect)

**Control an AI coding agent through Feishu (Lark) chats. All execution happens on your own cloud server. Data never leaves your infrastructure.**

> A low-cost, high-control AI coding assistant deployment. Uses DeepSeek API (Anthropic-compatible endpoint) at ~1/10 the cost of the official API.

[中文](README.md) | [Setup Guide](docs/setup-ccconnect.md)

---

## Architecture

```
Feishu Client (Mobile/Desktop)
    │  "@bot process this ZIP file"
    ▼
Feishu Open Platform Bot API
    │
    ▼
cc-connect (Message bridge, systemd daemon, auto-reconnect)
    │
    ▼
Claude Code CLI (AI coding agent)
    │
    ├─→ DeepSeek / Anthropic API (inference backend)
    ├─→ MCP tools (filesystem, browser, GitHub)
    └─→ Your cloud server filesystem
```

## Why This Stack?

| Aspect | Official Claude Code | This Setup |
|:--|:--|:--|
| Interface | Terminal CLI | **Feishu chat** (any device) |
| API Cost | $15-75 /M tokens | **$1-4 /M tokens** |
| Data Location | Local machine | **Your own cloud server** |
| Multi-device | Terminal only | **Any device with Feishu** |
| Collaboration | Single user | **Multi-user via group chat** |
| Scheduled Tasks | None | **Cron-based automation** |

## Quick Start

### Prerequisites

- A cloud server (Ubuntu 20.04+, 2 vCPU, 4GB RAM)
- Feishu admin access (to create a bot app)
- DeepSeek API Key ([platform.deepseek.com](https://platform.deepseek.com))

### Installation

```bash
git clone https://github.com/YOUR_USERNAME/feishu-claude-code.git
cd feishu-claude-code
bash scripts/install.sh
```

Or manually:

```bash
# 1. Install Node.js 18+
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# 2. Install core components
npm install -g cc-connect
npm install -g @anthropic-ai/claude-code

# 3. Configure
mkdir -p ~/.cc-connect ~/.claude
cp config/config.toml.example ~/.cc-connect/config.toml
cp config/settings.json.example ~/.claude/settings.json
# Edit config files with your credentials

# 4. Start the service
cc-connect daemon install
```

### Verify

Message your bot on Feishu:

```
@bot list files in current directory
```

## API Cost Comparison

| Provider | Model | Input /M tok | Output /M tok | Monthly |
|:--|:--|:--|:--|:--|
| Anthropic | Opus 4 | $15 | $75 | ~$200-500 |
| Anthropic | Sonnet 4 | $3 | $15 | ~$50-150 |
| **DeepSeek** | **v4-pro** | **~$0.3** | **~$1** | **~$7-14** |

## Documentation

| Topic | Link |
|:--|:--|
| Feishu Bot Setup | [docs/setup-feishu.md](docs/setup-feishu.md) |
| cc-connect Setup | [docs/setup-ccconnect.md](docs/setup-ccconnect.md) |
| DeepSeek API | [docs/setup-deepseek.md](docs/setup-deepseek.md) |
| MCP Tools | [docs/setup-mcp.md](docs/setup-mcp.md) |
| Examples | [docs/examples.md](docs/examples.md) |
| Advanced | [docs/advanced.md](docs/advanced.md) |

## Security

- Never commit `config.toml` or `settings.json` with real credentials
- `bypassPermissions` only for single-user private environments
- Run cc-connect under a dedicated user account
- Audit logs at `~/.cc-connect/logs/cc-connect.log`

## Credits

- [cc-connect](https://github.com/chenhg5/cc-connect) — Multi-platform messaging bridge
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) — Anthropic's AI coding CLI
- [DeepSeek](https://platform.deepseek.com) — Cost-effective AI API

## License

MIT © 2026
