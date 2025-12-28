#!/bin/bash

# Entrypoint script para Auralis TTS no RunPod

set -e

echo "========================================"
echo "Auralis TTS - Inicialização"
echo "========================================"

# Verificar se GPU está disponível
if command -v nvidia-smi &> /dev/null; then
    echo "GPU detectada:"
    nvidia-smi --query-gpu=name,memory.total,memory.free --format=csv,noheader
else
    echo "⚠️  Aviso: GPU não detectada!"
fi

# Configurar variáveis de ambiente
export PYTHONUNBUFFERED=1
export HF_HOME="${HF_HOME:-/root/.cache/huggingface}"

# Criar diretórios necessários
mkdir -p "$HF_HOME"
mkdir -p /tmp

# Verificar se os modelos precisam ser baixados
if [ "${DOWNLOAD_MODELS:-false}" = "true" ] || [ ! -d "$HF_HOME/hub" ]; then
    echo "Baixando modelos..."
    bash /app/download_models.sh
else
    echo "Modelos já existentes, pulando download."
fi

echo "========================================"
echo "Configuração:"
echo "  MODEL_NAME: ${MODEL_NAME:-AstraMindAI/xttsv2}"
echo "  GPT_MODEL_NAME: ${GPT_MODEL_NAME:-AstraMindAI/xtts2-gpt}"
echo "  MAX_CONCURRENCY: ${MAX_CONCURRENCY:-8}"
echo "  HF_HOME: $HF_HOME"
echo "========================================"

# Executar comando fornecido
echo "Iniciando aplicação..."
exec "$@"
