// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MockERC20.sol";
import "../src/VestingWallet.sol";

contract DeployVestingWallet is Script {
    function run() external {
        vm.startBroadcast();

     
        MockERC20 token = new MockERC20();

     
        VestingWallet vesting = new VestingWallet(address(token));

      
        token.mint(msg.sender, 1000 ether);
        token.approve(address(vesting), 1000 ether);

      
        vesting.createVestingSchedule(
            msg.sender,
            1000 ether,
            block.timestamp + 30 days,
            365 days
        );

        vm.stopBroadcast();
    }
}

