# cc-connect 安装与配置

cc-connect 是一个消息平台桥接框架，支持飞书、Telegram、Slack、钉钉等多个平台，将消息转发到 Claude Code 等 AI 编程代理。

GitHub: [chenhg5/cc-connect](https://github.com/chenhg5/cc-connect)

## 系统要求

- Node.js ≥ 18.x
- Linux / macOS（Windows 需 WSL）
- 能够访问飞书 API（国内服务器直连）

## 安装

```bash
npm install -g cc-connect

# 验证安装
cc-connect --version
```

## 配置文件

创建配置目录和文件：

```bash
mkdir -p ~/.cc-connect
vim ~/.cc-connect/config.toml
```

完整配置模板见 `config/config.toml.example`，最小化配置如下：

```toml
language = "zh"

[[projects]]
name = "my-project"

[projects.agent]
type = "claudecode"

[projects.agent.options]
work_dir = "/home/your-user"   # Claude Code 工作目录
mode = "auto"                    # 自动确认权限

[[projects.platforms]]
type = "feishu"

[projects.platforms.options]
app_id = "cli_xxxxxxxxxxxxxxxx"
app_secret = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
group_reply_all = true           # 群聊回复所有人
```

## 启动方式

### 方式一：前台运行（调试用）

```bash
cc-connect --config ~/.cc-connect/config.toml
```

### 方式二：后台守护进程（生产用）

```bash
# 安装为系统服务（开机自启）
cc-connect daemon install

# 查看运行状态
cc-connect daemon status

# 查看实时日志
cc-connect daemon logs -f

# 重启
cc-connect daemon restart

# 停止
cc-connect daemon stop

# 卸载
cc-connect daemon uninstall
```

安装后 cc-connect 会随系统启动自动运行，断线自动重连。

## 多项目配置

cc-connect 支持多项目，不同飞书群可路由到不同工作目录和 Agent：

```toml
[[projects]]
name = "data-work"

[projects.agent]
type = "claudecode"

[projects.agent.options]
work_dir = "/root/data_work"
mode = "auto"

[[projects.platforms]]
type = "feishu"

[projects.platforms.options]
app_id = "cli_xxx"
app_secret = "xxx"

# ---- 第二个项目 ----

[[projects]]
name = "paper-work"

[projects.agent]
type = "claudecode"

[projects.agent.options]
work_dir = "/root/paper_work"
mode = "auto"

[[projects.platforms]]
type = "feishu"

[projects.platforms.options]
app_id = "cli_xxx"     # 可使用同一个飞书应用
app_secret = "xxx"
```

不同项目通过不同的飞书群聊区分，cc-connect 自动维护各自的会话。

## 文件收发

cc-connect 支持在飞书中接收和发送文件：

```bash
# 发送文件到飞书
cc-connect send --file /path/to/report.pdf

# 发送图片
cc-connect send --image /path/to/chart.png

# 附带消息
cc-connect send --file /path/to/data.zip --message "处理完成"

# 同时发送文件和图片
cc-connect send --file /path/to/report.pdf --image /path/to/chart.png
```

## 定时任务

```bash
# 创建定时任务
cc-connect cron add \
  --cron "57 8 * * 1-5" \
  --prompt "检查今天需要处理的数据任务" \
  --desc "工作日数据任务检查"

# 查看任务列表
cc-connect cron list

# 删除任务
cc-connect cron del <job-id>
```

## 常见问题

**Q: `cc-connect daemon status` 显示 `not running`？**
A: 先尝试 `cc-connect daemon start`，如果失败，查日志 `cc-connect daemon logs -n 50`。

**Q: 飞书收不到消息？**
A: 检查：1) 飞书应用是否已发布审批 2) `app_id`/`app_secret` 是否正确 3) 机器人是否已加入群聊。

**Q: `connection refused` 错误？**
A: 检查是否有另一个 cc-connect 实例在运行：`ps aux | grep cc-connect`。

**Q: 如何查看运行日志？**
A: `cc-connect daemon logs -f` 查看实时日志，日志路径为 `~/.cc-connect/logs/cc-connect.log`。
