#!/usr/bin/env bash
# =====================================================
# 飞书 + cc-connect + Claude Code 一键安装脚本
# 适用于 Ubuntu 20.04+ / Debian 11+
# 国内环境自动切换淘宝 npm 镜像
# =====================================================
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
err()  { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

# ---------- 检测是否在国内 ----------
IN_CHINA=false
if curl -s --connect-timeout 3 https://www.baidu.com &>/dev/null; then
    if ! curl -s --connect-timeout 3 https://registry.npmjs.org &>/dev/null; then
        IN_CHINA=true
    fi
fi

# ---------- 国内换 npm 淘宝镜像 ----------
if $IN_CHINA; then
    log "检测到国内环境，切换 npm 淘宝镜像..."
    npm config set registry https://registry.npmmirror.com
fi

# ---------- 检查系统 ----------
if [[ "$(uname -s)" != "Linux" ]]; then
    warn "此脚本仅支持 Linux，macOS 请手动安装"
fi

# ---------- 检查 Node.js ----------
log "检查 Node.js..."
if ! command -v node &>/dev/null; then
    log "安装 Node.js 18.x..."
    if $IN_CHINA; then
        # 国内用 nvm 装，避免 nodesource.com 连接慢
        export NVM_DIR="$HOME/.nvm"
        if [[ ! -d "$NVM_DIR" ]]; then
            git clone --depth 1 https://gitee.com/mirrors/nvm.git "$NVM_DIR"
            git -C "$NVM_DIR" remote set-url origin https://github.com/nvm-sh/nvm.git
        fi
        . "$NVM_DIR/nvm.sh"
        nvm install 18
        nvm use 18
    else
        curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
        sudo apt install -y nodejs
    fi
fi
NODE_VERSION=$(node -v)
log "Node.js 版本: $NODE_VERSION"

# ---------- 安装 cc-connect ----------
log "安装 cc-connect..."
if command -v cc-connect &>/dev/null; then
    log "cc-connect 已安装: $(cc-connect --version 2>&1 | head -1)"
else
    npm install -g cc-connect
    log "cc-connect 安装完成"
fi

# ---------- 安装 Claude Code ----------
log "安装 Claude Code..."
if command -v claude &>/dev/null; then
    log "Claude Code 已安装"
else
    npm install -g @anthropic-ai/claude-code
    log "Claude Code 安装完成"
fi

# ---------- 创建配置目录 ----------
log "创建配置目录..."
mkdir -p ~/.cc-connect
mkdir -p ~/.claude

# ---------- 复制配置模板 ----------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

if [[ -f "$PROJECT_DIR/config/config.toml.example" ]]; then
    if [[ ! -f ~/.cc-connect/config.toml ]]; then
        cp "$PROJECT_DIR/config/config.toml.example" ~/.cc-connect/config.toml
        log "已创建 ~/.cc-connect/config.toml（请修改飞书凭证）"
    else
        log "~/.cc-connect/config.toml 已存在，跳过"
    fi
fi

if [[ -f "$PROJECT_DIR/config/settings.json.example" ]]; then
    if [[ ! -f ~/.claude/settings.json ]]; then
        cp "$PROJECT_DIR/config/settings.json.example" ~/.claude/settings.json
        log "已创建 ~/.claude/settings.json（请修改 DeepSeek API Key）"
    else
        log "~/.claude/settings.json 已存在，跳过"
    fi
fi

# ---------- 提示下一步 ----------
echo ""
echo "========================================"
log "安装完成！下一步："
echo ""
echo "1. 编辑飞书配置："
echo "   vim ~/.cc-connect/config.toml"
echo "   → 填写飞书 App ID 和 App Secret"
echo ""
echo "2. 编辑 API 配置："
echo "   vim ~/.claude/settings.json"
echo "   → 填写 DeepSeek API Key"
echo ""
echo "3. 启动 cc-connect 守护进程："
echo "   cc-connect daemon install"
echo "   cc-connect daemon status"
echo ""
echo "4. 查看实时日志："
echo "   cc-connect daemon logs -f"
echo ""
echo "5. 在飞书中 @机器人 测试"
echo "========================================"
