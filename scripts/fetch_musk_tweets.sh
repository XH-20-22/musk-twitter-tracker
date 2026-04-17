#!/bin/bash
# Musk 推特抓取脚本（增强版：视频+字幕+12小时规则）
# 存储路径: ~/.openclaw/workspace/data/musk_tweets/

set -e

DATA_DIR="$HOME/.openclaw/workspace/data/musk_tweets"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
OUTPUT_FILE="$DATA_DIR/${TIMESTAMP}.json"

mkdir -p "$DATA_DIR/videos"

echo "🐦 开始抓取 Musk 推特..."

# 1. 确保浏览器已启动（托管模式）
echo "🔍 检查浏览器状态..."
if ! mcporter call playwright.browser_evaluate "function=()=>document.title" > /dev/null 2>&1; then
  echo "⚠️ 浏览器未启动，正在重新打开..."
  mcporter call playwright.browser_launch profile=openclaw headless=false > /dev/null 2>&1 || true
  sleep 2
fi

# 2. 导航到 Musk 主页
echo "📍 访问 Musk 主页..."
mcporter call playwright.browser_navigate url=https://x.com/elonmusk > /dev/null 2>&1
sleep 3

# 3. 滚动加载（向下滚动 15 次，加载更多推文）
echo "📜 滚动加载中..."
for i in {1..15}; do
  mcporter call playwright.browser_evaluate "function=()=>window.scrollBy(0,1500)" > /dev/null 2>&1
  sleep 2
done
echo "✓ 滚动完成"

# 4. 提取推文数据（包含视频）
echo "📊 提取推文内容（含视频）..."
TWEETS=$(mcporter call playwright.browser_evaluate "function=()=>{
  const articles = Array.from(document.querySelectorAll('article'));
  const tweets = [];
  
  articles.forEach(article => {
    try {
      // 推文类型
      let type = '原创';
      if (article.textContent.includes('已转帖')) type = '转发';
      if (article.textContent.includes('回复')) type = '互动';
      
      // 时间
      const timeEl = article.querySelector('time');
      const time = timeEl ? timeEl.getAttribute('datetime') : '';
      const timeText = timeEl ? timeEl.textContent : '';
      
      // 文本内容
      const textEl = article.querySelector('[data-testid=\"tweetText\"]');
      const text = textEl ? textEl.textContent : '';
      
      // 链接
      const linkEl = article.querySelector('a[href*=\"/status/\"]');
      const url = linkEl ? 'https://x.com' + linkEl.getAttribute('href') : '';
      const tweetId = url.match(/status\/(\d+)/)?.[1] || '';
      
      // 视频检测
      const videoEl = article.querySelector('video');
      const hasVideo = !!videoEl;
      const videoUrl = videoEl ? videoEl.src : '';
      
      // 互动数据
      const replyEl = article.querySelector('[data-testid=\"reply\"]');
      const retweetEl = article.querySelector('[data-testid=\"retweet\"]');
      const likeEl = article.querySelector('[data-testid=\"like\"]');
      
      const replies = replyEl ? replyEl.textContent.replace(/[^0-9]/g, '') : '0';
      const retweets = retweetEl ? retweetEl.textContent.replace(/[^0-9]/g, '') : '0';
      const likes = likeEl ? likeEl.textContent.replace(/[^0-9]/g, '') : '0';
      
      // 是否置顶
      const pinned = article.textContent.includes('已置顶');
      
      if (text && time) {
        tweets.push({
          id: tweetId,
          type,
          time,
          timeText,
          text: text.substring(0, 500),
          url,
          replies,
          retweets,
          likes,
          pinned,
          hasVideo,
          videoUrl,
          lastUpdate: new Date().toISOString()
        });
      }
    } catch (e) {
      // 忽略解析错误
    }
  });
  
  return JSON.stringify({
    count: tweets.length,
    tweets: tweets,
    fetchTime: new Date().toISOString()
  });
}" 2>&1 | grep -v "^###" | grep -v "^$" | tail -1)

# 5. 保存到文件
if [ -n "$TWEETS" ] && [ "$TWEETS" != "null" ]; then
  echo "$TWEETS" | jq '.' > "$OUTPUT_FILE" 2>/dev/null || echo "$TWEETS" > "$OUTPUT_FILE"
else
  echo '{"count":0,"tweets":[],"fetchTime":"'$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")'"}' > "$OUTPUT_FILE"
fi

# 6. 合并到主文件（遵循12小时规则）
MAIN_FILE="$DATA_DIR/tweets_merged.json"
if [ -f "$MAIN_FILE" ] && [ -s "$MAIN_FILE" ]; then
  # 读取现有数据和新数据
  OLD_TWEETS=$(jq -r '.tweets // []' "$MAIN_FILE" 2>/dev/null || echo "[]")
  NEW_TWEETS=$(jq -r '.tweets // []' "$OUTPUT_FILE" 2>/dev/null || echo "[]")
  
  # 使用 jq 合并（12小时规则：超过12小时的推文保留旧版本，新推文添加）
  jq -n --argjson old "$OLD_TWEETS" --argjson new "$NEW_TWEETS" '{
    tweets: (
      ($old + $new) | 
      group_by(.id) | 
      map(
        if length == 1 then .[0]
        else
          (.[0] as $existing | .[1] as $incoming |
            if ($existing.lastUpdate and 
                ((now - ($existing.lastUpdate | fromdateiso8601)) > 43200)) then
              $existing
            else
              $incoming
            end
          )
        end
      )
    ),
    count: (($old + $new) | group_by(.id) | length),
    lastUpdate: (now | todate)
  }' > "$MAIN_FILE.tmp" && mv "$MAIN_FILE.tmp" "$MAIN_FILE"
else
  cp "$OUTPUT_FILE" "$MAIN_FILE"
fi

# 7. 输出统计
if [ -f "$OUTPUT_FILE" ] && [ -s "$OUTPUT_FILE" ]; then
  COUNT=$(jq -r '.count' "$OUTPUT_FILE" 2>/dev/null || echo "0")
else
  COUNT="0"
fi
echo "✅ 完成！抓取 $COUNT 条推文"
echo "📁 保存到: $OUTPUT_FILE"

# 8. 清理旧视频文件（保留最近 60 天，文本永久保留）
find "$DATA_DIR/videos" -type f -mtime +60 -delete 2>/dev/null || true

echo "🎯 完成时间: $(date '+%Y-%m-%d %H:%M:%S')"
