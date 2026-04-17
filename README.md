# Musk Twitter Tracker（马斯克推特监控台）

> 实时追踪 Elon Musk 的推特动态，支持视频抓取、双语字幕生成和网页管理界面

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Node.js Version](https://img.shields.io/badge/node-%3E%3D18.0.0-brightgreen)](https://nodejs.org/)

---

## 🎯 功能特性

### ✅ 已实现

- **📊 推文抓取**：自动滚动加载，抓取 Musk 的最新推文
- **🎬 视频支持**：检测推文中的视频，支持下载
- **🌐 网页管理台**：现代化深色主题界面，右上角管理下拉菜单
- **🔄 手动刷新**：一键触发推文抓取
- **📦 数据导出**：导出所有推文为 JSON 格式
- **🗑️ 智能清理**：自动清理超过 60 天的旧视频（文本永久保留）
- **⏰ 12 小时保护规则**：避免覆盖已处理的完整数据

### 🚧 开发中

- **📝 中英双语字幕**：使用 Whisper 生成视频字幕并翻译
- **📱 推送通知**：企业微信实时推送
- **📈 数据分析**：推文情感分析和趋势图表

---

## 📂 项目结构

```
musk-twitter-tracker/
├── scripts/                          # 核心脚本
│   ├── fetch_musk_tweets.sh         # 主抓取脚本
│   ├── process_video_with_subtitles.sh  # 视频处理脚本
│   └── start_musk_tracker.sh        # 快速启动脚本
├── web/                             # 网页界面
│   ├── index.html                   # 主页（含管理菜单）
│   └── server.js                    # API 服务器
├── data/                            # 数据存储
│   └── musk_tweets/
│       ├── tweets_merged.json       # 主数据库（永久保留）
│       ├── YYYY-MM-DD_HH-MM-SS.json # 快照文件（永久保留）
│       └── videos/                  # 视频存储（60 天清理）
├── docs/                            # 文档
│   └── musk-tracker-v2-upgrade.md   # 升级日志
└── README.md                        # 本文件
```

---

## 🚀 快速开始

### 前置依赖

- **Node.js** >= 18.0.0
- **Bash** 环境（macOS/Linux）
- **jq**（JSON 处理）：`brew install jq`
- **Playwright MCP**（浏览器自动化）

### 安装步骤

#### 1. 克隆仓库

```bash
git clone https://github.com/你的用户名/musk-twitter-tracker.git
cd musk-twitter-tracker
```

#### 2. 启动网页监控台

```bash
bash scripts/start_musk_tracker.sh
```

服务器将在 **http://localhost:8899** 启动。

#### 3. 使用管理功能

打开浏览器访问 http://localhost:8899，点击右上角 **"⚙️ 管理"** 下拉菜单：

- 🔄 **刷新推特**：手动触发抓取
- 🗑️ **清理旧视频**：删除 60 天前的视频
- 📦 **导出数据**：下载 JSON 格式数据

---

## 📖 使用说明

### 手动抓取推文

```bash
bash scripts/fetch_musk_tweets.sh
```

### 处理视频（带字幕）

```bash
bash scripts/process_video_with_subtitles.sh \
  "https://video.twimg.com/xxx.mp4" \
  "1234567890"
```

### 停止服务器

```bash
pkill -f server.js
```

---

## ⚙️ 配置说明

### 抓取参数

编辑 `scripts/fetch_musk_tweets.sh`：

- **滚动次数**：默认 15 次，第 20 行 `{1..15}`
- **等待时间**：默认 2 秒，第 22 行 `sleep 2`
- **滚动距离**：默认 1500 像素，第 21 行 `scrollBy(0,1500)`

### 清理策略

- **视频文件**：60 天自动清理
- **文本数据**：永久保留
- **手动清理**：通过网页管理界面触发

---

## 🛠️ 技术栈

- **前端**：原生 HTML + CSS + JavaScript（无框架）
- **后端**：Node.js HTTP Server
- **数据格式**：JSON
- **浏览器自动化**：Playwright MCP
- **视频处理**：yt-dlp + ffmpeg + Whisper

---

## 📊 数据结构

### 推文对象

```json
{
  "id": "1234567890",
  "type": "原创",
  "time": "2026-04-17T06:38:51.000Z",
  "timeText": "9小时",
  "text": "推文内容...",
  "url": "https://x.com/elonmusk/status/1234567890",
  "replies": "328",
  "retweets": "976",
  "likes": "3845",
  "pinned": false,
  "hasVideo": false,
  "videoUrl": "",
  "lastUpdate": "2026-04-17T08:00:00.000Z"
}
```

---

## 🐛 故障排查

### 问题 1：抓取到 0 条推文

**原因**：Twitter 登录状态失效

**解决**：
1. 打开 Playwright 浏览器
2. 手动访问 https://x.com/elonmusk
3. 登录 Twitter 账号
4. 重新运行抓取脚本

### 问题 2：视频下载失败

**原因**：`yt-dlp` 未安装

**解决**：
```bash
brew install yt-dlp
```

### 问题 3：网页无法访问

**原因**：端口 8899 被占用

**解决**：
```bash
pkill -f server.js
bash scripts/start_musk_tracker.sh
```

---

## 📝 更新日志

### v2.1（2026-04-17）

- ✅ 整合管理界面到主页右上角
- ✅ 清理策略调整：只删除视频，文本永久保留
- ✅ UI 优化：下拉菜单交互

### v2.0（2026-04-17）

- ✅ 视频抓取支持
- ✅ 双语字幕生成（Whisper）
- ✅ 网页管理界面
- ✅ 12 小时保护规则
- ✅ 60 天自动清理

### v1.0（2026-04-16）

- ✅ 基础推文抓取
- ✅ JSON 数据存储
- ✅ 定时任务调度

---

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request！

### 开发流程

1. Fork 本仓库
2. 创建特性分支：`git checkout -b feature/AmazingFeature`
3. 提交更改：`git commit -m 'Add some AmazingFeature'`
4. 推送分支：`git push origin feature/AmazingFeature`
5. 提交 Pull Request

---

## 📄 许可证

本项目采用 [MIT License](LICENSE) 开源。

---

## 📬 联系方式

如有问题或建议，欢迎通过以下方式联系：

- **Issue**：[GitHub Issues](https://github.com/你的用户名/musk-twitter-tracker/issues)
- **Email**：your-email@example.com

---

## ⭐ Star History

如果觉得这个项目有用，欢迎 Star ⭐！

---

**Made with ❤️ by [Your Name]**
