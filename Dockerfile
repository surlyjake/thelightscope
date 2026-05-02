FROM python:3.11-slim AS builder

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpcap-dev \
    gcc \
    python3-dev \
    pkg-config \
    cython3 \
    && rm -rf /var/lib/apt/lists/*

# Create and setup virtual environment
RUN python3 -m venv /opt/lightscope/venv
ENV PATH=/opt/lightscope/venv/bin:$PATH

# Copy python-libpcap first (for better layer caching)
COPY python-libpcap /tmp/python-libpcap
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir dpkt psutil requests cryptography packaging scapy && \
    pip install --no-cache-dir /tmp/python-libpcap && \
    rm -rf /tmp/python-libpcap


FROM python:3.11-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpcap0.8 \
    && rm -rf /var/lib/apt/lists/*

# Create lightscope directory structure
WORKDIR /opt/lightscope
RUN mkdir -p bin config logs updates

COPY --from=builder /opt/lightscope/venv /opt/lightscope/venv

# Copy application files
COPY lightscope/lightscope_core.py bin/
COPY lightscope/lightscope-runner.py bin/

# Copy public key
COPY lightscope-public.pem config/

# Copy default config (can be overridden with volume mount)
COPY config.ini config.ini

# Set permissions
RUN chmod +x bin/lightscope-runner.py

ENV PYTHONPATH=/opt/lightscope/bin
ENV PATH=/opt/lightscope/venv/bin:$PATH

# Run directly (no systemd needed in container)
ENTRYPOINT ["python3", "/opt/lightscope/bin/lightscope-runner.py"]
