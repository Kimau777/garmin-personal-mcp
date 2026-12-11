FROM python:3.12-slim

LABEL io.modelcontextprotocol.server.name="io.github.Mason-Levyy/garmin-personal-mcp"

COPY --from=ghcr.io/astral-sh/uv:0.13.1 /uv /usr/local/bin/uv
COPY --from=caddy:2-alpine /usr/bin/caddy /usr/bin/caddy

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

WORKDIR /app
COPY pyproject.toml README.md LICENSE ./
COPY src/ ./src/

RUN uv pip install --system --no-cache . \
    && useradd --uid 1000 --create-home --home-dir /home/garmin --shell /usr/sbin/nologin garmin \
    && install -d -o garmin -g garmin /home/garmin/.config/garmin /home/garmin/Downloads/garmin

COPY Caddyfile /etc/caddy/Caddyfile
COPY start.sh /app/start.sh

RUN chmod +x /app/start.sh

ENV HOME=/home/garmin \
    GARMIN_MCP_DOWNLOAD_DIR=/home/garmin/Downloads/garmin \
    TZ=America/Guatemala \
    PORT=8080

USER garmin

EXPOSE 8080

ENTRYPOINT ["/bin/sh", "/app/start.sh"]
