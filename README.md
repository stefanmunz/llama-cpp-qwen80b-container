# llama.cpp + ROCm + HuggingFace CLI Docker Setup

Run large language models (like Qwen3-Next-80B-A3B) with sharded GGUFs on AMD GPUs using llama.cpp in Docker.

## Prerequisites

- **AMD GPU** with ROCm support (RX 6000/7000 series or newer)
- **ROCm drivers** installed on host (6.0+)
- **Docker** and **docker-compose**
- Sufficient disk space for models (80B model ≈ 40-80GB depending on quantization)

## Quick Start

### 1. Build the Docker Image

```bash
docker-compose build
```

This creates a container with:
- ROCm 6.2
- llama.cpp compiled with hipBLAS
- huggingface-cli for model downloads

### 2. Start the Container

```bash
docker-compose up -d
```

The container starts and waits for you to download a model.

### 3. Download a Model

**For Qwen3-Next-80B-A3B (IQ2_M quantization):**

```bash
./download-model.sh --model bartowski/Qwen3-Next-80B-A3B-GGUF --pattern 'Qwen3-Next-80B-A3B-IQ2_M-*.gguf'
```

**For other models:**

```bash
./download-model.sh --model TheBloke/Llama-2-7B-GGUF --pattern '*Q4_K_M.gguf'
```

Models download to `./models/` directory.

### 4. Configure Model Path

Edit `docker-compose.yml` and update:

```yaml
environment:
  - MODEL_PATH=/models/YOUR_MODEL_FILE.gguf
```

For sharded models, point to the **first shard**:
```yaml
  - MODEL_PATH=/models/Qwen3-Next-80B-A3B-IQ2_M-00001-of-00008.gguf
```

llama.cpp automatically detects and loads remaining shards.

### 5. Restart the Server

```bash
docker-compose restart llama-server
```

Watch logs to confirm model loading:

```bash
docker-compose logs -f llama-server
```

## Making Your First Inference Request

Once the server is running (you'll see "HTTP server listening" in logs):

### Simple Chat Completion

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "user", "content": "What is the capital of France?"}
    ],
    "temperature": 0.7,
    "max_tokens": 100
  }'
```

### Streaming Response

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "user", "content": "Write a haiku about programming"}
    ],
    "stream": true
  }'
```

### Text Completion (Non-Chat)

```bash
curl http://localhost:8080/completion \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Once upon a time",
    "n_predict": 50
  }'
```

## Advanced Configuration

### GPU Settings

Edit `docker-compose.yml`:

```yaml
environment:
  # For RX 6000 series
  - HSA_OVERRIDE_GFX_VERSION=10.3.0

  # For RX 7000 series
  - HSA_OVERRIDE_GFX_VERSION=11.0.0

  # Use specific GPUs (single GPU = 0, dual = 0,1)
  - ROCR_VISIBLE_DEVICES=0,1

  # Adjust layers offloaded to GPU
  - GPU_LAYERS=99  # 99 = all layers

  # Context window size
  - CONTEXT_SIZE=8192  # Increase for longer conversations
```

### Finding HuggingFace Models

1. Browse https://huggingface.co/models
2. Filter by "GGUF" format
3. Popular sources: `bartowski`, `TheBloke`, `mradermacher`
4. Use model ID with `--model` and file pattern with `--pattern`

### Manual Model Download

Alternatively, download directly on host:

```bash
pip install huggingface-hub
huggingface-cli download bartowski/Qwen3-Next-80B-A3B-GGUF \
  --include "Qwen3-Next-80B-A3B-IQ2_M-*.gguf" \
  --local-dir ./models
```

## Troubleshooting

### Container starts but server doesn't run
- Check logs: `docker-compose logs llama-server`
- Verify model path in `docker-compose.yml` matches downloaded file
- Ensure first shard exists if using sharded model

### GPU not detected
- Verify ROCm installation: `rocm-smi`
- Check `HSA_OVERRIDE_GFX_VERSION` matches your GPU
- Ensure Docker has GPU access: `docker run --rm --device=/dev/kfd --device=/dev/dri rocm/pytorch:latest rocm-smi`

### Out of memory errors
- Reduce `GPU_LAYERS` (try 50, 30, 20)
- Use smaller quantization (e.g., IQ2_XXS instead of IQ2_M)
- Reduce `CONTEXT_SIZE`

### Download fails
- Check HuggingFace model ID is correct
- For gated models: `docker-compose exec llama-server huggingface-cli login`
- Resume interrupted download: `./download-model.sh` (automatically resumes)

## API Documentation

llama-server provides OpenAI-compatible API:

- **Chat Completions:** `POST /v1/chat/completions`
- **Text Completions:** `POST /completion`
- **Embeddings:** `POST /embedding`
- **Model Info:** `GET /v1/models`
- **Health Check:** `GET /health`

Full API docs: http://localhost:8080/docs (when server is running)

## Useful Commands

```bash
# View logs
docker-compose logs -f llama-server

# Restart server (after config changes)
docker-compose restart llama-server

# Stop server
docker-compose down

# Enter container shell
docker-compose exec llama-server bash

# Check GPU status inside container
docker-compose exec llama-server rocm-smi

# List downloaded models
ls -lh ./models/
```

## Performance Tips

1. **Use appropriate quantization:**
   - IQ2_XXS: Smallest, fastest, lower quality
   - IQ2_M: Balanced (recommended for 80B models)
   - Q4_K_M: Higher quality, needs more VRAM

2. **Optimize GPU layers:**
   - Start with `GPU_LAYERS=99`
   - If OOM, reduce by 10-20 at a time

3. **Batch requests:**
   - llama-server supports parallel requests
   - Adjust `--parallel` in `start-server.sh`

4. **Monitor GPU:**
   ```bash
   watch -n 1 rocm-smi
   ```

## License

This setup uses:
- llama.cpp (MIT License)
- ROCm (Multiple licenses)
- HuggingFace Hub (Apache 2.0)

Models have their own licenses - check HuggingFace model page before use.