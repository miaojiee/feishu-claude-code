# DeepSeek API 接入指南

DeepSeek 提供了兼容 Anthropic API 格式的端点，可以直接替换 Anthropic 官方 API，成本仅为其 1/10 左右。

## 为什么用 DeepSeek？

| 对比维度 | Anthropic 官方 | DeepSeek |
|:--|:--|:--|
| Opus 级模型价格 | $15/$75 (in/out per 1M) | ¥2/¥8 |
| 中文理解 | 优秀 | **母语级** |
| 代码生成 | 顶级 | 优秀（V4 大幅提升） |
| 上下文窗口 | 200K | 128K-256K |
| 国内访问 | 需要代理 | **直连，低延迟** |
| 合规性 | 需境外支付 | 国内可直接使用 |

## 注册与获取 Key

1. 访问 [platform.deepseek.com](https://platform.deepseek.com/)
2. 注册账号（支持手机号/邮箱）
3. 进入「API Keys」→「创建新的 API Key」
4. 复制 Key（格式：`sk-xxxxxxxxxxxxxxxx`）

> 新用户赠送免费额度，可先试用。

## Anthropic 兼容端点

DeepSeek 提供如下端点：

```
https://api.deepseek.com/anthropic
```

该端点兼容 Anthropic Messages API 格式，Claude Code 可以直接使用，只需修改环境变量。

## 配置 Claude Code

编辑 `~/.claude/settings.json`：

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

### 环境变量说明

| 变量 | 值 | 说明 |
|:--|:--|:--|
| `ANTHROPIC_BASE_URL` | `https://api.deepseek.com/anthropic` | **关键**：重定向 API 请求到 DeepSeek |
| `ANTHROPIC_AUTH_TOKEN` | `sk-xxx` | DeepSeek API Key |
| `ANTHROPIC_MODEL` | `deepseek-v4-pro` | 默认使用的模型 |
| `ANTHROPIC_DEFAULT_OPUS_MODEL` | `deepseek-v4-pro` | 替代 Opus（最强推理） |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` | `deepseek-v4-pro` | 替代 Sonnet（日常编码） |
| `ANTHROPIC_DEFAULT_HAIKU_MODEL` | `deepseek-v4-flash` | 替代 Haiku（轻量任务） |
| `API_TIMEOUT_MS` | `600000` | 超时 10 分钟，DeepSeek 长上下文较慢 |

## 模型选择建议

| 任务类型 | 推荐模型 | 说明 |
|:--|:--|:--|
| 复杂编程/多步推理 | `deepseek-v4-pro` | 最强推理能力 |
| 日常编码/数据处理 | `deepseek-v4-pro` | 也可用 `deepseek-v4-flash` 省钱 |
| 简单问答/格式化 | `deepseek-v4-flash` | 速度快，成本极低 |
| 超长文档处理 | `deepseek-v4-pro` | 支持更大上下文 |

## 可用模型

DeepSeek 模型列表可能会有变动，建议查看[官方文档](https://platform.deepseek.com/api-docs) 获取最新模型列表。

当前推荐：
- **deepseek-v4-pro**：最新旗舰，推理和代码能力最强
- **deepseek-v4-flash**：快速轻量版，适合子代理和简单任务

## 如何切换回 Anthropic 官方 API

只需修改两个环境变量：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.anthropic.com",
    "ANTHROPIC_AUTH_TOKEN": "sk-ant-你的Anthropic-API-Key",
    "ANTHROPIC_MODEL": "claude-sonnet-4-6"
  }
}
```

> 也可以同时配置两个 API，通过修改环境变量随时切换，无需重启 cc-connect。

## 常见问题

**Q: 返回 401 错误？**
A: 检查 `ANTHROPIC_AUTH_TOKEN` 是否正确，以及 Key 是否过期。

**Q: 返回模型不存在错误？**
A: 模型名可能有变化，查看 DeepSeek 官方文档确认最新模型名。

**Q: 长上下文处理很慢？**
A: 增大 `API_TIMEOUT_MS` 到 600000（10分钟）或更高。DeepSeek 长上下文吞吐量较低。

**Q: 和 Anthropic 官方 API 有什么区别？**
A: 大多数场景工作良好。少数高级特性（如 extended thinking、prompt caching）可能不完全兼容。
