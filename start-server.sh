#!/bin/bash
# Startup script for llama-server with configurable parameters

set -e

# Default values from environment or fallback
MODEL_PATH="${MODEL_PATH:-/models/model.gguf}"
GPU_LAYERS="${GPU_LAYERS:-99}"
CONTEXT_SIZE="${CONTEXT_SIZE:-4096}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8080}"
THREADS="${THREADS:-8}"

# Check if model exists
if [ ! -f "$MODEL_PATH" ]; then
    echo "⚠️  Model not found at: $MODEL_PATH"
    echo ""
    echo "Please download a model first using:"
    echo "  ./download-model.sh --model MODEL_ID --pattern 'PATTERN'"
    echo ""
    echo "Or download manually and place GGUF files in ./models/"
    echo ""
    echo "Container will keep running. Download the model and restart the server."
    echo "To restart: docker-compose restart llama-server"

    # Keep container alive
    tail -f /dev/null
    exit 0
fi

echo "=========================================="
echo "Starting llama-server with:"
echo "  Model: $MODEL_PATH"
echo "  GPU Layers: $GPU_LAYERS"
echo "  Context Size: $CONTEXT_SIZE"
echo "  Host: $HOST"
echo "  Port: $PORT"
echo "  Threads: $THREADS"
echo "=========================================="
echo ""

# Start llama-server
cd /opt/llama.cpp
./build/bin/llama-server \
    --model "$MODEL_PATH" \
    --host "$HOST" \
    --port "$PORT" \
    --n-gpu-layers "$GPU_LAYERS" \
    --ctx-size "$CONTEXT_SIZE" \
    --threads "$THREADS" \
    --parallel 4 \
    --metrics