#!/bin/bash

# Script para build e push rápido da imagem Docker para RunPod
# Usa Dockerfile.git que é menor e mais rápido

set -e

DOCKER_USER="${DOCKER_USER:-mauricioalacerda}"
IMAGE_NAME="${IMAGE_NAME:-auralis-tts}"
TAG="${TAG:-latest}"
FULL_IMAGE="${DOCKER_USER}/${IMAGE_NAME}:${TAG}"

echo "========================================"
echo "Build e Deploy Auralis TTS"
echo "========================================"
echo "Image: ${FULL_IMAGE}"
echo ""

# Opção 1: Build com código local (padrão)
echo "Fazendo build da imagem..."
docker build -t ${FULL_IMAGE} -f Dockerfile .

echo ""
echo "Fazendo push da imagem..."
docker push ${FULL_IMAGE}

echo ""
echo "========================================"
echo "✓ Deploy concluído!"
echo "========================================"
echo ""
echo "Use esta imagem no RunPod:"
echo "${FULL_IMAGE}"
echo ""
echo "Environment Variables no RunPod:"
echo "  MODEL_NAME=AstraMindAI/xttsv2"
echo "  CACHE_DIR=/workspace/models"
echo "  MAX_WORKERS=2"
echo ""
