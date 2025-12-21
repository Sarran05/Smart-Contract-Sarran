// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SecureERC20} from "../src/SecureERC20.sol";

contract SecureERC20Test is Test {
    SecureERC20 token;

    address sarran = address(1);
    address loic   = address(2);

    function setUp() public {
        vm.warp(block.timestamp + 1 days);
        token = new SecureERC20(1000 ether, 100 ether);
        token.transfer(sarran, 100 ether);
        vm.deal(sarran, 1 ether);
        vm.deal(loic, 1 ether);
    }

 

    function testTransferOK() public {
        vm.prank(sarran);
        token.transfer(loic, 50 ether);

        assertEq(token.balanceOf(loic), 50 ether);
        assertEq(token.balanceOf(sarran), 50 ether);
    }

    

    function test_Revert_SecondTransferSameDay() public {
        vm.startPrank(sarran);

        token.transfer(loic, 10 ether);

        vm.expectRevert("Only one transfer per day");
        token.transfer(loic, 10 ether);

        vm.stopPrank();
    }

    function test_Revert_TransferTooMuch() public {
        vm.prank(sarran);

        vm.expectRevert("Amount exceeds limit");
        token.transfer(loic, 200 ether);
    }
}

