#!/usr/bin/env bash
# Ollama + Gemma 4 E2B 온프렘 설치 스크립트 (macOS, Homebrew 필요)
set -euo pipefail

MODEL="gemma4:e2b"
PLIST_SRC="$(cd "$(dirname "$0")" && pwd)/com.ollama.serve.plist"
PLIST_DST="$HOME/Library/LaunchAgents/com.ollama.serve.plist"

echo "==> Ollama 설치"
command -v ollama >/dev/null 2>&1 || brew install ollama

echo "==> 모델 다운로드: $MODEL"
ollama pull "$MODEL"

echo "==> brew 서비스 중지 (plist 재생성으로 LAN 설정이 덮어써지는 것 방지)"
brew services stop ollama 2>/dev/null || true

echo "==> LaunchAgent 설치 및 로드 (LAN 바인딩 0.0.0.0:11434)"
cp "$PLIST_SRC" "$PLIST_DST"
launchctl bootout "gui/$(id -u)/com.ollama.serve" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST_DST"

echo "==> 서버 응답 대기"
for i in $(seq 1 20); do
  if curl -s -m 2 http://localhost:11434/api/tags >/dev/null 2>&1; then
    echo "OK: 서버 응답 (${i}s)"; break
  fi
  sleep 1
done

IP="$(ipconfig getifaddr en1 2>/dev/null || ipconfig getifaddr en0 2>/dev/null || echo '<맥미니-IP>')"
echo
echo "완료. API 주소: http://${IP}:11434"
echo "테스트: curl http://localhost:11434/api/generate -d '{\"model\":\"$MODEL\",\"prompt\":\"안녕?\",\"stream\":false}'"
