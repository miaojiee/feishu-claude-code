# 进阶玩法

## 1. Cron 定时任务

通过 cc-connect 的 cron 功能让 AI 定时自动工作。

### 添加任务

```bash
# 每个工作日早上 8:57 检查数据更新
cc-connect cron add \
  --cron "57 8 * * 1-5" \
  --prompt "检查今天有哪些数据需要处理，按优先级列出" \
  --desc "Daily data check"

# 每周五下午 5:53 生成周报
cc-connect cron add \
  --cron "53 17 * * 5" \
  --prompt "总结本周处理的所有数据任务，生成简要周报" \
  --desc "Weekly report"

# 每小时监控服务器状态
cc-connect cron add \
  --cron "7 * * * *" \
  --prompt "检查服务器负载和磁盘空间，如有异常告警" \
  --desc "Server health check"

# 一次性提醒（明天早上 8:57）
cc-connect cron add \
  --cron "57 8 25 5 *" \
  --prompt "提醒用户今天有论文修改的截止日期" \
  --desc "Paper deadline reminder" \
  --recurring false
```

> Cron 时间表达式使用本地时区，5 字段格式：`分 时 日 月 星期`。

### 管理任务

```bash
cc-connect cron list            # 列出所有定时任务
cc-connect cron del <job-id>    # 删除指定任务
```

### 技巧

- **避免整点/半点**：在分钟字段用 57/3/7 等非 0/30 的值，减少高峰拥堵
- **耐久模式**：加 `--durable true` 让任务持久化到磁盘，跨会话保持

---

## 2. 记忆系统

Claude Code 会自动维护跨会话记忆，存储位置在 `.claude/projects/<project>/memory/`。

### 记忆类型

| 类型 | 说明 | 示例 |
|:--|:--|:--|
| **user** | 你的身份、偏好、知识背景 | "经济学博士在读，熟悉 Stata" |
| **project** | 项目目标、进度、约束 | "毕业论文修改中，导师 陈忠" |
| **feedback** | 对 AI 行为的偏好/限制 | "不自动生成 AI 日报" |
| **reference** | 外部资源的位置 | "数据模板在 XX 文件夹" |

### 使用方式

直接在飞书对话中告诉 AI：

```
@机器人 记住：以后数据处理都用宋体，不用微软雅黑
@机器人 记住：数据介绍里不要放购买链接
@机器人 我的论文导师换成了李老师
```

AI 会自动保存到对应的记忆文件中。

### 查看记忆

```bash
ls .claude/projects/<project>/memory/
cat .claude/projects/<project>/memory/MEMORY.md  # 记忆索引
```

---

## 3. 多项目多 Agent

cc-connect 支持多个项目并行，不同飞书群连接不同的工作目录和 AI 配置。

### 场景

- **项目 A（数据处理）**：飞书群 A → `/root/data_work`，处理学术数据产品
- **项目 B（论文写作）**：飞书群 B → `/root/paper_work`，辅助论文修改
- **项目 C（学习助手）**：飞书群 C → `/root/study`，辅助课程学习

### 配置

```toml
[[projects]]
name = "data-processing"
[projects.agent]
type = "claudecode"
[projects.agent.options]
work_dir = "/root/data_work"

[[projects.platforms]]
type = "feishu"
[projects.platforms.options]
app_id = "cli_xxx"
app_secret = "xxx"
# ...

[[projects]]
name = "paper-writing"
[projects.agent]
type = "claudecode"
[projects.agent.options]
work_dir = "/root/paper_work"
# ...
```

> 不同项目可使用同一个飞书应用，通过不同群聊自动区分会话。

---

## 4. Bot-to-Bot 中继

cc-connect 支持不同 Agent 之间互相通信。

```bash
# 从当前 Agent 向另一个 Agent 发消息
cc-connect relay send --to <target_project> "请帮我查一下这个数据"
```

---

## 5. 安全加固

### 关闭自动确认权限（生产环境多用户）

```json
{
  "permissions": {
    "defaultMode": "ask"
  }
}
```

### 创建专用系统用户

```bash
sudo useradd -m cc-connect
sudo usermod -aG docker cc-connect   # 如需 Docker
sudo su - cc-connect
# 在该用户下安装和运行 cc-connect
```

### 防火墙配置

```bash
# 仅允许必要端口
sudo ufw allow 22    # SSH
sudo ufw enable
```

### 日志审计

```bash
# 定期检查操作日志
tail -100 ~/.cc-connect/logs/cc-connect.log | grep "Bash"

# 查看 API 调用统计
grep "turn complete" ~/.cc-connect/logs/cc-connect.log | wc -l
```

---

## 6. 切换到不同 AI 后端

除了 DeepSeek，也可以对接其他兼容 Anthropic API 的服务商：

```json
// 阿里云百炼（通义千问）
{
  "ANTHROPIC_BASE_URL": "https://dashscope.aliyuncs.com/compatible-mode/anthropic",
  "ANTHROPIC_AUTH_TOKEN": "sk-xxx",
  "ANTHROPIC_MODEL": "qwen-max"
}

// OpenAI（需注意兼容性差异）
{
  "ANTHROPIC_BASE_URL": "https://api.openai.com/v1",
  "ANTHROPIC_AUTH_TOKEN": "sk-xxx",
  "ANTHROPIC_MODEL": "gpt-4o"
}
```

> Anthropic 兼容端点的兼容程度因服务商而异，建议以 DeepSeek 为首选。

---

## 7. 监控与告警

```bash
# 检查服务状态
cc-connect daemon status

# 检查磁盘空间
df -h /root

# API 调用统计
grep "turn complete" ~/.cc-connect/logs/cc-connect.log | \
  grep -oP 'turn_duration=[^ ]+' | \
  sed 's/turn_duration=//' | \
  awk '{sum+=$1; n++} END {print "Avg:", sum/n"s, Count:", n}'
```

---

## 8. 本地电脑跑 Claude + 手机飞书免梯子访问

如果不想用第三方 API，也可以直接在本地电脑上跑 Claude Code 对接 Anthropic 官方 API。电脑开梯子，手机零配置——飞书国内直连，无需任何代理。

### 架构

```
📱 手机飞书（无梯子，国内直连）
    │
    ▼
飞书开放平台 Bot API
    │
    ▼  webhook 回调
    │
🌉 frp/ngrok 内网穿透隧道
    │
    ▼
💻 本地电脑（开梯子）
    ├── cc-connect  ← 接收飞书消息
    ├── Claude Code  ← AI 引擎
    └── Anthropic 官方 API  ← 通过梯子访问
```

### 为什么需要内网穿透

飞书的 Bot 回调需要公网可达的 URL。本地电脑在 NAT 后面，飞书服务器无法直接访问。用 frp 或 ngrok 在本地电脑和云服务器之间打一条隧道，把飞书的回调请求转发到本地。

### 方案 A：frp（推荐国内用户）

frp 是国人开发的内网穿透工具，需要一个有公网 IP 的服务器做中转。

**服务端（云服务器）**：

```bash
# 下载 frp
wget https://github.com/fatedier/frp/releases/download/v0.61.0/frp_0.61.0_linux_amd64.tar.gz
tar xzf frp_*.tar.gz
cd frp_*

# frps.toml
cat > frps.toml << EOF
bindPort = 7000
EOF

./frps -c frps.toml
```

**客户端（本地电脑）**：

```toml
# frpc.toml
serverAddr = "你的云服务器IP"
serverPort = 7000

[[proxies]]
name = "feishu-webhook"
type = "tcp"
localIP = "127.0.0.1"
localPort = 8080
remotePort = 8080
```

```bash
./frpc -c frpc.toml
```

### 方案 B：ngrok（更简单，一条命令）

```bash
# 安装 ngrok 并注册免费账号
# https://ngrok.com/

ngrok http 8080
# 会得到一个公网 URL 如 https://xxx.ngrok-free.app
```

### 配置 cc-connect

无论用 frp 还是 ngrok，你最终会得到一个公网 URL。在飞书开放平台中，将该 URL 设为 Bot 的回调地址。cc-connect 监听本地端口，由隧道转发：

```toml
# ~/.cc-connect/config.toml
[projects.agent]
type = "claudecode"

[projects.agent.options]
# Claude Code 直接对接 Anthropic 官方
work_dir = "/Users/yourname/work"
mode = "auto"
```

```json
// ~/.claude/settings.json — 使用 Anthropic 官方 API
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.anthropic.com",
    "ANTHROPIC_AUTH_TOKEN": "sk-ant-你的Anthropic-API-Key",
    "ANTHROPIC_MODEL": "claude-sonnet-4-6"
  }
}
```

### 效果

| 角色 | 需要梯子？ | 说明 |
|:--|:--|:--|
| 📱 手机飞书 | ❌ 不需要 | 飞书国内直连 |
| 💻 本地电脑 | ✅ 需要 | Claude Code 通过梯子访问 Anthropic |
| ☁️ 中转服务器 | ❌ 不需要 | 只做 frp 转发，不接触 API |

### 与全云端方案的对比

| 维度 | 云端 + DeepSeek | 本地方案 |
|:--|:--|:--|
| 手机免梯子 | ✅ | ✅ |
| AI 后端 | DeepSeek | Anthropic 官方 |
| 成本 | 极低 | 中高（官方 API 价格 + 中转服务器） |
| 服务器需求 | 一台云服务器 | 本地电脑常开 + 中转服务器（frp） |
| 稳定性 | 高 | 受本地网络和电脑开机状态影响 |
| 适合人群 | 追求性价比 | 追求官方模型效果 |
