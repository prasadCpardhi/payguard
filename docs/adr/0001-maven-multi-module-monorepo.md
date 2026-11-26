# ADR-0001: Maven multi-module monorepo

- Status: Accepted
- Date: 2026-11-26

## Context
PayGuard has seven services, a gateway, a bank simulator and shared code. One developer builds it,
and an interviewer should be able to clone and run it with one command.

## Decision
One Git repository with a Maven parent POM. Shared code lives in `common-lib`.
Each service is its own module, its own Docker image and its own database.

## Alternatives considered
- One repo per service: realistic for big teams, but slow for one developer and hard to demo.
- Gradle: fine, but Maven is what the team (and most Java interviews) know best.

## Consequences
- One `mvn verify` builds and tests everything; CI stays simple.
- Services must not share database tables, only `common-lib` code and Kafka events.
- `common-lib` must stay small; business logic never goes there.
