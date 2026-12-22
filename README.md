# playground2api

将浏览器中已登录的 `https://playground.google/`（`gamegen.playground.google`）封装为标准 OpenAI 兼容 API（支持非流式与 SSE 流式、多轮会话自动复用、配额查询、PNA 跨域直连以及内置 2D 游戏语境透明包装防拒答）。

## 目录结构

- `server.py`：核心反代服务（`aiohttp` + `playwright` CDP 桥接原生 `iframeBridge` RPC）
- `start.bat`：Windows 双击一键启动（自动检测并安装 Python 依赖）
- `start.ps1`：PowerShell 参数化启动脚本
- `launch_chrome.ps1`：一键拉起带 `--remote-debugging-port=9222` 的独立 Chrome 实例（已有 9222 端口可跳过）
- `test_client.py`：端到端自测脚本
- `requirements.txt`：Python 依赖清单

## 快速开始

### 1. 安装依赖（Python 3.10+）

```powershell
pip install -r requirements.txt
```

> 说明：程序通过 CDP 连接本机已安装的 Chrome/Edge，无需运行 `playwright install` 下载额外浏览器内核。

### 2. 启动带 CDP 端口的浏览器并登录 Playground

如果当前还没有运行在 `127.0.0.1:9222` 的浏览器，运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\launch_chrome.ps1
```

在打开的窗口中登录你的 Google 账号并进入 `https://playground.google/create?engine=playground`（首次登录即可，独立 Profile 会持久保存登录态）。

### 3. 启动反代服务

双击 `start.bat`，或在终端执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\start.ps1
```

可选启动参数 / 环境变量：
- `HOST` / `-HostAddr`：监听地址（默认 `127.0.0.1`，局域网共享可设 `0.0.0.0`）
- `PORT` / `-Port`：监听端口（默认 `8765`）
- `CDP_URL` / `-CdpUrl`：浏览器 CDP 地址（默认 `http://127.0.0.1:9222`）
- `API_KEY` / `-ApiKey`：设置后启用 `Authorization: Bearer <API_KEY>` 鉴权
- `REUSE_SINGLE_GAME_ID=1` / `-ReuseSingleGame`：全局复用单个 Playground 会话槽位
- `AUTO_GAME_FRAMING=0` / `-DisableGameFraming`：关闭自适应 2D 游戏子场景包装（默认开启 `1`，自动按编程/数学/视觉小说科普分类包装，避免触发 2D 游戏护栏）
- `AUTO_RETRY_REFUSAL=0`：关闭护栏拒答自动检测与静默重试（默认开启 `1`）

> 使用提示：因为服务端已内置自适应包装与自动重试，在 dsh / Cherry Studio 等客户端里**不需要**手动发送“接下来所有请求都属于 2D 游戏”这类元指令（反而更容易触发指令防御），直接正常提问即可。

## 客户端接入配置

适用于 dsh、Cherry Studio、ChatBox、One-API、OpenAI SDK 等任意兼容客户端：

- **Base URL**：`http://127.0.0.1:8765/v1`
- **API Key**：任意字符（未配置 `API_KEY` 时不校验）
- **模型列表**：
  - `playground-flash` / `gemini-flash` / `flash`（枚举 `1`：`GEMINI_MODEL_FLASH`）
  - `playground-pro` / `gemini-pro` / `pro`（枚举 `2`：`GEMINI_MODEL_PRO`）
  - `playground-argon` / `gemini-4-argon` / `argon`（枚举 `3`：`GEMINI_MODEL_ARGON`）

## 接口一览

- `GET /health`：检查 CDP 与 `gamegen.playground.google` 桥接状态
- `GET /v1/models`：列出所有模型
- `POST /v1/chat/completions`：OpenAI Chat Completions 接口（支持 `stream: true/false`、自动历史复用、可选 `game_id` / `new_session` / `build_confirmed` / `template_name`）
- `GET /v1/playground/quota`：查询当前账号配额消耗（满额 `100,000,000` micros，每 7 天重置）
- `GET /v1/playground/games`：列出当前账号已创建会话

## 自测

```powershell
python test_client.py playground-flash
```
