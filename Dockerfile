# Railway deployment for the Caesar web server (FastAPI + Next.js).
# Reuses web_server/launch.sh so behaviour matches the upstream launcher.
FROM python:3.12-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
      curl ca-certificates git build-essential lsof graphviz xz-utils gnupg \
    && curl -fsSL https://deb.nodesource.com/setup_24.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir uv

WORKDIR /app
COPY . .
WORKDIR /app/web_server

# Prewarm so restarts are fast: venv + Python deps, then UI deps + production build.
RUN python -m venv api/.venv \
    && uv pip install --python api/.venv/bin/python --quiet -e "api[dev]" \
    && uv pip install --python api/.venv/bin/python --quiet -r ../requirements.txt
RUN cd ui && npm ci --no-audit --no-fund --silent \
    && API_INTERNAL_URL=http://127.0.0.1:8090 npm run build

ENV API_PORT=8090
COPY docker-start.sh /usr/local/bin/docker-start.sh
RUN chmod +x /usr/local/bin/docker-start.sh
CMD ["/usr/local/bin/docker-start.sh"]
