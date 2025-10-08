# Qwen3-Omni Docker Setup

## Quick Start

### 1. Get Your Hugging Face Token

The Qwen3-Omni-30B-A3B-Instruct model is a **gated model** that requires authentication:

1. **Accept the model terms**: Visit https://huggingface.co/Qwen/Qwen3-Omni-30B-A3B-Instruct and click "Agree and access repository"
2. **Create a token**: Go to https://huggingface.co/settings/tokens and create a new token with "Read" permissions
3. **Save your token**: Copy the token for the next step

### 2. Configure Your Token

Create a `.env` file in this directory:

```bash
cp .env.example .env
```

Edit `.env` and add your token:

```bash
HF_TOKEN=hf_your_actual_token_here
```

### 3. Build and Run

```bash
# Build the Docker image
docker compose build

# Start the container
docker compose up -d

# Check the logs
docker logs -f qwen3-omni
```
⚠️ **NOTE: It take a while until it is fully started (~ 1 Minute)**

### 4. Access the Web Interface

Once the model is loaded (this may take several minutes on first run), open your browser to:

```
http://localhost:7860
```

## Troubleshooting

### Container keeps restarting

Check the logs:
```bash
docker logs qwen3-omni --tail 100
```

Common issues:
- **Authentication error**: Make sure you've accepted the model terms and set your HF_TOKEN correctly
- **Out of memory**: The model requires significant GPU memory. Try adjusting `GPU_MEM_CAP_GB` in docker-compose.yml
- **Model download**: First run will download the model files. Check your internet connection and disk space

### Stop the container

```bash
docker compose down
```

### Rebuild after changes

```bash
docker compose down
docker compose build
docker compose up -d
```

## Configuration

Edit `docker-compose.yml` to customize:

- `GPU_MEM_CAP_GB`: GPU memory limit (default: 15GB for RTX 4070 Ti)
- `LOAD_IN_4BIT`: Enable 4-bit quantization to reduce memory usage (default: 1, enabled)
- `MODEL_PATH`: Change the model (default: Qwen/Qwen3-Omni-30B-A3B-Instruct)
- Port mapping: Change `"7860:7860"` to use a different port

## Requirements

- Docker with GPU support (NVIDIA Container Toolkit)
- NVIDIA GPU with at least 24GB VRAM (recommended for 30B model with 4-bit quantization)
- CUDA 12.4 compatible GPU
