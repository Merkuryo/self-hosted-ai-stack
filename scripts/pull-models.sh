#!/usr/bin/env bash
# pull-models.sh — Pull Ollama models by preset or name
# Usage: ./scripts/pull-models.sh [PRESET|MODEL_NAME]
# Presets: small, medium, code, large, embedding

set -euo pipefail

declare -A PRESETS=(
  [small]="llama3.2:3b"           # 2GB — fast on CPU
  [medium]="llama3.1:8b"          # 5GB — good quality on CPU
  [code]="qwen2.5-coder:7b"       # 5GB — best for code tasks
  [large]="llama3.1:70b"          # 40GB — needs GPU
  [embedding]="nomic-embed-text"  # 270MB — for RAG/vector search
)

pull_model() {
  local model="$1"
  echo "Pulling: $model"
  docker compose exec -T ollama ollama pull "$model"
  echo "Done: $model"
}

main() {
  local target="${1:-small}"

  if [[ -v PRESETS[$target] ]]; then
    pull_model "${PRESETS[$target]}"
  else
    # Treat as direct model name
    pull_model "$target"
  fi
}

main "$@"
