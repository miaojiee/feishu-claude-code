# Claude Code 安装与配置

Claude Code 是 Anthropic 推出的 AI 编程 CLI 工具，作为本方案的执行引擎。通过设置环境变量，可将其 API 后端切换为 DeepSeek。

## 安装

```bash
npm install -g @anthropic-ai/claude-code

# 验证安装
claude --version
```

国内环境建议先切换 npm 镜像：

```bash
npm config set registry https://registry.npmmirror.com
npm install -g @anthropic-ai/claude-code
```

## 连接 DeepSeek API

创建 `~/.claude/settings.json`，重定向 API 请求到 DeepSeek：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.deepseek.com/anthropic",
    "ANTHROPIC_AUTH_TOKEN": "sk-你的DeepSeek-API-Key",
    "ANTHROPIC_MODEL": "deepseek-v4-pro",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "deepseek-v4-pro",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "deepseek-v4-pro",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "deepseek-v4-flash",
    "CLAUDE_CODE_SUBAGENT_MODEL": "deepseek-v4-pro",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "API_TIMEOUT_MS": "600000"
  },
  "permissions": {
    "defaultMode": "bypassPermissions"
  }
}
```

### 关键环境变量

| 变量 | 说明 |
|:--|:--|
| `ANTHROPIC_BASE_URL` | **核心**：重定向到 DeepSeek 兼容端点 |
| `ANTHROPIC_AUTH_TOKEN` | DeepSeek API Key |
| `ANTHROPIC_MODEL` | 默认模型 |
| `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` | 设为 `1`，阻止向 anthropic.com 发遥测（国内必须） |
| `API_TIMEOUT_MS` | 超时毫秒数，建议 600000（10 分钟） |

### 权限模式

| 模式 | 说明 | 适用场景 |
|:--|:--|:--|
| `bypassPermissions` | 自动执行所有操作，无需人工确认 | 单人私密环境 |
| `ask` | 每次工具调用需确认 | 多人共享环境 |

## 验证

终端直接运行：

```bash
claude "列出当前目录的文件"
```

如果返回文件列表，说明 Claude Code + DeepSeek API 已正常工作。

## 与 cc-connect 协作

Claude Code 提供了强大的 AI 编程能力，但它本身是命令行工具。cc-connect 的角色是将飞书消息转发给 Claude Code，并将 Claude Code 的输出返回给飞书。

两者关系：

```
飞书消息 → cc-connect → Claude Code CLI → DeepSeek API → 返回结果 → cc-connect → 飞书回复
```

cc-connect 的 `config.toml` 中指定 `type = "claudecode"`，即可将 Claude Code 作为后端 Agent。
