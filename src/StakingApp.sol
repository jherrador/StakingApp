// SPDX-License-Identifier: LGPL-3.0

pragma solidity 0.8.30;
import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

// Staking fixed amount => 10 tokens
// Staking reward period => 1 dia
contract StakingToken is Ownable {
    
    address public stakingToken;
    uint256 public fixStakingAmount;
    uint256 public stakingPeriod;
    mapping(address => uint256) userBalance;

    event ChangeStakingPeriod(uint256 newStakingPeriod_);
    event Stake(address userAddress_, uint256 depositAmount_);

    constructor(address stakingToken_, address owner_, uint256 fixStakingAmount_, uint256 stakingPeriod_) Ownable(owner_) {        
        stakingToken = stakingToken_;
        stakingPeriod = stakingPeriod_;
        fixStakingAmount = fixStakingAmount_;
    }

    function stake(uint256 amount_) external{
        require(amount_ == fixStakingAmount, "Incorrect Amount");
        require(userBalance[msg.sender] == 0, "Staking already completed");
        require(IERC20(stakingToken).balanceOf(msg.sender) >= amount_, "Not enought tokens");

        IERC20(stakingToken).transferFrom(msg.sender, address(this), amount_);
        userBalance[msg.sender] += amount_;

        emit Stake(msg.sender, amount_);
    }

    function unStake(uint256 amount_) external{

    }

    function claimRewards() external {

    }

    function changeStakingPeriod(uint256 newStakingPeriod_) external onlyOwner{
        stakingPeriod = newStakingPeriod_;
        emit ChangeStakingPeriod(newStakingPeriod_);
    }

    function setfixStakingAmount(uint256 newfixStakingAmount_) external onlyOwner{
        fixStakingAmount = newfixStakingAmount_;
    }

}