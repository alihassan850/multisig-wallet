// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
contract Multisig is ReentrancyGuard {
    struct Payment { address payable to; uint256 amount; uint256 approvals; bool executed; }
    mapping(address=>bool) public isOwner;
    Payment[] public payments;
    mapping(uint256=>mapping(address=>bool)) public approved;
    event Proposed(uint256 indexed id,address indexed to,uint256 amount);
    event Approved(uint256 indexed id,address indexed owner);
    event Executed(uint256 indexed id);
    modifier onlyOwner(){require(isOwner[msg.sender],"not owner");_;}
    constructor(address[3] memory owners){for(uint256 i;i<3;i++){address a=owners[i]; require(a!=address(0)&&!isOwner[a],"invalid owner"); isOwner[a]=true;}}
    receive() external payable {}
    function propose(address payable to,uint256 amount) external onlyOwner returns(uint256 id){require(to!=address(0)&&amount>0,"invalid payment"); id=payments.length; payments.push(Payment(to,amount,0,false)); emit Proposed(id,to,amount);}
    function approve(uint256 id) external onlyOwner {Payment storage p=payments[id]; require(!p.executed&&!approved[id][msg.sender],"already handled"); approved[id][msg.sender]=true; p.approvals++; emit Approved(id,msg.sender);}
    function execute(uint256 id) external onlyOwner nonReentrant {Payment storage p=payments[id]; require(!p.executed&&p.approvals>=2,"not executable"); p.executed=true; (bool ok,)=p.to.call{value:p.amount}(""); require(ok,"payment failed"); emit Executed(id);}
}
