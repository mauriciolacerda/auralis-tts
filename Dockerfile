# Use a imagem base oficial do Python com CUDA
FROM nvidia/cuda:11.8.0-cudnn8-runtime-ubuntu22.04

# Definir variáveis de ambiente
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHON_VERSION=3.10

# Instalar dependências do sistema
RUN apt-get update && apt-get install -y \
    python${PYTHON_VERSION} \
    python${PYTHON_VERSION}-dev \
    python3-pip \
    build-essential \
    portaudio19-dev \
    ffmpeg \
    git \
    wget \
    curl \
    && ln -sf /usr/bin/python${PYTHON_VERSION} /usr/bin/python \
    && ln -sf /usr/bin/python${PYTHON_VERSION} /usr/bin/python3 \
    && rm -rf /var/lib/apt/lists/*

# Atualizar pip
RUN python -m pip install --upgrade pip setuptools wheel

# Definir diretório de trabalho
WORKDIR /app

# Copiar requirements primeiro para cache de camadas do Docker
COPY requirements.txt .

# Instalar dependências do Python
RUN pip install --no-cache-dir -r requirements.txt

# Copiar scripts e handler
COPY entrypoint.sh download_models.sh handler.py ./

# Tornar scripts executáveis
RUN chmod +x entrypoint.sh download_models.sh

# Criar diretório para modelos
RUN mkdir -p /models

# Expor porta para a API
EXPOSE 8000

# Definir entrypoint
ENTRYPOINT ["/app/entrypoint.sh"]

# Comando padrão
CMD ["python", "-u", "handler.py"]
