# Dockerfile
FROM nvidia/cuda:12.4.0-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive

# 1. System + Python deps (rarely change)
RUN apt-get update && apt-get install -y \
    git curl ca-certificates python3 python3-pip python3-venv ffmpeg \
    build-essential libgl1-mesa-glx libglib2.0-0 \
 && rm -rf /var/lib/apt/lists/*

RUN update-alternatives --install /usr/bin/python python /usr/bin/python3 1

ENV HUGGINGFACE_HUB_CACHE=/opt/hf-cache \
    HF_HOME=/opt/hf-cache \
    PYTORCH_CUDA_ALLOC_CONF=max_split_size_mb:128 \
    PYTHONPATH=/workspace/qwen3-omni:$PYTHONPATH \
    PYTHONUNBUFFERED=1



RUN mkdir -p /workspace /opt/hf-cache
WORKDIR /workspace

# 2. Install PyTorch + heavy deps (cached unless requirements change!)
RUN pip3 install --upgrade pip setuptools wheel
RUN pip3 install --index-url https://download.pytorch.org/whl/cu124 \
    torch torchvision torchaudio --extra-index-url https://pypi.org/simple

# Install huggingface-hub first (required version for transformers from source)
RUN pip3 install huggingface-hub==1.0.0.rc2

# Install transformers from GitHub source (required for Qwen3-Omni)
RUN pip3 install git+https://github.com/huggingface/transformers


RUN pip3 install \
    accelerate \
    bitsandbytes \
    safetensors \
    sentencepiece \
    gradio==5.44.1 \
    gradio_client==1.12.1 \
    fastapi \
    uvicorn \
    librosa \
    soundfile==0.13.1 \
    numpy \
    pillow \
    qwen-omni-utils


# 3. Clone & install Qwen3-Omni (this changes more often, so lower in file)
# If you just update your repo code, only these lines rebuild
RUN git clone https://github.com/QwenLM/Qwen3-Omni.git /workspace/qwen3-omni
WORKDIR /workspace/qwen3-omni
RUN if [ -f requirements.txt ]; then pip3 install -r requirements.txt; fi

# Reinstall the correct huggingface-hub version to fix dependency conflicts
# This ensures transformers 4.57.0.dev0 has the correct huggingface-hub version
RUN pip3 install --force-reinstall --no-deps huggingface-hub==1.0.0.rc2


# 4. Copy entrypoint (fast rebuild layer)
COPY docker_entrypoint.sh /usr/local/bin/docker_entrypoint.sh
RUN chmod +x /usr/local/bin/docker_entrypoint.sh



EXPOSE 7860
CMD ["/usr/local/bin/docker_entrypoint.sh"]
