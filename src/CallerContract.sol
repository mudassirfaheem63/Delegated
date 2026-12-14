// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title CallerContract (Contract A) — Assignment 15: delegatecall()
/// @notice A, B (LogicContract) ka code delegatecall se chalata hai.
///         Code B ka hai, lekin storage A ki badalti hai aur msg.sender
///         asal user hi rehta hai.
contract CallerContract {
    // Storage layout — LogicContract se bilkul match:
    // slot 0: value
    // slot 1: lastMsgSender
    // slot 2: logicContract (ye B mein nahi hai, is liye B ka code
    //         is slot ko kabhi nahi chhoota)
    uint256 public value;
    address public lastMsgSender;
    address public logicContract;

    error DelegatecallFailed();
    error CallFailed();

    constructor(address _logicContract) {
        logicContract = _logicContract;
    }

    /// @notice B ka setValue code A ki storage par chalao.
    ///         Nateeja: A.value badlega, B.value waisa hi rahega,
    ///         aur B ke code ko msg.sender tum (asal user) nazar aaoge.
    function setValueViaDelegatecall(uint256 newValue) public {
        (bool success,) = logicContract.delegatecall(
            abi.encodeWithSignature("setValue(uint256)", newValue)
        );
        if (!success) revert DelegatecallFailed();
    }

    /// @notice Muqable ke liye normal call: B ka code B ki hi storage
    ///         par chalta hai, aur B ko msg.sender ye contract (A)
    ///         nazar aata hai, asal user nahi.
    function setValueViaCall(uint256 newValue) public {
        (bool success,) =
            logicContract.call(abi.encodeWithSignature("setValue(uint256)", newValue));
        if (!success) revert CallFailed();
    }
}
