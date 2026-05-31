# self-hosted-ai-stack

A complete, self-hosted AI infrastructure stack deployable on any VPS or homelab server. No API keys required — all models run locally.

## Stack

| Service | Port | Description |
|---------|------|-------------|
| [Ollama](https://ollama.ai) | 11434 | Local LLM inference engine |
| [Open WebUI](https://openwebui.com) | 3000 | Web interface for chat (ChatGPT-like) |
| [n8n](https://n8n.io) | 5678 | Workflow automation (AI pipelines) |
| [Qdrant](https://qdrant.tech) | 6333 | Vector database for RAG |

## Requirements

| | Minimum | Recommended |
|---|---|---|
| RAM | 8 GB | 16 GB+ |
| Storage | 20 GB | 50 GB+ |
| CPU | 4 cores | 8 cores+ |
| GPU | Not required | NVIDIA (speeds up inference 10x) |

## Quick start

```bash
git clone https://github.com/YOUR_USERNAME/self-hosted-ai-stack.git
cd self-hosted-ai-stack

# 1. Configure
cp .env.example .env
# Edit .env — at minimum set WEBUI_SECRET_KEY

# 2. Start the stack
docker compose up -d

# 3. Pull your first model (Llama 3.2 — 3B, fast on CPU)
./scripts/pull-models.sh llama3.2

# 4. Open the web UI
open http://localhost:3000
```

## Available model presets

```bash
./scripts/pull-models.sh small    # llama3.2:3b (2GB, fast CPU)
./scripts/pull-models.sh medium   # llama3.1:8b (5GB, good CPU)
./scripts/pull-models.sh code     # qwen2.5-coder:7b (5GB, coding)
./scripts/pull-models.sh large    # llama3.1:70b (40GB, needs GPU)
```

## n8n AI workflow examples

See `config/n8n/` for ready-to-import workflow templates:
- `summarize-documents.json` — Summarize PDFs via Ollama
- `chat-with-docs.json` — RAG over a folder of documents
- `slack-bot.json` — Slack bot powered by local LLM

## Updating

```bash
docker compose pull && docker compose up -d
```
