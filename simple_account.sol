// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.20;

/// Minimal Soroban custom account owned by a single ed25519 public key.
contract SimpleAccount {
    bytes32 instance owner;

    constructor(bytes32 public_key) {
        owner = public_key;
    }

    function __check_auth(
        bytes32 signature_payload,
        bytes signature,
        Context[]
    ) public view {
        ed25519_verify(owner, signature_payload, signature);
    }
}
