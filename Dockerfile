# Notebook lab image for the 8-week LLM engineering programme.
# Build and run with docker compose (see README.md in this folder).

FROM ollama/ollama:latest AS ollama-cli

FROM python:3.12-slim

# CPU build of PyTorch by default (small image, works on any laptop).
# For an NVIDIA GPU host, build with:
#   docker compose build --build-arg TORCH_INDEX=https://download.pytorch.org/whl/cu128
ARG TORCH_INDEX=https://download.pytorch.org/whl/cpu

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    DEBIAN_FRONTEND=noninteractive

# System tools:
#   build-essential, clang, rustc, cargo - Week 4 (compiling generated C++ / Rust)
#   ffmpeg                               - Week 2 (audio)
#   git, curl                            - general
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential clang rustc cargo \
        ffmpeg git curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Ollama command-line client, so `!ollama pull <model>` works inside notebooks.
# It talks to the ollama service started by docker compose.
COPY --from=ollama-cli /usr/bin/ollama /usr/local/bin/ollama

WORKDIR /opt/lab
COPY requirements.txt constraints.txt ./
# 1) PyTorch from the chosen index, at the version pinned in constraints.txt
RUN pip install --index-url ${TORCH_INDEX} "$(grep '^torch==' constraints.txt)"
# 2) Everything else, held to the tested versions
RUN pip install -c constraints.txt -r requirements.txt

# The course folder is mounted here by docker compose.
WORKDIR /workspace

EXPOSE 8888 7860-7869

CMD ["sh", "-c", "exec jupyter lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root --ServerApp.root_dir=/workspace --IdentityProvider.token=\"${JUPYTER_TOKEN}\""]
