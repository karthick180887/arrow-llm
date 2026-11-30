# Docker notebook lab

Run every notebook in this programme (Weeks 1 to 8) inside Docker. Nothing is
installed on your machine except Docker Desktop.

What you get:

| Service  | What it is                                              | Where                   |
|----------|---------------------------------------------------------|-------------------------|
| `lab`    | JupyterLab, Python 3.12, all packages for Weeks 1-8     | http://localhost:8888   |
| `ollama` | Local model server for the open-source model exercises  | `localhost:11434` (inside the lab) |

Gradio apps launched from a notebook open on http://localhost:7860 (up to 7869).

## Files in this folder

| File                 | Purpose                                                    |
|----------------------|------------------------------------------------------------|
| `Dockerfile`         | Builds the lab image                                       |
| `docker-compose.yml` | Starts the lab and the Ollama server together              |
| `requirements.txt`   | Python packages, grouped by week                           |
| `constraints.txt`    | Exact tested versions (from the project's `uv.lock`)       |
| `.env.example`       | Template for your API keys                                 |
| `8-WEEK-PLAN.md`     | Week-by-week plan: topics, notebooks, keys, where to run   |

## One-time setup

1. Install and start **Docker Desktop**. Give it at least 8 GB of memory
   (Settings > Resources) and keep about 15 GB of disk free.
2. Create your keys file. From the course root folder (the one that contains
   `week1`, `week2`, ...), in PowerShell:

   ```powershell
   Copy-Item docker-lab\.env.example .env
   notepad .env
   ```

   Paste your `OPENAI_API_KEY` and save. The other keys can wait until the
   week that needs them (see `8-WEEK-PLAN.md`).
3. Build the image (about 10-20 minutes the first time):

   ```powershell
   cd docker-lab
   docker compose build
   ```

## Every day

```powershell
cd docker-lab
docker compose up -d        # start
docker compose down         # stop (your work and downloaded models are kept)
```

Open http://localhost:8888 and enter the token `llm-lab`.

The whole course folder appears in JupyterLab, so open `week1/day1.ipynb` and
go. Notebooks are saved straight back to this folder on your machine. When a
notebook asks you to choose a kernel, pick **Python 3 (ipykernel)**.

To use your own token, start with:

```powershell
$env:JUPYTER_TOKEN = "my-secret"; docker compose up -d
```

## Local models (Ollama)

Cells such as `!ollama pull llama3.2` work as written inside the notebooks.
You can also pull from PowerShell:

```powershell
docker compose exec ollama ollama pull llama3.2
docker compose exec ollama ollama list
```

Models run on CPU in this setup, so prefer small models (`llama3.2`,
`deepseek-r1:1.5b`). Large ones such as `gpt-oss:20b` need about 16 GB of
memory and will be slow.

## Useful commands

```powershell
docker compose logs -f lab                 # see Jupyter output
docker compose exec lab bash               # a terminal inside the lab
docker compose exec lab pip install <pkg>  # try an extra package (lost on rebuild)
docker compose build --no-cache            # rebuild from scratch
docker compose down -v                     # stop and delete downloaded models
```

To add a package permanently, add it to `requirements.txt` and run
`docker compose build` again.

After editing `.env`, run `docker compose up -d` again so the lab picks up the
new keys, then restart the notebook kernel.

## Differences from a local install

- **`uv run ...` cells**: the lab already has every package, so drop the
  `uv run` prefix. For example `!uv run modal deploy -m pricer_service`
  becomes `!modal deploy -m pricer_service`.
- **Browser pop-ups**: `inbrowser=True` in Gradio cannot open a tab from inside
  Docker. Open http://localhost:7860 yourself.
- **Modal sign-in** (Week 8): `modal setup` needs a browser. Instead create a
  token at modal.com (Settings > API Tokens) and put `MODAL_TOKEN_ID` and
  `MODAL_TOKEN_SECRET` in `.env`.
- **GPU work** (Weeks 3 and 7): these notebooks run on Google Colab, not in
  this container. See `8-WEEK-PLAN.md`.

## NVIDIA GPU (optional)

On a machine with an NVIDIA card and the NVIDIA Container Toolkit, build with
the GPU version of PyTorch:

```powershell
docker compose build --build-arg TORCH_INDEX=https://download.pytorch.org/whl/cu128
```

and add this under both services in `docker-compose.yml`:

```yaml
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
```

## Troubleshooting

| Problem                                   | Fix                                                                 |
|-------------------------------------------|---------------------------------------------------------------------|
| `cannot connect to the docker API`        | Docker Desktop is not running. Start it and wait for "Engine running". |
| `port is already allocated`               | Something else uses 8888 or 7860. Stop it, or change the left-hand port in `docker-compose.yml`. |
| Notebook says the API key is not set      | Check `.env` is in the course root (not in `docker-lab`), then `docker compose up -d` and restart the kernel. |
| Kernel dies while loading a model         | Raise Docker Desktop's memory limit, or use a smaller model.        |
| Gradio page will not load                 | Use http://localhost:7860, not the `0.0.0.0` address printed in the notebook. |
