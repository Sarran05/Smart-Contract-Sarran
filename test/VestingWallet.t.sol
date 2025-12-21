// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {VestingWallet} from "../src/VestingWallet.sol";
import {MockERC20} from "../src/MockERC20.sol";

contract VestingWalletTest is Test {

    VestingWallet vesting;
    MockERC20 token;

    address sarran = address(1);

    function setUp() public {
      
        token = new MockERC20();
	token.mint(address(this), 1000 ether);

       
        vesting = new VestingWallet(address(token));

       
        token.approve(address(vesting), 1000 ether);

        
        vesting.createVestingSchedule(
            sarran,
            1000 ether,
            block.timestamp + 30 days,
            365 days
        );
    }

    
    function test_Revert_BeforeCliff() public {
        vm.prank(sarran);
        vm.expectRevert("Nothing to claim");
        vesting.claimVestedTokens();
    }

    
    function test_ClaimDuringVesting() public {
        vm.warp(block.timestamp + 180 days);

        vm.prank(sarran);
        vesting.claimVestedTokens();

        assertGt(token.balanceOf(sarran), 0);
    }

   
    function test_ClaimAllAfterVesting() public {
        vm.warp(block.timestamp + 400 days);

        vm.prank(sarran);
        vesting.claimVestedTokens();

        assertEq(token.balanceOf(sarran), 1000 ether);
    }
}

