// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/AgentLedger.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        AgentLedger ledger = new AgentLedger();
        
        console.log("AgentLedger deployed at:", address(ledger));
        
        vm.stopBroadcast();
    }
}
