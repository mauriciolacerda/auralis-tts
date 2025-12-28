"""
RunPod Handler para Auralis TTS
Implementa interface compatível com RunPod Serverless
"""

import os
import base64
import tempfile
from typing import Dict, Any, Optional
import runpod

from auralis import TTS, TTSRequest, TTSOutput

# Variáveis globais para o modelo
tts_engine: Optional[TTS] = None

def initialize_model():
    """Inicializa o modelo TTS"""
    global tts_engine
    
    if tts_engine is None:
        print("Inicializando Auralis TTS...")
        
        # Obter configurações dos environment variables
        model_name = os.getenv("MODEL_NAME", "AstraMindAI/xttsv2")
        gpt_model_name = os.getenv("GPT_MODEL_NAME", "AstraMindAI/xtts2-gpt")
        max_concurrency = int(os.getenv("MAX_CONCURRENCY", "8"))
        
        # Inicializar TTS
        tts_engine = TTS(scheduler_max_concurrency=max_concurrency)
        tts_engine = tts_engine.from_pretrained(model_name, gpt_model=gpt_model_name)
        
        print(f"Modelo carregado: {model_name}")
        print(f"GPT Model: {gpt_model_name}")
        print(f"Max Concurrency: {max_concurrency}")
    
    return tts_engine


def generate_speech(job: Dict[str, Any]) -> Dict[str, Any]:
    """
    Handler principal para geração de fala
    
    Args:
        job: Dicionário contendo os parâmetros de entrada
        
    Expected input format:
    {
        "input": {
            "text": "Text to convert to speech",
            "speaker_files": ["base64_encoded_audio"],  # optional
            "language": "auto",  # optional
            "temperature": 0.75,  # optional
            "top_p": 0.85,  # optional
            "top_k": 50,  # optional
            "repetition_penalty": 5.0,  # optional
            "enhance_speech": True,  # optional
            "stream": False,  # optional
            "output_format": "wav"  # optional: wav, mp3, flac
        }
    }
    
    Returns:
        Dict contendo o áudio gerado em base64
    """
    try:
        # Obter input do job
        job_input = job.get("input", {})
        
        # Validar parâmetros obrigatórios
        text = job_input.get("text")
        if not text:
            return {"error": "Parameter 'text' is required"}
        
        # Parâmetros opcionais
        speaker_files = job_input.get("speaker_files", [])
        language = job_input.get("language", "auto")
        temperature = job_input.get("temperature", 0.75)
        top_p = job_input.get("top_p", 0.85)
        top_k = job_input.get("top_k", 50)
        repetition_penalty = job_input.get("repetition_penalty", 5.0)
        enhance_speech = job_input.get("enhance_speech", True)
        stream = job_input.get("stream", False)
        output_format = job_input.get("output_format", "wav")
        
        # Processar speaker_files se fornecidos (de base64 para arquivos temporários)
        temp_speaker_files = []
        if speaker_files:
            for idx, speaker_b64 in enumerate(speaker_files):
                # Decodificar base64
                try:
                    audio_data = base64.b64decode(speaker_b64)
                except Exception as e:
                    return {"error": f"Invalid base64 encoding in speaker_files[{idx}]: {str(e)}"}
                
                # Salvar em arquivo temporário
                with tempfile.NamedTemporaryFile(delete=False, suffix=".wav") as temp_file:
                    temp_file.write(audio_data)
                    temp_speaker_files.append(temp_file.name)
        
        # Inicializar modelo se necessário
        tts = initialize_model()
        
        # Criar request
        request = TTSRequest(
            text=text,
            speaker_files=temp_speaker_files if temp_speaker_files else None,
            language=language,
            temperature=temperature,
            top_p=top_p,
            top_k=top_k,
            repetition_penalty=repetition_penalty,
            enhance_speech=enhance_speech,
            stream=stream
        )
        
        # Gerar áudio
        print(f"Gerando áudio para texto: {text[:100]}...")
        
        if stream:
            # Para streaming, coletar todos os chunks
            output_chunks = []
            for chunk in tts.generate_speech(request):
                output_chunks.append(chunk)
            
            # Combinar chunks
            if output_chunks:
                output = TTSOutput.combine_outputs(output_chunks)
            else:
                return {"error": "No audio generated"}
        else:
            output = tts.generate_speech(request)
        
        # Limpar arquivos temporários
        for temp_file in temp_speaker_files:
            try:
                os.unlink(temp_file)
            except:
                pass
        
        # Converter para formato desejado
        audio_bytes = output.to_bytes(format=output_format)
        
        # Codificar em base64
        audio_base64 = base64.b64encode(audio_bytes).decode('utf-8')
        
        # Retornar resultado
        return {
            "audio": audio_base64,
            "sample_rate": output.sample_rate,
            "format": output_format,
            "text_length": len(text),
            "duration_seconds": len(output.array) / output.sample_rate
        }
        
    except Exception as e:
        import traceback
        error_trace = traceback.format_exc()
        print(f"Erro ao gerar áudio: {error_trace}")
        return {"error": str(e), "traceback": error_trace}


def handler(job):
    """
    Handler principal do RunPod
    """
    job_input = job.get("input", {})
    
    # Verificar tipo de operação
    operation = job_input.get("operation", "generate")
    
    if operation == "generate":
        return generate_speech(job)
    else:
        return {"error": f"Unknown operation: {operation}"}


if __name__ == "__main__":
    # Inicializar modelo na inicialização
    print("Pré-carregando modelo...")
    initialize_model()
    print("Modelo pré-carregado com sucesso!")
    
    # Iniciar handler do RunPod
    print("Iniciando RunPod handler...")
    runpod.serverless.start({"handler": handler})
