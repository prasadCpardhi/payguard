# PayGuard

A production-grade wallet and payments platform: Spring Boot microservices, Kafka, SQL Server,
Valkey (Redis), Keycloak (backend only), Nginx and Docker.

> Status: **Phase 0, Foundations.** See the project blueprint for the full plan.

## Prerequisites

| Tool | Version |
| --- | --- |
| JDK | 21 (Temurin recommended) |
| Maven | 3.9+ |
| Docker Desktop | Recent, with Compose v2 |
| IntelliJ IDEA | Any recent version |
| Postman | Desktop app (Newman for CI: `npm i -g newman`) |

Apple Silicon Macs: SQL Server runs under emulation. Enable "Use Rosetta for x86/amd64 emulation" in Docker Desktop.

## Run it locally

```bash
cp .env.example .env              # then edit every password in .env
docker compose -f docker-compose.yml -f docker-compose.local.yml up -d
docker compose ps                 # all services healthy; sqlserver-init "exited (0)"
mvn verify                        # builds everything and runs unit tests
```

Then run any service from IntelliJ (each reads `../.env` automatically), for example
`WalletServiceApplication`, and open `http://localhost:8083/actuator/health`.

| Component | Local URL |
| --- | --- |
| Nginx (edge) | http://localhost/nginx-health |
| gateway | http://localhost:8080 |
| auth / account / wallet / payment / fraud / notification | http://localhost:8081 ... 8086 |
| bank-simulator | http://localhost:8090 |
| Kafka UI | http://localhost:8089 |
| Keycloak (temporary, until Phase 3) | http://localhost:8180 |

## Tests

- **Unit tests:** `mvn verify` (JaCoCo report in each module's `target/site/jacoco`).
- **Postman:** import `postman/payguard.postman_collection.json` and `postman/payguard-local.postman_environment.json`.
- **Newman:** `newman run postman/payguard.postman_collection.json -e postman/payguard-local.postman_environment.json`

## Conventions

- Branches: `feature/<phase>-<short-name>`, for example `feature/p0-common-lib`.
- Commits: [Conventional Commits](https://www.conventionalcommits.org) (`feat:`, `fix:`, `test:`, `docs:`, `chore:`).
- Every PR: green CI, unit tests, Postman requests for new endpoints.
- Schema changes: a new Flyway file `V<n>__description.sql`. Never edit a merged migration.
- Errors: throw `ApiException(status, "STABLE_ERROR_CODE", message)`; the global handler does the rest.
- Decisions: one ADR in `docs/adr` per important choice.

## Repository layout

```
common-lib/          shared error model, correlation ID (later: security, crypto, outbox, idempotency)
gateway/             Spring Cloud Gateway (reactive)
auth-service/        login, MFA, step-up tokens (Phase 3)
account-service/     profiles, linked bank accounts (Phase 2)
wallet-service/      ledger, P2P transfers (Phase 4)
payment-service/     payouts, saga, outbox (Phase 5)
fraud-service/       risk rules (Phase 6)
notification-service/ Kafka consumer, notifications (Phase 5)
bank-simulator/      fake bank with failure modes (Phase 5)
infra/               nginx, sqlserver init, keycloak realm
docker/              shared Dockerfile
postman/             collection + environment
docs/adr/            architecture decision records
```
