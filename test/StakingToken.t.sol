// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/StakingToken.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract StakingTokenTest is Test {
    StakingToken public stakingToken;
    string name = "StakingTokenTest";
    string symbol = "STT";
    address randomUser = vm.addr(1);

    function setUp() public {
        stakingToken = new StakingToken(name, symbol);
    }

    function testStakingTokenMintsCorrectly(uint256 amount) public{

        vm.startPrank(randomUser);
        uint256 initialTokenBalance_ = IERC20(address(stakingToken)).balanceOf(randomUser);
        
        stakingToken.mint(amount);
        uint256 finalTokenBalance_ = IERC20(address(stakingToken)).balanceOf(randomUser);
        assertEq(finalTokenBalance_, initialTokenBalance_ + amount);
        assertEq(finalTokenBalance_ - initialTokenBalance_, amount);
        vm.stopPrank();
    }
}
