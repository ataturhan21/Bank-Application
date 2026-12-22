# Bank Application: recorded run

This is the real output of 1 command, `./start.sh --check`. It builds the bank server, starts it with a database and a message broker in memory, makes sample payments, compares the balances, and stops the server.

```text
Create account 1 for Alice                                     HTTP 200
Create account 2 for Bob                                       HTTP 200
Deposit 900 in account 1                                       HTTP 200
Deposit 500 in account 2                                       HTTP 200
Withdraw 100 from account 1                                    HTTP 200
Move 200 from account 2 to account 1                           HTTP 200
Deposit a negative amount (must be refused)                    HTTP 400
Deposit in account 99, which does not exist (must be refused)  HTTP 404
Balance of account 1: 1000.0 (expected 1000.0)
Balance of account 2: 300.0 (expected 300.0)
OK: 8 requests answered and both balances are right
```

HTTP 200 means accepted, 400 means the request was wrong, and 404 means the account does not exist.

## Run it yourself

```bash
git clone https://github.com/ataturhan21/Bank-Application.git
cd Bank-Application
./start.sh
```

The server then answers at `http://localhost:8080/accounts`. It needs [JDK 17](https://adoptium.net/temurin/releases/?version=17) and an internet connection for the libraries. There is no hosted copy: this is a learning project without sign-in, so it must run on your own computer only.

[What is proven, and what is not](what-is-proven.md) · [Source code](https://github.com/ataturhan21/Bank-Application)
