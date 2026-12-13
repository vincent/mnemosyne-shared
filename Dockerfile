# syntax=docker/dockerfile:1
FROM python:3.12-slim

ARG MNEMOSYNE_VERSION=4.0.0
ARG MNEMOSYNE_EXTRAS=sync
LABEL org.opencontainers.image.title="mnemosyne-shared" \
      org.opencontainers.image.description="Mnemosyne memory sync server/client"

RUN useradd --uid 10001 --create-home --shell /usr/sbin/nologin mnemo \
 && mkdir -p /data && chown mnemo:mnemo /data \
 && pip install --no-cache-dir "mnemosyne-memory[${MNEMOSYNE_EXTRAS}]==${MNEMOSYNE_VERSION}"

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

USER mnemo
ENV MNEMOSYNE_DATA_DIR=/data
VOLUME /data
EXPOSE 8765
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
