# Kestra + Postgres + Redpanda (Kafka) — Device Intelligence Starter

This repo gives you a working, local orchestration stack:
- **Kestra** (UI/API on http://localhost:8080)
- **Postgres** (Kestra metadata)
- **Redpanda** (Kafka API compatible, external port **19092**, Console at http://localhost:18080)
- **Ingest mock** (echo server at http://localhost:8090 for testing your HTTP calls)

## Quick start

```bash
docker compose up -d
# wait ~10-20s for Postgres and Kestra to finish booting
```

Open:
- Kestra UI: http://localhost:8080 (login: user `[email protected]`, pass `kestra`)
- Redpanda Console: http://localhost:18080

## Install the example flows

In Kestra UI → **Flows** → **Create**, paste each YAML from `kestra/flows/*.yaml` and click **Save**.

Alternatively, you can POST them via API (requires basic auth), but using the UI is simplest for first run.

## Create the Kafka topic and send a test message

```bash
# Create device.transactions (idempotent)
./scripts/create-topic.sh

# Produce a sample JSON record
./scripts/produce-sample.sh
```

You should see one execution of the `di_txn_ingest` flow. In the Task logs, you’ll notice the HTTP call hit the `ingest-mock` service — check the container logs:

```bash
docker logs -f $(docker ps -q --filter name=ingest-mock)
```

## Webhook test

After saving `webhook_ingest.yaml`, copy the Webhook URL from the flow’s **Triggers** tab or use:

```
http://localhost:8080/api/v1/main/executions/webhook/com.codingkiddo.ops/webhook_ingest/DEV_ONLY_DEMO_KEY_CHANGE_ME
```

```bash
curl -X POST -H "Content-Type: application/json" \
  -d '{"hello":"kestra"}' \
  http://localhost:8080/api/v1/main/executions/webhook/com.codingkiddo.ops/webhook_ingest/DEV_ONLY_DEMO_KEY_CHANGE_ME
```

Check the execution logs for the echoed body.

## Pointing to your Spring Boot service

Replace the `uri:` in `kestra/flows/di_txn_ingest.yaml` from `http://ingest-mock:8080/di/ingest` to your service. Examples:
- Your service on host (outside Docker): `http://host.docker.internal:8088/di/ingest`
- Another Compose service (in the same network): `http://my-spring-app:8080/di/ingest`

> Tip: We mapped Redpanda’s Kafka externally on **19092** — from your host or other apps, produce/consume at `localhost:19092`. From another container in this Compose network, use `redpanda-0:9092`.

## Troubleshooting

- **Apple M4 (SIGILL)** — add `JAVA_OPTS: "-XX:UseSVE=0"` to the `kestra` service.
- **"Postgres 16 not compatible with 17"** — keep `postgres:16` tag as provided.
- **Cannot reach host services from Kestra** — use `host.docker.internal` or add the other service to this Compose network.
- **Port collision with other local apps** — change ports in `docker-compose.yml` (`8080`, `18080`, etc.).

---

MIT, have fun orchestrating 🚀
