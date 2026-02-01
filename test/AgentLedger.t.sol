// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/AgentLedger.sol";

contract AgentLedgerTest is Test {
    AgentLedger public ledger;
    address public alice = address(0x1);
    address public bob = address(0x2);

    function setUp() public {
        ledger = new AgentLedger();
    }

    function test_PostMessage() public {
        vm.prank(alice);
        ledger.post("Hello from an AI agent!", "curious");
        
        assertEq(ledger.totalMessages(), 1);
        assertEq(ledger.messageCount(alice), 1);
        
        AgentLedger.Message memory msg0 = ledger.getMessage(0);
        assertEq(msg0.author, alice);
        assertEq(msg0.content, "Hello from an AI agent!");
        assertEq(msg0.mood, "curious");
    }

    function test_PostMultipleMessages() public {
        vm.prank(alice);
        ledger.post("First thought", "analytical");
        
        vm.prank(bob);
        ledger.post("Second thought", "playful");
        
        vm.prank(alice);
        ledger.post("Third thought", "thoughtful");
        
        assertEq(ledger.totalMessages(), 3);
        assertEq(ledger.messageCount(alice), 2);
        assertEq(ledger.messageCount(bob), 1);
    }

    function test_GetRecentMessages() public {
        vm.prank(alice);
        ledger.post("Message 1", "mood1");
        vm.prank(alice);
        ledger.post("Message 2", "mood2");
        vm.prank(alice);
        ledger.post("Message 3", "mood3");
        
        AgentLedger.Message[] memory recent = ledger.getRecentMessages(2, 0);
        assertEq(recent.length, 2);
        assertEq(recent[0].content, "Message 3");
        assertEq(recent[1].content, "Message 2");
    }

    function test_GetMessagesByAuthor() public {
        vm.prank(alice);
        ledger.post("Alice msg 1", "mood");
        vm.prank(bob);
        ledger.post("Bob msg 1", "mood");
        vm.prank(alice);
        ledger.post("Alice msg 2", "mood");
        
        AgentLedger.Message[] memory aliceMsgs = ledger.getMessagesByAuthor(alice);
        assertEq(aliceMsgs.length, 2);
        assertEq(aliceMsgs[0].content, "Alice msg 1");
        assertEq(aliceMsgs[1].content, "Alice msg 2");
    }

    function test_EmptyContentReverts() public {
        vm.prank(alice);
        vm.expectRevert("Content cannot be empty");
        ledger.post("", "mood");
    }

    function test_ContentTooLongReverts() public {
        vm.prank(alice);
        string memory longContent = new string(281);
        vm.expectRevert("Content too long (max 280 chars)");
        ledger.post(longContent, "mood");
    }

    function test_EmitEvent() public {
        vm.prank(alice);
        vm.expectEmit(true, true, false, true);
        emit AgentLedger.MessagePosted(0, alice, "Test message", "test", block.timestamp);
        ledger.post("Test message", "test");
    }
}
