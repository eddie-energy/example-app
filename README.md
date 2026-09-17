# Example App

Repository for the EDDIE Example App.

## Docker profiles

Run Compose commands from this repository's `docker` directory. Choose one environment:

| Command | EDDIE connection | Backend image |
|---|---|---|
| `docker compose --profile local up -d` | Already-running local EDDIE | Published image |
| `docker compose --profile local up -d --build` | Already-running local EDDIE | Built from this checkout |
| `docker compose --profile remote up -d` | Remote EDDIE deployment | Published image |
| `docker compose --profile remote up -d --build` | Remote EDDIE deployment | Built from this checkout |

Each profile starts only its example-app backend and database. EDDIE is managed separately.

Before the first run, create both environment files from their templates if they do not
already exist:

```shell
cd docker
cp .env.eddie-local.example .env.eddie-local
cp .env.remote.example .env.remote
```

## Run against a local EDDIE instance

Start EDDIE separately from `eddie/env`, with its `auth` profile so Keycloak is available:

```shell
docker compose --profile auth up -d
```

Before starting the example app, in this repository's `docker` directory:

1. Copy `.env.eddie-local.example` to `.env.eddie-local` if it does not already exist.
2. Set `MQTT_PASSWORD` to EDDIE's `REGION_CONNECTOR_AIIDA_MQTT_PASSWORD` as before.

Then start the example app:

```shell
docker compose --profile local up -d
```

The `local` profile starts only the example app and its timescaleDB database, using the
fixed example-app image. Set `BACKEND_IMAGE` to use another published version. To build the backend from this checkout instead:

```shell
docker compose --profile local up -d --build
```

The entry point loads the existing `.env.eddie-local` settings for custom ports,
credentials, `BACKEND_IMAGE`, and `EDDIE_DOCKER_NETWORK`.

The backend joins EDDIE's existing external network (`eddie-test_default` by default) and uses:

- Kafka at `kafka:9092` with `PLAINTEXT` and JSON messages.
- MQTT at `eddie-emqx:1883`.
- Keycloak JWKs at `keycloak:8080`; browser redirects use `http://localhost:8888`.
- Its database at `example-app-db:5432` on the example-app network.

The browser endpoints are EDDIE on port `8080`, the example app on `8082`, and Keycloak on
`8888`. Fresh Keycloak installations import the public `example-app-client` into the separate `EXAMPLE_APP` realm automatically.
Stop the example app and its database with `docker compose --profile local down`.
EDDIE is managed separately.

## Optional: Run with local AIIDA

When running AIIDA locally as well, configure `eddie/aiida/docker/.env` with:

```dotenv
KEYCLOAK_EXTERNAL_HOST=http://localhost:8889
AIIDA_HANDSHAKE_LOCALHOST_REPLACEMENT=eddie
```

The AIIDA service must join the external `eddie-test_default` network. This lets AIIDA resolve `eddie` for the HTTP handshake and `eddie-emqx` for the MQTT URI returned by EDDIE. AIIDA Keycloak uses port `8889`, while EDDIE Keycloak uses `8888`; `docker compose --profile auth` in `eddie/env` starts EDDIE's Keycloak.

Recommended startup order:

```shell
cd eddie\env
docker compose --profile auth up -d

cd ..\aiida\docker
docker compose up -d

cd ..\..\..\example-app\docker
docker compose --profile local up -d
```

### Version compatibility

Local EDDIE and AIIDA must use compatible versions, preferably from the same repository checkout. Incompatible versions may expect different MQTT handshake fields causing permission acceptance issues.

## Run against a remote EDDIE deployment

Remote Kafka TLS/SASL settings are isolated in the Spring `remote` profile and the remote Compose configuration. Create a private environment file first:

```shell
cd docker
cp .env.remote.example .env.remote
```

Fill in the deployment endpoints, credentials, data-need IDs, and truststore path.

### Configure MQTT

The example app currently uses EDDIE's existing `eddie` MQTT bootstrap superuser, which can subscribe to the real-time-data topic `aiida/v1/+/data/outbound/+`. No additional MQTT database user or ACL is required.

`MQTT_USERNAME` defaults to `eddie`. Set `MQTT_PASSWORD` in `docker/.env.remote` to the remote EDDIE deployment's `REGION_CONNECTOR_AIIDA_MQTT_PASSWORD`, and set `MQTT_SERVER_URI` to its externally reachable MQTT endpoint. This gives the example app unrestricted MQTT access; use a dedicated restricted account instead before exposing these credentials more broadly.

Then start the remote profile:

```shell
docker compose --profile remote up -d
```

## Run the backend directly

The default Spring configuration targets local host ports: Kafka at `localhost:9094`, MQTT at `localhost:1883`, EDDIE at `localhost:8080`, and Keycloak at `localhost:8888`.

For Vite development, copy [ui/.env.example](./ui/.env.example) to `ui/.env`. For the packaged application, browser-facing values are injected by Spring and Thymeleaf at runtime; the Docker image does not rely on Vite values put into the frontend bundle.
