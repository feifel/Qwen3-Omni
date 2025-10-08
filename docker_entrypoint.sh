#!/usr/bin/env bash
set -euo pipefail

# Force unbuffered output for Python
export PYTHONUNBUFFERED=1

# Environment knobs you can override via docker-compose:
LOAD_IN_4BIT="${LOAD_IN_4BIT:-1}"
GPU_MEM_CAP_GB="${GPU_MEM_CAP_GB:-15}"          # Good for a 16GB 4070 Ti
MODEL_PATH="${MODEL_PATH:-Qwen/Qwen3-Omni-30B-A3B-Instruct}"  # Default HF model path
HF_TOKEN="${HF_TOKEN:-}"                         # Hugging Face token for gated models

# Login to Hugging Face if token is provided
if [ -n "$HF_TOKEN" ]; then
    echo "Logging in to Hugging Face..."
    hf auth login --token "$HF_TOKEN" 2>&1
else
    echo "WARNING: No HF_TOKEN provided. If the model is gated, download will fail."
    echo "Please set HF_TOKEN in your .env file or docker-compose.yml"
fi

cd /workspace/qwen3-omni

# Check if there's a web_demo.py or similar demo script
# Adjust the script name based on what's in the repo
if [ -f "web_demo.py" ]; then
    DEMO_SCRIPT="web_demo.py"
elif [ -f "demo.py" ]; then
    DEMO_SCRIPT="demo.py"
elif [ -f "app.py" ]; then
    DEMO_SCRIPT="app.py"
else
    echo "No demo script found. Listing directory contents:"
    ls -la
    echo "Please update docker_entrypoint.sh with the correct demo script name."
    exit 1
fi

# Build the command with correct arguments for web_demo.py
# Based on the error, web_demo.py accepts:
# -c CHECKPOINT_PATH, --generate-audio, --flash-attn2, --use-transformers, 
# --share, --inbrowser, --server-port, --server-name
CMD_ARGS=""

# Use --use-transformers flag to avoid vllm dependency
CMD_ARGS="$CMD_ARGS --use-transformers"

# Add checkpoint path using the correct argument
CMD_ARGS="$CMD_ARGS -c $MODEL_PATH"

echo "=========================================="
echo "Starting Qwen3-Omni Web Demo"
echo "Model: $MODEL_PATH"
echo "Loading in 4-bit: $LOAD_IN_4BIT"
echo "GPU Memory Cap: ${GPU_MEM_CAP_GB}GB"
echo "=========================================="
echo ""
echo "Downloading/Loading model... This may take a while on first run."
echo "Progress will be shown below:"
echo ""

# Run the demo with correct arguments and unbuffered output
python -u $DEMO_SCRIPT \
    $CMD_ARGS \
    --server-name 0.0.0.0 \
    --server-port 7860
