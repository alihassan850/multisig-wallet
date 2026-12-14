// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import "../src/Assignment.sol";

contract AssignmentTest is Test {
    function testTwoOwnersAndReplayProtection() public {
        address a=makeAddr("a"); address b=makeAddr("b"); address c=makeAddr("c"); address receiver=makeAddr("receiver");
        Multisig m=new Multisig([a,b,c]); vm.deal(address(m),1 ether);
        vm.prank(a); uint256 id=m.propose(payable(receiver),0.5 ether);
        vm.startPrank(a); m.approve(id); vm.expectRevert(); m.approve(id); vm.expectRevert(); m.execute(id); vm.stopPrank();
        vm.prank(b); m.approve(id); vm.prank(c); m.execute(id); assertEq(receiver.balance,0.5 ether);
        vm.prank(a); vm.expectRevert(); m.execute(id);
    }
}
