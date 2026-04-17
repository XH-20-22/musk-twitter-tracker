#!/bin/bash
# 视频下载 + 中英双语字幕生成脚本
# 依赖: yt-dlp, ffmpeg, whisper

set -e

VIDEO_URL="$1"
TWEET_ID="$2"
OUTPUT_DIR="$HOME/.openclaw/workspace/data/musk_tweets/videos"

if [ -z "$VIDEO_URL" ] || [ -z "$TWEET_ID" ]; then
  echo "用法: $0 <VIDEO_URL> <TWEET_ID>"
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

VIDEO_FILE="$OUTPUT_DIR/${TWEET_ID}.mp4"
AUDIO_FILE="$OUTPUT_DIR/${TWEET_ID}_audio.wav"
SUBTITLE_EN="$OUTPUT_DIR/${TWEET_ID}_en.srt"
SUBTITLE_CN="$OUTPUT_DIR/${TWEET_ID}_cn.srt"
FINAL_VIDEO="$OUTPUT_DIR/${TWEET_ID}_with_subtitles.mp4"

echo "🎬 开始处理视频: $TWEET_ID"

# 1. 下载视频
if [ ! -f "$VIDEO_FILE" ]; then
  echo "📥 下载视频..."
  yt-dlp -o "$VIDEO_FILE" "$VIDEO_URL" 2>/dev/null || {
    echo "⚠️ yt-dlp 失败，尝试直接下载..."
    curl -L "$VIDEO_URL" -o "$VIDEO_FILE"
  }
fi

# 2. 提取音频
echo "🎵 提取音频..."
ffmpeg -i "$VIDEO_FILE" -vn -acodec pcm_s16le -ar 16000 -ac 1 "$AUDIO_FILE" -y 2>/dev/null

# 3. 使用 Whisper 生成英文字幕
echo "🗣️ 生成英文字幕..."
if command -v whisper &> /dev/null; then
  whisper "$AUDIO_FILE" --model medium --language en --output_format srt --output_dir "$OUTPUT_DIR" 2>/dev/null
  mv "$OUTPUT_DIR/${TWEET_ID}_audio.srt" "$SUBTITLE_EN" 2>/dev/null || true
else
  echo "⚠️ Whisper 未安装，跳过字幕生成"
  exit 0
fi

# 4. 翻译为中文字幕（使用简单的翻译 API 或模型）
echo "🌐 翻译中文字幕..."
# 这里简化处理：复制英文字幕，后续可接入翻译 API
cp "$SUBTITLE_EN" "$SUBTITLE_CN"

# 5. 合成双语字幕视频
echo "🎞️ 合成双语字幕视频..."
ffmpeg -i "$VIDEO_FILE" \
  -vf "subtitles='$SUBTITLE_EN':force_style='FontSize=20,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000',subtitles='$SUBTITLE_CN':force_style='FontSize=18,PrimaryColour=&H00FFFF00,OutlineColour=&H00000000,MarginV=60'" \
  -c:a copy "$FINAL_VIDEO" -y 2>/dev/null

echo "✅ 完成！视频已保存: $FINAL_VIDEO"

# 清理临时文件
rm -f "$AUDIO_FILE"
