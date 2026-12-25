# The Wali API (FastAPI). Build from the repository root.
FROM python:3.11-slim

RUN pip install --no-cache-dir uv==0.11.32

WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never \
    PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1

# Dependencies first, so a code change does not install them again.
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --frozen --no-dev --no-install-project

COPY src ./src
COPY scripts ./scripts
COPY data/seed ./data/seed
RUN uv sync --frozen --no-dev --no-editable

# State lives in /state, apart from the seed data in the image.
RUN useradd --create-home --uid 10001 wali && mkdir /state && chown wali:wali /state
USER wali
VOLUME /state

# The server has no login, so by default it listens on loopback only. compose.yaml opens it to the
# web container and to nothing else.
CMD ["python", "-m", "wali.interfaces.web", "--host", "127.0.0.1", "--port", "8000"]
