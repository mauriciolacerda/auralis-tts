# 🚀 Deploy Rápido no RunPod

## Método 1: Docker Hub (Recomendado - Mais Confiável)

### 1. Build e Push (Local)
```bash
# Build apenas os arquivos essenciais
docker build -t seu-usuario/auralis-tts:latest .
docker push seu-usuario/auralis-tts:latest
```

### 2. Configurar no RunPod
```
Container Image: seu-usuario/auralis-tts:latest
Container Disk: 20 GB

Environment Variables:
- MODEL_NAME=AstraMindAI/xttsv2
- CACHE_DIR=/workspace/models
- MAX_WORKERS=2

Volume: /workspace (10 GB)
```

---

## Método 2: GitHub + Docker Build no RunPod (Mais Rápido)

### 1. Fazer Push para GitHub
```bash
cd d:\ai\auralis
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/seu-usuario/auralis-runpod.git
git push -u origin main
```

### 2. No RunPod use esta imagem base:
```
nvidia/cuda:11.8.0-cudnn8-runtime-ubuntu22.04
```

### 3. Container Start Command:
```bash
apt-get update && apt-get install -y git python3-pip build-essential portaudio19-dev ffmpeg && \
git clone https://github.com/seu-usuario/auralis-runpod.git /app && \
cd /app && \
pip install auralis runpod huggingface_hub && \
chmod +x *.sh && \
./entrypoint.sh python handler.py
```

---

## Método 3: Sincronização Direta (Mais Experimental)

### Use RunPod CLI para sincronizar apenas código:
```bash
# Instalar RunPod CLI
pip install runpod

# Sync apenas arquivos Python
runpod sync --include "*.py" --include "*.sh" /app
```

---

## 🎯 Qual Usar?

| Método | Velocidade | Confiabilidade | Recomendado |
|--------|-----------|----------------|-------------|
| Docker Hub | ⭐⭐ | ⭐⭐⭐ | ✅ Produção |
| GitHub + Build | ⭐⭐⭐ | ⭐⭐ | 🔧 Desenvolvimento |
| RunPod Sync | ⭐⭐⭐ | ⭐ | 🧪 Testes |

---

## ⚡ Dica Pro

Para desenvolvimento rápido, use **GitHub + Build no RunPod**:

1. Edite arquivos localmente
2. `git push` (segundos)
3. No RunPod, recrie o container (usa start command que faz git pull)
4. Muito mais rápido que fazer docker push!

### Vantagens:
- ✅ Não precisa esperar upload de imagem Docker
- ✅ Apenas código muda (~100KB vs ~5GB)
- ✅ Git push é muito mais rápido
- ✅ Pode fazer rolling updates

### Desvantagens:
- ❌ Mais instável
- ❌ Depende do GitHub estar online
- ❌ Build acontece no RunPod (consome tempo de GPU)

---

## 📝 Environment Variables Essenciais

```bash
MODEL_NAME=AstraMindAI/xttsv2
CACHE_DIR=/workspace/models
MAX_WORKERS=2
HF_HOME=/workspace/huggingface
```

**NÃO adicione:**
- `GPT_MODEL_NAME` (causava o erro)
- `DOWNLOAD_MODELS=true` (já baixa automaticamente)
