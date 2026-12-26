# Solang Custom Accounts (`__check_auth`)

Companion code for **Custom Accounts in Solidity on Stellar Soroban: `__check_auth` Explained**.

- `simple_account.sol` — minimal ed25519 custom account.
- `session_account.sol` — owner key + spend-limited session key using `Context[] auth_contexts`.

## Compile

Tested with Solang `main` (`v0.4.0-43-g827c3f97`):

```bash
solang compile --target soroban simple_account.sol
solang compile --target soroban session_account.sol
```

Both compile with zero warnings and produce `SimpleAccount.wasm` and `SessionAccount.wasm`.
