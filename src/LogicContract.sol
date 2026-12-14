// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title LogicContract (Contract B) — Assignment 15: delegatecall()
/// @notice Ye sirf CODE hai. Jab CallerContract isay delegatecall karta
///         hai to ye code Caller ki storage par chalta hai, is ki apni
///         storage par nahi.
contract LogicContract {
    // Storage layout — CallerContract se bilkul match karna zaroori hai:
    // slot 0: value
    // slot 1: lastMsgSender
    uint256 public value;
    address public lastMsgSender;

    event ValueSet(uint256 newValue, address msgSender, address contractAddress);

    function setValue(uint256 newValue) public {
        value = newValue;
        // Delegatecall mein msg.sender asal user rehta hai.
        // Normal call mein msg.sender CallerContract hota hai.
        lastMsgSender = msg.sender;
        emit ValueSet(newValue, msg.sender, address(this));
    }
}
