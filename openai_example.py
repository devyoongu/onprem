"""OpenAI SDK로 로컬 Ollama(Gemma 4 E2B) 호출 예제.

Ollama는 OpenAI 호환 엔드포인트(/v1)를 제공하므로, 공식 openai SDK를
base_url만 바꿔 그대로 사용할 수 있다.

사전 준비:
    pip install openai
실행:
    python openai_example.py
    # 다른 기기: BASE_URL 환경변수에 http://<맥미니-IP>:11434/v1 지정
"""
import os
from openai import OpenAI

BASE_URL = os.environ.get("BASE_URL", "http://localhost:11434/v1")
MODEL = os.environ.get("MODEL", "gemma4:e2b")

# Ollama는 인증이 없지만 SDK가 api_key를 요구하므로 아무 값이나 넣는다.
client = OpenAI(base_url=BASE_URL, api_key="ollama")


def ask(question: str) -> str:
    resp = client.chat.completions.create(
        model=MODEL,
        messages=[{"role": "user", "content": question}],
    )
    return resp.choices[0].message.content


if __name__ == "__main__":
    print(ask("대한민국의 수도는 어디야? 한 문장으로 답해줘."))
