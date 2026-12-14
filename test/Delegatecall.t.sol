// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {LogicContract} from "../src/LogicContract.sol";
import {CallerContract} from "../src/CallerContract.sol";

// Forge cheatcodes ka minimal interface, taake project ko koi external
// dependency (forge-std) na chahiye aur `forge test` seedha chal jaye.
interface Vm {
    function prank(address) external;
}

contract DelegatecallTest {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    LogicContract logic;
    CallerContract caller;
    address user = address(0xA11CE);

    function setUp() public {
        logic = new LogicContract();
        caller = new CallerContract(address(logic));
    }

    /// Delegatecall: A ki storage badalti hai, B ki nahi,
    /// aur msg.sender asal user rehta hai.
    function testDelegatecallWritesCallerStorage() public {
        vm.prank(user);
        caller.setValueViaDelegatecall(42);

        require(caller.value() == 42, "A ki value 42 honi chahiye");
        require(logic.value() == 0, "B ki value 0 rehni chahiye");
        require(caller.lastMsgSender() == user, "msg.sender asal user hona chahiye");
        require(logic.lastMsgSender() == address(0), "B ka lastMsgSender khaali rehna chahiye");
    }

    /// Normal call (muqabla): B ki storage badalti hai,
    /// aur B ko msg.sender A nazar aata hai.
    function testNormalCallWritesLogicStorage() public {
        vm.prank(user);
        caller.setValueViaCall(7);

        require(logic.value() == 7, "B ki value 7 honi chahiye");
        require(caller.value() == 0, "A ki value 0 rehni chahiye");
        require(
            logic.lastMsgSender() == address(caller),
            "normal call mein msg.sender A hona chahiye"
        );
    }

    /// Dono ek saath: pehle delegatecall, phir call — dono ki storage
    /// alag alag values rakhti hai.
    function testBothSideBySide() public {
        vm.prank(user);
        caller.setValueViaDelegatecall(42);
        vm.prank(user);
        caller.setValueViaCall(7);

        require(caller.value() == 42, "A = 42");
        require(logic.value() == 7, "B = 7");
        require(caller.lastMsgSender() == user, "A mein msg.sender user");
        require(logic.lastMsgSender() == address(caller), "B mein msg.sender A");
    }
}
