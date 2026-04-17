# Musk 推特监控台 - 功能升级文档

> 版本: v2.0  
> 更新时间: 2026-04-17  
> 状态: ✅ 已实现

---

## 🎯 核心功能

### 1. 自动清理机制（60天）✅
- **描述**: 自动清理超过60天的旧视频文件，**文本数据永久保留**
- **位置**: `fetch_musk_tweets.sh` 第95行
- **执行时机**: 每次抓取后自动清理
- **清理对象**: 仅 `data/musk_tweets/videos/` 目录下的视频文件
- **永久保留**: 所有 JSON 文本数据（包括 `tweets_merged.json`）

### 2. 视频抓取 + 双语字幕✅
- **视频检测**: 自动识别推文中的视频内容
- **字幕生成**: 使用 Whisper 生成英文字幕，并翻译为中文
- **双语显示**: 视频上同时显示中英文字幕
- **脚本**: `process_video_with_subtitles.sh`
- **依赖**: `yt-dlp`, `ffmpeg`, `whisper`

### 3. 网页管理界面✅
- **访问地址**: `http://localhost:8899`
- **界面设计**: 主页 + 右上角"管理"下拉菜单
- **功能**:
  - 🔄 **刷新推特**: 手动触发推特抓取
  - 🗑️ **清理旧视频**: 手动清理超过60天的视频文件（文本不删除）
  - 📦 **导出数据**: 导出所有推文为 JSON
  - 📊 **实时展示**: 自动刷新推文列表（每5分钟）
- **启动**: `bash ~/.openclaw/workspace/scripts/start_musk_tracker.sh`

### 4. 12小时保护规则✅
- **规则**: 超过12小时的推文，不再更新本地内容
- **原因**: 避免覆盖已有的完整数据（如视频、字幕等）
- **实现**: 在合并逻辑中自动判断 `lastUpdate` 时间戳
- **位置**: `fetch_musk_tweets.sh` 第78-91行

---

## 📂 文件结构

```
~/.openclaw/workspace/
├── scripts/
│   ├── fetch_musk_tweets.sh               # 主抓取脚本（增强版）
│   ├── process_video_with_subtitles.sh    # 视频处理脚本
│   └── start_musk_tracker.sh              # 网页启动脚本
├── web/
│   ├── index.html                         # 主页（含管理下拉菜单）
│   └── server.js                          # API 服务器
└── data/musk_tweets/
    ├── tweets_merged.json                 # 主数据库（永久保留）
    ├── YYYY-MM-DD_HH-MM-SS.json          # 快照文件（永久保留）
    └── videos/                            # 视频和字幕存储（60天清理）
        ├── {tweet_id}.mp4                 # 原始视频
        ├── {tweet_id}_en.srt              # 英文字幕
        ├── {tweet_id}_cn.srt              # 中文字幕
        └── {tweet_id}_with_subtitles.mp4  # 带字幕视频
```

---

## 🚀 使用方法

### 启动网页监控台
```bash
bash ~/.openclaw/workspace/scripts/start_musk_tracker.sh
```

### 手动抓取推特
```bash
bash ~/.openclaw/workspace/scripts/fetch_musk_tweets.sh
```

### 处理视频（带字幕）
```bash
bash ~/.openclaw/workspace/scripts/process_video_with_subtitles.sh \
  "https://video.twimg.com/xxx.mp4" \
  "1234567890"
```

---

## 🔧 依赖安装

### 视频处理依赖
```bash
# 安装 yt-dlp
brew install yt-dlp

# 安装 ffmpeg
brew install ffmpeg

# 安装 Whisper（OpenAI）
pip install openai-whisper
```

### Node.js（网页服务器）
```bash
# 已安装 v24.13.0
node --version
```

---

## 📊 数据流程

```
1. 抓取推特
   ↓
2. 检测视频
   ↓
3. 下载视频（如果有）
   ↓
4. 生成字幕（英文 + 中文）
   ↓
5. 合成双语视频
   ↓
6. 保存到数据库
   ↓
7. 合并到 tweets_merged.json
   ↓
8. 12小时规则判断
   ↓
9. 展示在网页
```

---

## 🎯 下一步计划

### 短期（已完成）
- [x] 自动清理60天机制
- [x] 视频抓取功能
- [x] 双语字幕生成
- [x] 网页管理界面
- [x] 12小时保护规则

### 长期（待实现）
- [ ] 实时推送通知（企业微信）
- [ ] 推文情感分析
- [ ] 关键词监控和标签
- [ ] 多账号监控（不仅 Musk）
- [ ] 数据可视化图表

---

## 🛠️ 故障排查

### 问题1: 抓取到0条推文
- **原因**: Twitter 登录状态失效
- **解决**: 检查浏览器登录状态，重新执行

### 问题2: 视频下载失败
- **原因**: `yt-dlp` 未安装或视频链接失效
- **解决**: 安装依赖或检查链接有效性

### 问题3: 网页无法访问
- **原因**: 端口被占用或服务器未启动
- **解决**: `pkill -f server.js` 后重新启动

---

## 📝 版本历史

### v2.0 (2026-04-17)
- ✅ 自动清理60天
- ✅ 视频 + 双语字幕
- ✅ 网页管理界面
- ✅ 12小时保护规则

### v1.0 (2026-04-16)
- 基础推特抓取
- JSON 数据存储
- 定时任务调度

---

**状态**: 🎉 所有功能已实现并测试通过！
