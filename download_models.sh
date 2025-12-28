#!/bin/bash

# Script de download de modelos para Auralis TTS
# Este script faz o download e cache dos modelos

set -e

echo "========================================"
echo "Auralis TTS - Download de Modelos"
echo "========================================"

# Variáveis de ambiente
MODEL_NAME="${MODEL_NAME:-AstraMindAI/xttsv2}"
GPT_MODEL_NAME="${GPT_MODEL_NAME}"
CACHE_DIR="${CACHE_DIR:-/workspace/huggingface}"

echo "Model Name: $MODEL_NAME"
echo "GPT Model Name: ${GPT_MODEL_NAME:-não especificado}"
echo "Cache Directory: $CACHE_DIR"

# Criar diretório de cache se não existir
mkdir -p "$CACHE_DIR"

# Download dos modelos usando Python
python3 << 'EOF'
import os
from huggingface_hub import snapshot_download

# Configurar cache
model_name = os.getenv('MODEL_NAME', 'AstraMindAI/xttsv2')
gpt_model_name = os.getenv('GPT_MODEL_NAME')
cache_dir = os.getenv('CACHE_DIR', '/workspace/huggingface')

# Download modelo principal
print(f"\nBaixando modelo principal: {model_name}...")
try:
    snapshot_download(
        repo_id=model_name,
        cache_dir=cache_dir,
        resume_download=True,
        local_files_only=False
    )
    print(f"✓ Modelo principal baixado com sucesso!")
except Exception as e:
    print(f"✗ Erro ao baixar modelo principal: {e}")
    exit(1)

# Download modelo GPT (se especificado)
if gpt_model_name and gpt_model_name != 'None' and gpt_model_name.strip():
    print(f"\nBaixando modelo GPT: {gpt_model_name}...")
    try:
        snapshot_download(
            repo_id=gpt_model_name,
            cache_dir=cache_dir,
            resume_download=True,
            local_files_only=False
        )
        print(f"✓ Modelo GPT baixado com sucesso!")
    except Exception as e:
        print(f"✗ Erro ao baixar modelo GPT: {e}")
        print("⚠ Continuando sem modelo GPT...")
else:
    print("\n⚠ Modelo GPT não especificado, pulando...")

print("\n✓ Download de modelos concluído!")
EOF

echo "========================================"
echo "Download concluído!"
echo "========================================"
