# Example App

Repository for the EDDIE Example App.

## Run against a local EDDIE instance

The local setup expects the EDDIE Compose project from `eddie/env` to be running. Start EDDIE with its `auth` profile so that Kafka, EMQX, and Keycloak are available:

```shell
cd ../eddie/env
docker compose --profile auth up -d
```

Before starting this application:

1. In the `docker` directory, copy `.env.eddie-local.example` to `.env.eddie-local`.
2. Copy `REGION_CONNECTOR_AIIDA_MQTT_PASSWORD` from `eddie/env/.env` to `MQTT_PASSWORD` in `docker/.env.eddie-local`. The setup uses EDDIE's bootstrap `eddie` MQTT user.

Fresh EDDIE Keycloak installations import the public example-app-client automatically.

Then choose whether the example-app backend should be built from this checkout or pulled from GHCR.

Build from the local Dockerfile:

```shell
cd docker
docker compose -f compose.local.yml --profile build up -d --build
```

Run a published image:

```shell
cd docker
docker compose -f compose.local.yml --profile published up -d
```

Set `BACKEND_IMAGE` in `docker/.env.eddie-local` to select a tag other than `latest`.

The local overlay joins the backend to EDDIE's external `eddie-test_default` network. Inside Docker it uses:

- Kafka at `kafka:9092` with `PLAINTEXT` and JSON messages.
- MQTT at `eddie-emqx:1883`.
- Keycloak JWKs at `keycloak:8080`; browser redirects still use `http://localhost:8888`.
- The example application's own database at `example-app-db`, avoiding the `db` name collision with EDDIE.

The endpoints are EDDIE on port `8080`, the example app on port `8082`, Keycloak on port `8888`, and the example database on port `5434`.

The network name and host ports can be changed in [docker/.env.eddie-local](./docker/.env.eddie-local).

## Optional: Run with local AIIDA

When running AIIDA locally as well, configure `eddie/aiida/docker/.env` with:

```dotenv
KEYCLOAK_EXTERNAL_HOST=http://localhost:8889
AIIDA_HANDSHAKE_LOCALHOST_REPLACEMENT=eddie
```

The AIIDA service must join the external `eddie-test_default` network. This lets AIIDA resolve `eddie` for the HTTP handshake and `eddie-emqx` for the MQTT URI returned by EDDIE. AIIDA Keycloak uses port `8889`, while EDDIE Keycloak uses `8888`; `docker compose --profile auth` in `eddie/env` starts only EDDIE's Keycloak.

Recommended startup order:

```shell
cd eddie\env
docker compose --profile auth up -d

cd ..\aiida\docker
docker compose up -d

cd ..\..\..\example-app\docker
docker compose -f compose.local.yml --profile build up -d --build
```

### Version compatibility

Local EDDIE and AIIDA must use compatible versions, preferably from the same repository checkout. Incompatible versions may expect different MQTT handshake fields causing permission acceptance issues.

## Run against a remote EDDIE deployment

Remote Kafka TLS/SASL settings are isolated in the Spring `remote` profile and the remote Compose overlay. Create a private environment file first:

```shell
cd docker
cp .env.remote.example .env.remote
```

Fill in the deployment endpoints, credentials, data-need IDs, and truststore path.

### Configure MQTT

The example app currently uses EDDIE's existing `eddie` MQTT bootstrap superuser, which can subscribe to the real-time-data topic `aiida/v1/+/data/outbound/+`. No additional MQTT database user or ACL is required.

`MQTT_USERNAME` defaults to `eddie`. Set `MQTT_PASSWORD` in `docker/.env.remote` to the remote EDDIE deployment's `REGION_CONNECTOR_AIIDA_MQTT_PASSWORD`, and set `MQTT_SERVER_URI` to its externally reachable MQTT endpoint. This gives the example app unrestricted MQTT access; use a dedicated restricted account instead before exposing these credentials more broadly.

Then run either image variant, for example:

```shell
docker compose -f compose.remote.yml --profile published up -d
```

## Run the backend directly

The default Spring configuration targets local host ports: Kafka at `localhost:9094`, MQTT at `localhost:1883`, EDDIE at `localhost:8080`, and Keycloak at `localhost:8888`.

For Vite development, copy [ui/.env.example](./ui/.env.example) to `ui/.env`. For the packaged application, browser-facing values are injected by Spring and Thymeleaf at runtime; the Docker image does not rely on Vite values baked into the frontend bundle.
