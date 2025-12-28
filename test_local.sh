#!/bin/bash

# Script de teste local para Auralis TTS

echo "========================================"
echo "Testando Auralis TTS Localmente"
echo "========================================"

# Verificar se o container está rodando
if ! docker ps | grep -q auralis-tts; then
    echo "Container não está rodando. Iniciando..."
    docker-compose up -d
    echo "Aguardando inicialização (60s)..."
    sleep 60
fi

# Testar com requisição simples
echo -e "\nEnviando requisição de teste..."

curl -X POST http://localhost:8000/run \
  -H "Content-Type: application/json" \
  -d @test_request.json \
  -o response.json

echo -e "\n\nResposta salva em response.json"

# Extrair e decodificar áudio se presente
if command -v jq &> /dev/null; then
    if jq -e '.output.audio' response.json > /dev/null 2>&1; then
        echo "Extraindo áudio..."
        jq -r '.output.audio' response.json | base64 -d > test_output.wav
        echo "✓ Áudio salvo em test_output.wav"
        
        # Mostrar informações
        echo -e "\nInformações do áudio gerado:"
        jq '{sample_rate, format, text_length, duration_seconds}' response.json
    else
        echo "❌ Nenhum áudio encontrado na resposta"
        echo "Resposta completa:"
        cat response.json | jq '.'
    fi
else
    echo "Instale 'jq' para processar a resposta JSON"
    cat response.json
fi

echo -e "\n========================================"
echo "Teste concluído!"
echo "========================================"
