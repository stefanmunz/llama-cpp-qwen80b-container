FROM rocm/dev-ubuntu-22.04:6.2

# Install dependencies
RUN apt-get update && apt-get install -y \
    git \
    cmake \
    build-essential \
    python3 \
    python3-pip \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Install huggingface-cli
RUN pip3 install --no-cache-dir huggingface-hub

# Clone and build llama.cpp with hipBLAS support
WORKDIR /opt
RUN git clone https://github.com/ggerganov/llama.cpp.git
WORKDIR /opt/llama.cpp
RUN cmake -B build -DGGML_HIPBLAS=ON -DCMAKE_BUILD_TYPE=Release && \
    cmake --build build --config Release -j$(nproc)

# Create directories for models and scripts
RUN mkdir -p /models /scripts

# Copy startup script
COPY start-server.sh /scripts/
RUN chmod +x /scripts/start-server.sh

# Set working directory
WORKDIR /opt/llama.cpp

# Expose llama-server port
EXPOSE 8080

# Default command
CMD ["/scripts/start-server.sh"]