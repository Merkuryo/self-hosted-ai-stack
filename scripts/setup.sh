#!/usr/bin/env bash
# setup.sh — First-time setup for self-hosted-ai-stack
# Run once after: cp .env.example .env && nano .env

set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
log()  { echo -e "${GREEN}[+]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }

check_requirements() {
  log "Checking requirements..."
  command -v docker      &>/dev/null || { echo "Docker not found. Install: https://docs.docker.com/get-docker/"; exit 1; }
  command -v docker      &>/dev/null && docker compose version &>/dev/null || { echo "Docker Compose v2 not found"; exit 1; }
  [[ -f .env ]] || { echo ".env file not found. Run: cp .env.example .env && nano .env"; exit 1; }
  log "Requirements OK"
}

check_secret_key() {
  if grep -q "change_me_generate" .env; then
    warn "Generating WEBUI_SECRET_KEY automatically..."
    local key
    key=$(openssl rand -hex 32)
    sed -i "s|change_me_generate_with_openssl_rand_hex_32|$key|" .env
    log "Secret key generated"
  fi
}

start_stack() {
  log "Starting stack..."
  docker compose pull
  docker compose up -d
  log "Stack started"
}

wait_for_ollama() {
  log "Waiting for Ollama to be ready..."
  local retries=20
  while [[ $retries -gt 0 ]]; do
    docker compose exec -T ollama curl -sf http://localhost:11434/api/tags &>/dev/null && break
    retries=$((retries-1))
    sleep 3
  done
  [[ $retries -eq 0 ]] && { echo "Ollama failed to start. Check: docker compose logs ollama"; exit 1; }
  log "Ollama is ready"
}

pull_default_model() {
  log "Pulling default model (llama3.2:3b — ~2GB)..."
  docker compose exec -T ollama ollama pull llama3.2
  log "Model ready"
}

print_summary() {
  echo ""
  echo "╔══════════════════════════════════════╗"
  echo "║   Self-hosted AI Stack — Ready!       ║"
  echo "╠══════════════════════════════════════╣"
  echo "║  Open WebUI  →  http://localhost:3000  ║"
  echo "║  n8n         →  http://localhost:5678  ║"
  echo "║  Ollama API  →  http://localhost:11434 ║"
  echo "║  Qdrant      →  http://localhost:6333  ║"
  echo "╚══════════════════════════════════════╝"
}

main() {
  check_requirements
  check_secret_key
  start_stack
  wait_for_ollama
  pull_default_model
  print_summary
}

main "$@"
