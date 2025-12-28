# Auralis TTS - RunPod Deployment

Deploy do [Auralis TTS](https://github.com/astramind-ai/Auralis) no RunPod para conversão de texto em fala (TTS) de alta performance com clonagem de voz.

## 🌟 Características

- **Alta Performance**: Processa textos longos rapidamente usando batching inteligente
- **Clonagem de Voz**: Clone vozes a partir de amostras curtas de áudio
- **Multi-idioma**: Suporta 17+ idiomas (EN, ES, FR, DE, IT, PT, PL, TR, RU, NL, CS, AR, ZH, HU, KO, JA, HI)
- **Otimizado para RunPod**: Interface compatível com RunPod Serverless
- **Streaming**: Suporte para streaming de áudio em textos longos
- **Melhorias de Áudio**: Redução de ruído, normalização e melhoria de clareza

## 🚀 Deploy no RunPod

### 1. Build da Imagem Docker

```bash
docker build -t your-dockerhub-username/auralis-tts:latest .
docker push your-dockerhub-username/auralis-tts:latest
```

### 2. Criar Template no RunPod

1. Acesse [RunPod Templates](https://www.runpod.io/console/serverless/user/templates)
2. Clique em "New Template"
3. Configure:
   - **Template Name**: `auralis-tts`
   - **Container Image**: `your-dockerhub-username/auralis-tts:latest`
   - **Container Disk**: 20 GB (mínimo)
   - **Volume Disk**: 10 GB (para cache de modelos)
   - **Environment Variables**:
     ```
     MODEL_NAME=AstraMindAI/xttsv2
     GPT_MODEL_NAME=AstraMindAI/xtts2-gpt
     MAX_CONCURRENCY=8
     DOWNLOAD_MODELS=true
     ```

### 3. Deploy no Serverless

1. Acesse [RunPod Serverless](https://www.runpod.io/console/serverless)
2. Clique em "New Endpoint"
3. Selecione seu template
4. Configure:
   - **Endpoint Name**: `auralis-tts`
   - **GPUs**: Selecione GPU desejada (RTX 3090/4090 recomendado)
   - **Workers**: Configure conforme necessidade
   - **Max Workers**: 3-5 (recomendado)
   - **Idle Timeout**: 30 segundos
   - **Execution Timeout**: 300 segundos

## 📦 Uso Local (Docker Compose)

### Pré-requisitos
- Docker e Docker Compose
- NVIDIA GPU com drivers instalados
- NVIDIA Container Toolkit

### Iniciar o Serviço

```bash
# Clone ou copie os arquivos
cd auralis

# Build e iniciar
docker-compose up -d

# Ver logs
docker-compose logs -f

# Parar
docker-compose down
```

O serviço estará disponível em `http://localhost:8000`

## 🔧 API RunPod

### Formato de Requisição

```json
{
  "input": {
    "text": "Olá! Este é um teste do Auralis TTS.",
    "speaker_files": ["<base64_encoded_audio>"],
    "language": "pt",
    "temperature": 0.75,
    "top_p": 0.85,
    "top_k": 50,
    "repetition_penalty": 5.0,
    "enhance_speech": true,
    "stream": false,
    "output_format": "wav"
  }
}
```

### Parâmetros

| Parâmetro | Tipo | Obrigatório | Padrão | Descrição |
|-----------|------|-------------|--------|-----------|
| `text` | string | Sim | - | Texto para converter em fala |
| `speaker_files` | array | Não | [] | Áudios de referência em base64 para clonagem |
| `language` | string | Não | "auto" | Código do idioma (en, pt, es, etc) |
| `temperature` | float | Não | 0.75 | Criatividade (0.5-1.0) |
| `top_p` | float | Não | 0.85 | Nucleus sampling (0.5-1.0) |
| `top_k` | int | Não | 50 | Top-K sampling (0-100) |
| `repetition_penalty` | float | Não | 5.0 | Penalidade de repetição (1.0-10.0) |
| `enhance_speech` | bool | Não | true | Melhorar qualidade do áudio |
| `stream` | bool | Não | false | Modo streaming |
| `output_format` | string | Não | "wav" | Formato de saída (wav, mp3, flac) |

### Formato de Resposta

```json
{
  "audio": "<base64_encoded_audio>",
  "sample_rate": 24000,
  "format": "wav",
  "text_length": 35,
  "duration_seconds": 2.5
}
```

## 💡 Exemplos de Uso

### Python com RunPod SDK

```python
import runpod
import base64

# Configurar RunPod
runpod.api_key = "your-api-key"

# Ler áudio de referência (opcional)
with open("speaker_reference.wav", "rb") as f:
    speaker_audio = base64.b64encode(f.read()).decode('utf-8')

# Fazer requisição
endpoint = runpod.Endpoint("your-endpoint-id")
response = endpoint.run_sync({
    "text": "Olá! Este é um exemplo de conversão de texto em fala usando Auralis.",
    "speaker_files": [speaker_audio],
    "language": "pt",
    "enhance_speech": True
})

# Salvar áudio gerado
if 'audio' in response:
    audio_data = base64.b64decode(response['audio'])
    with open("output.wav", "wb") as f:
        f.write(audio_data)
    print(f"Áudio gerado: {response['duration_seconds']:.2f} segundos")
```

### Python com Requests

```python
import requests
import base64

url = "https://api.runpod.ai/v2/your-endpoint-id/run"
headers = {
    "Authorization": "Bearer your-api-key",
    "Content-Type": "application/json"
}

# Preparar requisição
payload = {
    "input": {
        "text": "Texto para conversão em fala.",
        "language": "pt",
        "temperature": 0.75
    }
}

# Enviar requisição
response = requests.post(url, json=payload, headers=headers)
job_id = response.json()['id']

# Aguardar resultado
status_url = f"https://api.runpod.ai/v2/your-endpoint-id/status/{job_id}"
while True:
    status = requests.get(status_url, headers=headers).json()
    if status['status'] == 'COMPLETED':
        result = status['output']
        audio_data = base64.b64decode(result['audio'])
        with open("output.wav", "wb") as f:
            f.write(audio_data)
        break
    elif status['status'] == 'FAILED':
        print(f"Erro: {status.get('error')}")
        break
    time.sleep(1)
```

### cURL

```bash
# Iniciar job
curl -X POST https://api.runpod.ai/v2/your-endpoint-id/run \
  -H "Authorization: Bearer your-api-key" \
  -H "Content-Type: application/json" \
  -d '{
    "input": {
      "text": "Olá! Este é um teste.",
      "language": "pt"
    }
  }'

# Verificar status (use o ID retornado)
curl https://api.runpod.ai/v2/your-endpoint-id/status/job-id \
  -H "Authorization: Bearer your-api-key"
```

## ⚙️ Variáveis de Ambiente

| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `MODEL_NAME` | AstraMindAI/xttsv2 | Nome do modelo principal |
| `GPT_MODEL_NAME` | AstraMindAI/xtts2-gpt | Nome do modelo GPT |
| `MAX_CONCURRENCY` | 8 | Nível de concorrência (afeta uso de memória) |
| `HF_HOME` | /root/.cache/huggingface | Diretório de cache do Hugging Face |
| `DOWNLOAD_MODELS` | true | Baixar modelos na inicialização |

## 📊 Performance

**NVIDIA RTX 3090:**
- Frases curtas (< 100 chars): ~1 segundo
- Textos médios (< 1000 chars): ~5-10 segundos
- Livros completos (~500K chars, concorrência 36): ~10 minutos

**Uso de Memória:**
- Base (concurrency=1): ~2.5GB VRAM
- Alto (concurrency=20): ~5.3GB VRAM

## 🛠️ Desenvolvimento

### Estrutura de Arquivos

```
auralis/
├── Dockerfile              # Imagem Docker
├── docker-compose.yml      # Configuração local
├── handler.py             # Handler RunPod
├── entrypoint.sh          # Script de inicialização
├── download_models.sh     # Download de modelos
├── requirements.txt       # Dependências Python
└── README.md             # Esta documentação
```

### Build Local

```bash
docker build -t auralis-tts:latest .
```

### Testar Localmente

```bash
# Com docker-compose
docker-compose up

# Ou diretamente
docker run --gpus all -p 8000:8000 \
  -e MODEL_NAME=AstraMindAI/xttsv2 \
  -e GPT_MODEL_NAME=AstraMindAI/xtts2-gpt \
  auralis-tts:latest
```

## 🔍 Troubleshooting

### Container não inicia
- Verifique se a GPU está disponível: `nvidia-smi`
- Verifique logs: `docker-compose logs -f`
- Confirme que o NVIDIA Container Toolkit está instalado

### Erro de memória
- Reduza `MAX_CONCURRENCY` para um valor menor (ex: 4)
- Use GPU com mais VRAM
- Processe textos menores

### Modelos não baixam
- Verifique conexão com internet
- Confirme que `DOWNLOAD_MODELS=true`
- Verifique espaço em disco disponível

### Qualidade do áudio ruim
- Use áudio de referência de melhor qualidade
- Ative `enhance_speech: true`
- Ajuste parâmetros de geração (temperature, repetition_penalty)

## 📝 Licença

- **Codebase**: Apache 2.0
- **Modelo XTTSv2**: [Coqui AI License](https://coqui.ai/cpml)

## 🔗 Links

- [Auralis GitHub](https://github.com/astramind-ai/Auralis)
- [RunPod Documentation](https://docs.runpod.io/)
- [Astramind AI](https://astramind.ai/)

## 🤝 Contribuindo

Contribuições são bem-vindas! Veja o repositório original do Auralis para guidelines.
