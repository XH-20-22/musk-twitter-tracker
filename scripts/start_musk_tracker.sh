#!/bin/bash
# Musk 推特监控台 - 快速启动脚本

WEB_SERVER="$HOME/.openclaw/workspace/web/server.js"

echo "🚀 启动 Musk 推特监控台..."

# 检查 Node.js
if ! command -v node &> /dev/null; then
  echo "❌ 错误: 需要安装 Node.js"
  exit 1
fi

# 检查端口是否被占用
if lsof -Pi :8899 -sTCP:LISTEN -t >/dev/null 2>&1; then
  echo "⚠️ 端口 8899 已被占用，正在停止旧服务..."
  kill $(lsof -t -i:8899) 2>/dev/null || true
  sleep 1
fi

# 启动服务器
echo "📡 启动服务器..."
node "$WEB_SERVER" &

# 等待服务器启动
sleep 2

# 打开浏览器
if command -v open &> /dev/null; then
  echo "🌐 打开浏览器..."
  open http://localhost:8899
elif command -v xdg-open &> /dev/null; then
  xdg-open http://localhost:8899
fi

echo ""
echo "✅ 启动成功！"
echo "📡 访问地址: http://localhost:8899"
echo "🛑 停止服务: Ctrl+C 或运行 'pkill -f server.js'"
echo ""

# 等待进程
wait
