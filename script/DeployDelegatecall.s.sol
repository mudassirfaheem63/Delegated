// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {LogicContract} from "../src/LogicContract.sol";
import {CallerContract} from "../src/CallerContract.sol";

// Forge broadcast cheatcodes ka minimal interface (forge-std ki
// dependency ke baghair deploy script chalane ke liye).
interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployDelegatecall {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    function run() public returns (address logic, address caller) {
        vm.startBroadcast();
        LogicContract logicContract = new LogicContract();
        CallerContract callerContract = new CallerContract(address(logicContract));
        vm.stopBroadcast();
        return (address(logicContract), address(callerContract));
    }
}
