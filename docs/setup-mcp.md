# MCP 工具链配置

MCP（Model Context Protocol）让 Claude Code 可以访问外部工具和数据源。

## 配置文件

编辑 `~/.claude/mcp.json`：

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "/root"]
    },
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    },
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_xxx"
      }
    }
  }
}
```

## 常用 MCP Server

### filesystem — 文件系统访问

让 Claude Code 直接读取/写入服务器上的文件。

```bash
npx -y @modelcontextprotocol/server-filesystem /your/working/dir
```

可指定多个路径，用逗号分隔。

### playwright — 浏览器自动化

让 Claude Code 可以打开网页、截图、点击操作。

```bash
npx -y @playwright/mcp@latest
```

首次运行会自动下载 Chromium。

### github — GitHub 操作

让 Claude Code 管理仓库、Issue、PR。

```bash
GITHUB_PERSONAL_ACCESS_TOKEN="ghp_xxx" npx -y @modelcontextprotocol/server-github
```

需在 GitHub Settings → Developer settings → Personal access tokens 创建 Token，勾选 `repo` 和 `workflow` 权限。

### sequential-thinking — 增强推理

让 Claude Code 进行多步骤结构化推理。

```bash
npx -y @modelcontextprotocol/server-sequential-thinking
```

### memory — 持久化记忆

让 Claude Code 在跨会话间记住偏好和上下文。

```bash
MEMORY_FILE_PATH="/root/.claude/memory.jsonl" npx -y @modelcontextprotocol/server-memory
```

## 验证

在飞书中发送：

```
@机器人 打开百度首页并截图
```

如果返回百度首页的截图，说明 playwright MCP 配置成功。

## 更多 MCP Server

- [MCP 官方仓库](https://github.com/modelcontextprotocol/servers)
- [MCP Hub](https://mcp.so)
