# Bank Application

**Live demo:** <https://ataturhan21.github.io/Bank-Application/> (a recorded run of the server)

[![Java tests](https://github.com/ataturhan21/Bank-Application/actions/workflows/java-tests.yml/badge.svg)](https://github.com/ataturhan21/Bank-Application/actions/workflows/java-tests.yml)

A Java/Spring Boot learning project with a REST banking service and a command-line client. It demonstrates account operations, persistence and service-level logging. Its code for JMS notifications and Kafka messages is [not proven yet](docs/what-is-proven.md#not-proven-yet).

See [what is proven, and what is not](docs/what-is-proven.md).

## Start with 1 command

```bash
./start.sh
```

It builds the server and starts it at `http://localhost:8080/accounts`, with a database and a message broker in memory. It needs [JDK 17](https://adoptium.net/temurin/releases/?version=17) and an internet connection for the libraries. `./start.sh --check` makes sample payments, compares the balances, and stops the server. On Windows, run it in Git Bash or WSL.

## Modules

| Module | Responsibility |
| --- | --- |
| [BankRestServer](BankRestServer/) | REST endpoints, account services, JPA persistence, and JMS integration |
| [BankRestClient](BankRestClient/) | Calls the REST service and holds the code that sends account instructions to Kafka ([not proven yet](docs/what-is-proven.md#not-proven-yet)) |
| [Server tests](BankRestServer/src/test/java/) | Unit tests for the account domain model, DTOs and controller validation |

Both modules use Spring Boot 2.6.5. The server targets Java 17; the client targets Java 11. Use JDK 17 to work with both projects.

## Services for the full setup

`./start.sh` needs none of these. The full setup, with the client and Kafka, uses:

| Service | Default endpoint | Used by |
| --- | --- | --- |
| HSQLDB server | `localhost:9003/trainingdb` | Server persistence |
| ActiveMQ broker | `localhost:61616` | Server JMS messages to `taxQueue` |
| Kafka broker | `localhost:9092` | Client messages to `accountTopic` |
| Bank REST server | `http://localhost:8080/accounts` | Client HTTP requests |

Review each module's `src/main/resources/application.properties` for your local service settings. The client REST URL is defined in [BankGateway.java](BankRestClient/src/main/java/client/BankGateway.java).

This repository contains local learning defaults. The server uses `spring.jpa.hibernate.ddl-auto=create`, which recreates its schema on startup, and exposes only the actuator `health` and `info` endpoints over HTTP (the `shutdown` endpoint stays disabled). Use an isolated development database and local services. It does not implement production banking authentication or account authorization.

## Build and test

Clone the repository, then run from its root with Maven on your PATH:

```bash
git clone https://github.com/ataturhan21/Bank-Application.git
cd Bank-Application
mvn -f BankRestServer/pom.xml test
mvn -f BankRestClient/pom.xml package
```

Each module also includes a Maven wrapper, so Maven does not need to be installed: run `./mvnw test` inside `BankRestServer` or `./mvnw package` inside `BankRestClient` (use `mvnw.cmd` on Windows).

## Run

1. Start HSQLDB, ActiveMQ, and Kafka with endpoints matching the configuration.
2. Start `bank.Application` from `BankRestServer`. With Maven:

   ```bash
   mvn -f BankRestServer/pom.xml spring-boot:run
   ```

3. Run `client.Application` from `BankRestClient` in your Java IDE, using that module's Maven classpath.

The client is written to create sample accounts, make deposits, withdrawals and transfers, send Kafka messages and print account statements; a run with all 3 servers is [not recorded yet](docs/what-is-proven.md#not-proven-yet). Run it against disposable demo data.

## REST entry points

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/accounts` | List accounts |
| GET | `/accounts/{accountNumber}` | Read an account |
| POST | `/accounts/create` | Create an account using `accountNumber` and `customerName` query parameters |
| POST | `/accounts/operation` | Run `deposit`, `depositEuros`, `withdraw`, `withdrawEuros`, or `transferFunds` |

Unknown accounts (including a missing transfer destination) return `404 Not Found`; an invalid amount, an unknown operation or a transfer without `toAccountNumber` returns `400 Bad Request`. For operation parameters, see [AccountController.java](BankRestServer/src/main/java/bank/controller/AccountController.java). `./start.sh --check` calls the create and operation paths; the client with Kafka has no recorded run.

## Copyright

© Ata Turhan. All rights reserved. This repository has no open-source license: its code may not be copied, modified or redistributed.
