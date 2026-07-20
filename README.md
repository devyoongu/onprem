# onprem — 로컬 LLM (Ollama + Gemma 4 E2B)

Intel 맥미니(6코어 i7, 16GB RAM)에서 로컬 LLM을 단순 질의응답 용도로 운영하기 위한 구성.

## 구성 요약

| 항목 | 내용 |
|------|------|
| 엔진 | Ollama |
| 모델 | `gemma4:e2b` (약 7.2GB, CPU 추론 ~5.2 tok/s) |
| API | Ollama 기본 API + OpenAI 호환 API (`/v1`) |
| 접근 | LAN 개방 — `OLLAMA_HOST=0.0.0.0:11434` |
| 실행 | 전용 LaunchAgent (`com.ollama.serve.plist`), 로그인 시 자동 시작 |

> **왜 brew services가 아니라 전용 LaunchAgent인가**: `brew services start/restart`는 실행할 때마다
> Homebrew formula에서 plist를 재생성하며 수동으로 추가한 `OLLAMA_HOST`를 덮어쓴다.
> 그래서 brew 서비스는 중지하고, LAN 바인딩을 유지하는 자체 LaunchAgent로 실행한다.

## 설치

```bash
./setup.sh
```

수동으로 하려면:

```bash
brew install ollama
ollama pull gemma4:e2b
brew services stop ollama 2>/dev/null || true
cp com.ollama.serve.plist ~/Library/LaunchAgents/
launchctl bootout gui/$(id -u)/com.ollama.serve 2>/dev/null || true
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.ollama.serve.plist
```

## 사용법 1 — Ollama 기본 API

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "gemma4:e2b",
  "prompt": "대한민국의 수도는?",
  "stream": false
}'
```

응답 JSON의 `response` 필드에 답이 담긴다. LAN의 다른 기기에서는 `localhost`를 맥미니 IP로 교체.

## 사용법 2 — OpenAI SDK 인터페이스

Ollama는 OpenAI 호환 엔드포인트(`/v1`)를 제공하므로, 공식 `openai` SDK를 `base_url`만 바꿔 그대로 쓸 수 있다.

```bash
pip install openai
python openai_example.py
```

핵심 코드 (`openai_example.py` 참고):

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:11434/v1", api_key="ollama")  # 인증 없음, 아무 키나
resp = client.chat.completions.create(
    model="gemma4:e2b",
    messages=[{"role": "user", "content": "대한민국의 수도는?"}],
)
print(resp.choices[0].message.content)
```

curl로 직접 호출:

```bash
curl http://localhost:11434/v1/chat/completions -H "Content-Type: application/json" -d '{
  "model": "gemma4:e2b",
  "messages": [{"role": "user", "content": "대한민국의 수도는?"}]
}'
```

다른 기기에서 쓰려면 `base_url`을 `http://<맥미니-IP>:11434/v1` 로 지정
(예: `BASE_URL=http://<맥미니-IP>:11434/v1 python openai_example.py`).

맥미니 IP 확인:

```bash
ipconfig getifaddr en1   # Wi-Fi. 유선은 en0
```

## 주의 사항

- **IP 변동**: Wi-Fi IP는 재접속 시 바뀔 수 있음 → 공유기에서 고정(예약) IP 권장.
- **방화벽**: 다른 기기에서 첫 접속 시 맥미니의 "들어오는 연결 허용" 팝업을 허용.
- **보안**: Ollama에는 인증이 없다. 신뢰된 사설망에서만 사용하고 인터넷에 직접 노출하지 말 것.

## 향후 옵션

- 품질을 높이려면 `gemma4:e4b`(약 9.6GB, 16GB RAM에서 빠듯) 시도.
