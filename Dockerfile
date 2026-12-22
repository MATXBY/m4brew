FROM alpine:3.25
ENV PYTHONDONTWRITEBYTECODE=1
LABEL app.name="m4brew" \
      app.description="Audiobook source manager and M4B converter"
RUN apk add --no-cache \
      python3 py3-pip curl bash su-exec shadow ffmpeg \
      php83 php83-curl php83-dom php83-mbstring php83-openssl php83-phar \
      php83-simplexml php83-tokenizer php83-xml php83-xmlwriter php83-zip \
    && ln -sf /usr/bin/php83 /usr/local/bin/php
ARG M4B_TOOL_VERSION=0.5.2
ARG TONE_VERSION=0.2.5
RUN set -e; gh=https://github.com/sandreas; mkdir /tmp/t; \
    curl -fsSL -o /usr/local/bin/m4b-tool $gh/m4b-tool/releases/download/v$M4B_TOOL_VERSION/m4b-tool.phar; \
    curl -fsSL -o /tmp/t/tone.tgz $gh/tone/releases/download/v$TONE_VERSION/tone-$TONE_VERSION-linux-musl-x64.tar.gz; \
    tar -xzf /tmp/t/tone.tgz -C /tmp/t; \
    find /tmp/t -type f -name tone -exec mv {} /usr/local/bin/tone \; ; \
    chmod 755 /usr/local/bin/m4b-tool /usr/local/bin/tone; rm -rf /tmp/t; \
    m4b-tool --version; tone --version
WORKDIR /app
COPY requirements.txt /app/
RUN pip3 install --no-cache-dir --break-system-packages -r requirements.txt
COPY app/ /app/
COPY scripts/ /scripts/
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /scripts/m4brew.sh /entrypoint.sh
RUN mkdir -p /config && adduser -u 1000 -D m4brew && chown -R m4brew:m4brew /app /scripts /config
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1
ENTRYPOINT ["/entrypoint.sh"]
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "1", "--threads", "4", "--timeout", "120", "web:app"]
