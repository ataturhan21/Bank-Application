#!/usr/bin/env bash
# 1-command start: builds the bank server and runs it with a database and a message broker in memory.
#   ./start.sh           start the server at http://localhost:8080/accounts (Ctrl+C stops it)
#   ./start.sh --check   start the server, make sample payments, compare the balances, then stop it
# Needs JDK 17. The Maven wrapper fetches Maven and the libraries itself.
set -euo pipefail
cd "$(dirname "$0")/BankRestServer"
java="${JAVA_HOME:+$JAVA_HOME/bin/}java"
"$java" -version 2>&1 | grep -q 'version "17' || { echo "Install JDK 17 first: https://adoptium.net/temurin/releases/?version=17" >&2; exit 1; }

log="$PWD/target/server.log"
sh ./mvnw --batch-mode --quiet -DskipTests package
port="${PORT:-8080}"
export SPRING_DATASOURCE_URL="jdbc:hsqldb:mem:trainingdb"
export SPRING_ACTIVEMQ_BROKER_URL="vm://localhost?broker.persistent=false"
server=("$java" -jar target/Lab11PartB-Sender-0.0.1-SNAPSHOT.jar --server.address=localhost --server.port="$port")
[ "${1:-}" = --check ] || exec "${server[@]}"

"${server[@]}" > "$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
url="http://localhost:$port/accounts"
for _ in $(seq 1 90); do
  curl -sf -o /dev/null "$url" && break
  kill -0 "$pid" 2>/dev/null || { tail -20 "$log"; echo "FAILED: the server stopped" >&2; exit 1; }
  sleep 1
done

post() { printf '%-62s HTTP %s\n' "$1" "$(curl -s -o /dev/null -w '%{http_code}' -X POST "$url/$2")"; }
balance() { curl -sf "$url/$1" | sed -E 's/.*"balance":(-?[0-9.]+).*/\1/'; }

post "Create account 1 for Alice" "create?accountNumber=1&customerName=Alice"
post "Create account 2 for Bob" "create?accountNumber=2&customerName=Bob"
post "Deposit 900 in account 1" "operation?accountNumber=1&amount=900&operation=deposit"
post "Deposit 500 in account 2" "operation?accountNumber=2&amount=500&operation=deposit"
post "Withdraw 100 from account 1" "operation?accountNumber=1&amount=100&operation=withdraw"
post "Move 200 from account 2 to account 1" "operation?accountNumber=2&amount=200&operation=transferFunds&toAccountNumber=1&description=Rent"
post "Deposit a negative amount (must be refused)" "operation?accountNumber=1&amount=-5&operation=deposit"
post "Deposit in account 99, which does not exist (must be refused)" "operation?accountNumber=99&amount=5&operation=deposit"

alice="$(balance 1)"; bob="$(balance 2)"
echo "Balance of account 1: $alice (expected 1000.0)"
echo "Balance of account 2: $bob (expected 300.0)"
[ "$alice" = 1000.0 ] && [ "$bob" = 300.0 ] || { echo "FAILED: a balance is wrong" >&2; exit 1; }
echo "OK: 8 requests answered and both balances are right"
