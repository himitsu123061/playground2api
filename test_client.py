import json
import sys
import httpx

BASE = "http://127.0.0.1:8765"


def main():
    model = sys.argv[1] if len(sys.argv) > 1 else "playground-helium"
    with httpx.Client(timeout=120.0) as client:
        print("=== 1. GET /health ===")
        r = client.get(f"{BASE}/health")
        print(r.status_code, r.text)

        print("\n=== 2. GET /v1/models ===")
        r = client.get(f"{BASE}/v1/models")
        print(r.status_code, [m["id"] for m in r.json().get("data", [])])

        print("\n=== 3. GET /v1/playground/quota ===")
        r = client.get(f"{BASE}/v1/playground/quota")
        print(r.status_code, r.text)

        print(f"\n=== 4. POST /v1/chat/completions (model={model}, stream=False) ===")
        payload = {
            "model": model,
            "stream": False,
            "messages": [
                {
                    "role": "user",
                    "content": "我想做一个极简的接苹果小游戏，请先用3句话给我一个核心玩法建议，暂时不要开始构建。",
                }
            ],
        }
        r = client.post(f"{BASE}/v1/chat/completions", json=payload)
        print("Status:", r.status_code)
        print("Headers:", {k: v for k, v in r.headers.items() if k.lower().startswith("x-playground")})
        try:
            data = r.json()
            print(json.dumps(data, ensure_ascii=False, indent=2)[:2500])
        except Exception:
            print(r.text[:1500])


if __name__ == "__main__":
    main()
