// SPDX-License-Identifier: LGPL-3.0

pragma solidity 0.8.30;

import "forge-std/Test.sol";
import "../src/StakingApp.sol";
import "../src/StakingToken.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract StakingAppTest is Test {
    StakingApp stakingApp;
    StakingToken stakingToken;

    // StakingToken parameters
    string tokenName = "StakingTokenTest";
    string tokenSymbol = "STT";

    // StakingApp parameters;
    address owner = vm.addr(1);
    uint256 fixStakingAmount = 10;
    uint256 stakingPeriod = 1 days;
    uint256 rewardsPeriod = 1 ether;

    function setUp() external {
        stakingToken = new StakingToken(tokenName, tokenSymbol);
        stakingApp = new StakingApp(address(stakingToken), owner, fixStakingAmount, stakingPeriod, rewardsPeriod);
    }

    function testDeployment() external view {
        assert(address(stakingToken) != address(0));
        assert(address(stakingApp) != address(0));
    }

    function testChangeStakingPeriod() external {
        uint256 newStakingPeriod_ = 2 days;

        vm.startPrank(owner);

        uint256 stakingPeriodBefore_ = stakingApp.stakingPeriod();
        stakingApp.changeStakingPeriod(newStakingPeriod_);
        uint256 stakingPeriodAfter_ = stakingApp.stakingPeriod();

        assertNotEq(stakingPeriodBefore_, stakingPeriodAfter_);
        assertEq(stakingPeriodAfter_, newStakingPeriod_);

        vm.stopPrank();
    }

    function testChangeStakingPeriodShouldRevertIfNotOwner() external {
        uint256 newStakingPeriod_ = 2 days;

        vm.expectRevert();
        stakingApp.changeStakingPeriod(newStakingPeriod_);

        assertEq(stakingApp.stakingPeriod(), stakingPeriod);
    }

    function testContractCanReceiveEth() external {
        uint256 fundedAmount = 100 ether;

        vm.startPrank(owner);
        vm.deal(owner, fundedAmount);

        uint256 ethAmount = 1 ether;
        uint256 initialBalance = address(stakingApp).balance;

        (bool result,) = address(stakingApp).call{value: ethAmount}("");
        uint256 finalBalance = address(stakingApp).balance;
        require(result, "Transfer failed");

        uint256 finalOwnerBalance = address(owner).balance;

        assertEq(finalBalance, initialBalance + ethAmount);
        assertEq(finalOwnerBalance, fundedAmount - ethAmount);

        vm.stopPrank();
    }

    function testStakeCorrectly() public {
        vm.startPrank(owner);

        _stake();

        vm.stopPrank();
    }

    function testStakeRevertNoTokens() public {
        vm.startPrank(owner);
        uint256 tokenAmount = stakingApp.fixStakingAmount();

        vm.expectRevert("Not enought tokens");
        stakingApp.stake(tokenAmount);

        vm.stopPrank();
    }

    function testStakeCanNotDepositTwice() public {
        vm.startPrank(owner);

        // Minting tokens
        uint256 tokenAmount = stakingApp.fixStakingAmount() * 2;
        stakingToken.mint(tokenAmount);

        uint256 initialTokenBalance = IERC20(stakingToken).balanceOf(owner);
        assertEq(initialTokenBalance, tokenAmount);

        // Staking tokens
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(owner);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount);
        stakingApp.stake(stakingApp.fixStakingAmount());

        uint256 fixStakingAmount_ = stakingApp.fixStakingAmount();
        vm.expectRevert("Staking already completed");
        stakingApp.stake(fixStakingAmount_);

        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(owner);

        assertEq(stakingApp.userBalance(owner), stakingApp.fixStakingAmount());
        assertEq(IERC20(stakingToken).balanceOf(owner), initialTokenBalance - fixStakingAmount);
        assertEq(IERC20(stakingToken).balanceOf(address(stakingApp)), fixStakingAmount);
        assertEq(elapsePeriodBefore, 0);
        assertEq(elapsePeriodAfter, block.timestamp);

        vm.stopPrank();
    }

    function testStakeIncorrectAmount() public {
        vm.startPrank(owner);

        vm.expectRevert("Incorrect Amount");
        stakingApp.stake(fixStakingAmount + 1);

        vm.stopPrank();
    }

    function testUnstakeCorrectly() external {
        vm.startPrank(owner);

        _stake();

        uint256 userTokenBalanceAfterStake = IERC20(stakingToken).balanceOf(owner);
        uint256 appTotalStakedAmountBeforeUnstake = IERC20(stakingToken).balanceOf(address(stakingApp));

        stakingApp.unStake();

        uint256 appTotalStakedAmountAfterUnstake = IERC20(stakingToken).balanceOf(address(stakingApp));
        uint256 userTokenBalanceAfterUnstake = IERC20(stakingToken).balanceOf(owner);

        assertEq(stakingApp.userBalance(owner), 0);
        assertEq(userTokenBalanceAfterUnstake, userTokenBalanceAfterStake + fixStakingAmount);
        assertEq(appTotalStakedAmountAfterUnstake, appTotalStakedAmountBeforeUnstake - fixStakingAmount);

        vm.stopPrank();
    }

    function testUnstakeZeroWithoutDeposit() external {
        vm.startPrank(owner);

        uint256 initialUserBalance = stakingApp.userBalance(owner);

        stakingApp.unStake();

        uint256 endUserBalance = stakingApp.userBalance(owner);

        assertEq(initialUserBalance, 0);
        assertEq(endUserBalance, 0);

        vm.stopPrank();
    }

    function testClaimRewardsCorrectly() external {
        vm.startPrank(owner);

        uint256 fundedAmount = 100 ether;
        vm.deal(owner, fundedAmount);

        (bool result,) = address(stakingApp).call{value: fundedAmount - 2 ether}("");
        require(result, "Transfer failed");

        _stake();

        vm.warp(block.timestamp + stakingPeriod + 1);

        uint256 initialEthBalance = owner.balance;
        uint256 elapsePeriod_ = block.timestamp - stakingApp.elapsePeriod(owner);
        uint256 rewards = stakingApp.rewardsPeriod() * (elapsePeriod_ / stakingApp.stakingPeriod());

        stakingApp.claimRewards();

        uint256 endEthBalance = owner.balance;
        assertEq(stakingApp.elapsePeriod(owner), block.timestamp);
        assertEq(endEthBalance, initialEthBalance + rewards);

        vm.stopPrank();
    }

    function testClaimRewardsRevertNotStaking() external {
        vm.startPrank(owner);

        vm.expectRevert("Not staking");
        stakingApp.claimRewards();
    }

    function testClaimRewardsRevertNeedWait() external {
        vm.startPrank(owner);

        _stake();

        vm.expectRevert("Need to wait");
        stakingApp.claimRewards();
    }

    function testFixStakingAmount() external {
        vm.startPrank(owner);

        uint256 newfixStakingAmount_ = 15;
        stakingApp.setfixStakingAmount(newfixStakingAmount_);
        vm.stopPrank();
    }

    function testFixStakingAmountNotOwner() external {
        uint256 newfixStakingAmount_ = 15;
        vm.expectRevert();
        stakingApp.setfixStakingAmount(newfixStakingAmount_);
    }

    // Helpers

    function _stake() internal {
        uint256 tokenAmount = stakingApp.fixStakingAmount();
        stakingToken.mint(tokenAmount);

        uint256 initialTokenBalance = IERC20(stakingToken).balanceOf(owner);
        uint256 elapsePeriodBefore = stakingApp.elapsePeriod(owner);
        assertEq(initialTokenBalance, tokenAmount);

        IERC20(stakingToken).approve(address(stakingApp), tokenAmount);
        stakingApp.stake(tokenAmount);

        uint256 elapsePeriodAfter = stakingApp.elapsePeriod(owner);

        assertEq(stakingApp.userBalance(owner), tokenAmount);
        assertEq(IERC20(stakingToken).balanceOf(owner), initialTokenBalance - fixStakingAmount);
        assertEq(IERC20(stakingToken).balanceOf(address(stakingApp)), fixStakingAmount);
        assertEq(elapsePeriodBefore, 0);
        assertEq(elapsePeriodAfter, block.timestamp);
    }
}
