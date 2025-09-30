#!/bin/bash
# Helper script to download models using huggingface-cli inside Docker container

set -e

# Default values
MODEL_ID=""
INCLUDE_PATTERN="*.gguf"
LOCAL_DIR="/models"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --model)
      MODEL_ID="$2"
      shift 2
      ;;
    --pattern)
      INCLUDE_PATTERN="$2"
      shift 2
      ;;
    --help)
      echo "Usage: ./download-model.sh --model MODEL_ID [--pattern PATTERN]"
      echo ""
      echo "Examples:"
      echo "  ./download-model.sh --model bartowski/Qwen3-Next-80B-A3B-GGUF --pattern 'Qwen3-Next-80B-A3B-IQ2_M-*.gguf'"
      echo "  ./download-model.sh --model TheBloke/Llama-2-7B-GGUF"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      echo "Use --help for usage information"
      exit 1
      ;;
  esac
done

# Check if model ID is provided
if [ -z "$MODEL_ID" ]; then
  echo "Error: --model parameter is required"
  echo "Use --help for usage information"
  exit 1
fi

echo "Downloading model: $MODEL_ID"
echo "Pattern: $INCLUDE_PATTERN"
echo "Destination: ./models/"
echo ""

# Run huggingface-cli download inside the container
docker-compose exec llama-server huggingface-cli download \
  "$MODEL_ID" \
  --include "$INCLUDE_PATTERN" \
  --local-dir "$LOCAL_DIR" \
  --resume-download

echo ""
echo "✓ Download complete!"
echo "Files saved to: ./models/"