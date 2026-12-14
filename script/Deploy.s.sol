// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import "../src/Assignment.sol";
contract Deploy is Script {
    function run() external {
        vm.startBroadcast();
        address[3] memory owners=[vm.envAddress("OWNER_1"),vm.envAddress("OWNER_2"),vm.envAddress("OWNER_3")];
        Multisig m=new Multisig(owners); console2.log("Wallet",address(m));
        vm.stopBroadcast();
    }
}
