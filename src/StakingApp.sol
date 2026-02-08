// SPDX-License-Identifier: LGPL-3.0

pragma solidity 0.8.30;
import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

// Staking fixed amount => 10 tokens
// Staking reward period => 1 dia
contract StakingApp is Ownable {
    address public stakingToken;
    uint256 public fixStakingAmount;
    uint256 public stakingPeriod;
    uint256 public rewardsPeriod;

    mapping(address => uint256) public userBalance;
    mapping(address => uint256) public elapsePeriod;

    event ChangeStakingPeriod(uint256 newStakingPeriod_);
    event Stake(address userAddress_, uint256 depositAmount_);
    event Unstake(address userAddress_, uint256 unstakedAmount_);
    event EtherSent(uint256 amount_);

    constructor(
        address stakingToken_,
        address owner_,
        uint256 fixStakingAmount_,
        uint256 stakingPeriod_,
        uint256 rewardsPeriod_
    ) Ownable(owner_) {
        stakingToken = stakingToken_;
        stakingPeriod = stakingPeriod_;
        fixStakingAmount = fixStakingAmount_;
        rewardsPeriod = rewardsPeriod_;
    }

    function stake(uint256 amount_) external {
        require(amount_ == fixStakingAmount, "Incorrect Amount");
        require(userBalance[msg.sender] == 0, "Staking already completed");
        require(IERC20(stakingToken).balanceOf(msg.sender) >= amount_, "Not enought tokens");

        bool result = IERC20(stakingToken).transferFrom(msg.sender, address(this), amount_);
        require(result, "Transfer failed");

        userBalance[msg.sender] += amount_;
        elapsePeriod[msg.sender] = block.timestamp;

        emit Stake(msg.sender, amount_);
    }

    function unStake() external {
        uint256 userBalance_ = userBalance[msg.sender];

        userBalance[msg.sender] = 0;

        bool result = IERC20(stakingToken).transfer(msg.sender, userBalance_);
        require(result, "Transfer failed");

        emit Unstake(msg.sender, userBalance_);
    }

    function claimRewards() external {
        //Requires
        require(userBalance[msg.sender] == fixStakingAmount, "Not staking");

        uint256 elapsePeriod_ = block.timestamp - elapsePeriod[msg.sender];
        require(elapsePeriod_ > stakingPeriod, "Need to wait");

        elapsePeriod[msg.sender] = block.timestamp;
        // Calcular cuanto son los rewards
        uint256 rewards = rewardsPeriod * (elapsePeriod_ / stakingPeriod);

        (bool result,) = msg.sender.call{value: rewards}("");
        require(result, "Transfer failed");
    }

    function changeStakingPeriod(uint256 newStakingPeriod_) external onlyOwner {
        stakingPeriod = newStakingPeriod_;
        emit ChangeStakingPeriod(newStakingPeriod_);
    }

    function setfixStakingAmount(uint256 newfixStakingAmount_) external onlyOwner {
        fixStakingAmount = newfixStakingAmount_;
    }

    receive() external payable onlyOwner {
        emit EtherSent(msg.value);
    }
}
