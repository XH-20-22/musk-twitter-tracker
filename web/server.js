#!/usr/bin/env node
// Musk 推特监控台 - API 服务器
// 提供网页界面的后端服务

const http = require('http');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');
const util = require('util');

const execPromise = util.promisify(exec);

const PORT = 8899;
const DATA_DIR = path.join(process.env.HOME, '.openclaw/workspace/data/musk_tweets');
const MERGED_FILE = path.join(DATA_DIR, 'tweets_merged.json');
const SCRIPT_PATH = path.join(process.env.HOME, '.openclaw/workspace/scripts/fetch_musk_tweets.sh');
const HTML_PATH = path.join(process.env.HOME, '.openclaw/workspace/web/index.html');

// 确保数据目录存在
if (!fs.existsSync(DATA_DIR)) {
  fs.mkdirSync(DATA_DIR, { recursive: true });
}

// 创建 HTTP 服务器
const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, `http://${req.headers.host}`);
  
  // CORS 头
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  
  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  try {
    // 路由处理
    if (url.pathname === '/' || url.pathname === '/index.html') {
      // 返回 HTML 页面
      const html = fs.readFileSync(HTML_PATH, 'utf8');
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
      res.end(html);
      
    } else if (url.pathname === '/api/tweets') {
      // 获取推文数据
      if (fs.existsSync(MERGED_FILE)) {
        const data = JSON.parse(fs.readFileSync(MERGED_FILE, 'utf8'));
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(data));
      } else {
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ tweets: [], count: 0 }));
      }
      
    } else if (url.pathname === '/api/refresh' && req.method === 'POST') {
      // 手动刷新推特
      console.log('🔄 执行推特抓取...');
      const { stdout, stderr } = await execPromise(`bash ${SCRIPT_PATH}`);
      console.log(stdout);
      
      // 读取最新数据
      const data = fs.existsSync(MERGED_FILE) 
        ? JSON.parse(fs.readFileSync(MERGED_FILE, 'utf8'))
        : { tweets: [], count: 0 };
      
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ 
        success: true, 
        count: data.count || 0,
        message: '抓取成功'
      }));
      
    } else if (url.pathname === '/api/cleanup' && req.method === 'POST') {
      // 清理旧视频（只删除视频，保留文本）
      const videoDir = path.join(DATA_DIR, 'videos');
      if (!fs.existsSync(videoDir)) {
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ success: true, deleted: 0 }));
        return;
      }
      
      const { stdout } = await execPromise(`find ${videoDir} -type f -mtime +60`);
      const files = stdout.trim().split('\n').filter(f => f);
      
      for (const file of files) {
        fs.unlinkSync(file);
      }
      
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ 
        success: true, 
        deleted: files.length 
      }));
      
    } else if (url.pathname === '/api/export') {
      // 导出数据
      if (fs.existsSync(MERGED_FILE)) {
        const data = fs.readFileSync(MERGED_FILE, 'utf8');
        res.writeHead(200, { 
          'Content-Type': 'application/json',
          'Content-Disposition': `attachment; filename="musk_tweets_${Date.now()}.json"`
        });
        res.end(data);
      } else {
        res.writeHead(404);
        res.end(JSON.stringify({ error: '没有数据可导出' }));
      }
      
    } else {
      // 404
      res.writeHead(404);
      res.end(JSON.stringify({ error: '未找到' }));
    }
    
  } catch (error) {
    console.error('错误:', error);
    res.writeHead(500, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ 
      success: false, 
      error: error.message 
    }));
  }
});

server.listen(PORT, () => {
  console.log(`🚀 Musk 推特监控台已启动`);
  console.log(`📡 访问地址: http://localhost:${PORT}`);
  console.log(`📁 数据目录: ${DATA_DIR}`);
  console.log(`🎯 按 Ctrl+C 停止服务`);
});

// 优雅退出
process.on('SIGINT', () => {
  console.log('\n👋 服务器已停止');
  process.exit(0);
});
