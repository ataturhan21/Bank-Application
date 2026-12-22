# What is proven

Each claim this project makes, with its proof. The tests are in [`BankRestServer/src/test/java`](https://github.com/ataturhan21/Bank-Application/tree/main/BankRestServer/src/test/java), and [GitHub Actions](https://github.com/ataturhan21/Bank-Application/actions/workflows/java-tests.yml) runs them. "Start check" is `./start.sh --check`, whose output is on the [demo page](index.md).

| Claim | Proof | State |
| --- | --- | --- |
| A fresh clone builds and starts the server with 1 command, without other services | Start check; the `start` job in GitHub Actions repeats it | proven |
| Accounts can be created, and money can be deposited, withdrawn and moved | Start check: 2 accounts end with 1000.0 and 300.0, as expected | proven |
| A negative amount is refused with HTTP 400 and changes nothing | Start check; `AccountControllerTest`: `invalidAmountsReturnBadRequestWithoutMutatingAccounts` | proven |
| An unknown account gives HTTP 404 and changes nothing | Start check; `AccountControllerTest`: `operationOnUnknownAccountReturnsNotFoundWithoutMutating`, `transferToUnknownAccountReturnsNotFoundWithoutMutating` | proven |
| An unknown operation, or a transfer without a destination, gives HTTP 400 | `AccountControllerTest`: `unknownOperationReturnsBadRequest`, `transferRequiresDestinationAccount` | proven |
| An incomplete transfer leaves the source account unchanged | `AccountTest`: `testIncompleteTransferLeavesSourceUnchanged` | proven |
| The client compiles and its tests pass | The `java` job in GitHub Actions | proven |

## Not proven yet

| Claim | What is missing | State |
| --- | --- | --- |
| The client publishes messages to Kafka | A recorded run with a Kafka broker | not proven |
| The server works with a separate HSQLDB server and ActiveMQ broker | A recorded run with both; the start check keeps both in memory | not proven |
| Large payments send a message to `taxQueue` | A test that reads the queue | not proven |
| Euro amounts are converted at a correct rate | The rate is a fixed learning value, not a market rate | not proven |
| Safe for real money | There is no sign-in and no permission check: this is a learning project | not proven |
