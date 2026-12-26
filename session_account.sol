// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.20;

/// Custom account with an owner key (unrestricted) and a session key
/// limited to `transfer` calls up to `max_spend` on one allowed token.
contract SessionAccount {
    struct SignedAuth {
        bytes32 signer;
        bytes signature;
    }

    error UnknownSigner();
    error NotAllowed();
    error SpendLimitExceeded();

    bytes32 instance owner;
    bytes32 instance session_key;
    address instance allowed_token;
    int128 instance max_spend;

    constructor(
        bytes32 _owner,
        bytes32 _session_key,
        address _allowed_token,
        int128 _max_spend
    ) {
        owner = _owner;
        session_key = _session_key;
        allowed_token = _allowed_token;
        max_spend = _max_spend;
    }

    /// Updating the session key requires authorization from this account itself.
    function set_session_key(bytes32 new_key, int128 new_max_spend) public {
        address(this).requireAuth();
        session_key = new_key;
        max_spend = new_max_spend;
    }

    function __check_auth(
        bytes32 signature_payload,
        SignedAuth memory sig,
        Context[] memory auth_contexts
    ) public view {
        if (sig.signer == owner) {
            ed25519_verify(owner, signature_payload, sig.signature);
            return;
        }

        if (sig.signer != session_key) {
            revert UnknownSigner();
        }
        ed25519_verify(session_key, signature_payload, sig.signature);

        int128 total_spent = 0;
        for (uint32 i = 0; i < auth_contexts.length; i++) {
            Context memory ctx = auth_contexts[i];

            // Session key cannot deploy contracts or reconfigure this account.
            if (ctx.kind != ContextKind.Contract || ctx.contract_address == address(this)) {
                revert NotAllowed();
            }

            // Session key can only call `transfer` on `allowed_token`.
            if (ctx.contract_address != allowed_token || ctx.fn_name != "transfer") {
                revert NotAllowed();
            }

            (, , int128 amount) = abi.decode(ctx.args, (address, address, int128));
            if (amount < 0) {
                revert NotAllowed();
            }
            total_spent += amount;
            if (total_spent > max_spend) {
                revert SpendLimitExceeded();
            }
        }
    }
}
