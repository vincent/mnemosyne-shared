# mnemosyne-shared

One small image for [Mnemosyne](https://github.com/mnemosyne-oss/mnemosyne) memory sync.
`MODE=server` runs the hub (`mnemosyne sync-serve`); `MODE=client` loops `mnemosyne sync`.
Pinned version via `MNEMOSYNE_VERSION` build arg. No telemetry added; only talks to `REMOTE`.

## Secrets
    mkdir -p secrets && umask 077
    openssl rand -hex 32 > secrets/api_key
    # shared client-side encryption key (same file on every client):
    docker run --rm --entrypoint mnemosyne ghcr.io/vincent/mnemosyne-shared sync-generate-key > secrets/sync_key

## Hub (NAS)
    BIND=<nas-lan-ip> docker compose -f compose.nas.yml up -d

## Client (Hermes host)
    REMOTE=http://<nas>:8765 MNEMOSYNE_DATA=/path/to/mnemosyne/data docker compose -f compose.client.yml up -d
