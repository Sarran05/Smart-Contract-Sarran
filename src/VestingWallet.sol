// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title VestingWallet
 * @notice Contrat de vesting ERC20 avec cliff et libération linéaire
 */
contract VestingWallet is Ownable, ReentrancyGuard {

    struct VestingSchedule {
        address beneficiary;     
        uint256 cliff;            
        uint256 duration;        
        uint256 totalAmount;      
        uint256 releasedAmount;   
    }

    IERC20 public immutable token;

    mapping(address => VestingSchedule) public vestingSchedules;

    constructor(address tokenAddress) Ownable(msg.sender) {
        token = IERC20(tokenAddress);
    }

    /**
     * @notice Crée un calendrier de vesting
     */
    function createVestingSchedule(
        address beneficiary,
        uint256 totalAmount,
        uint256 cliff,
        uint256 duration
    ) external onlyOwner {

        require(beneficiary != address(0), "Invalid beneficiary");
        require(totalAmount > 0, "Amount zero");
        require(duration > 0, "Duration zero");
        require(
            vestingSchedules[beneficiary].totalAmount == 0,
            "Vesting already exists"
        );

        // Transfert des tokens vers le contrat
        require(
            token.transferFrom(msg.sender, address(this), totalAmount),
            "Token transfer failed"
        );

        vestingSchedules[beneficiary] = VestingSchedule({
            beneficiary: beneficiary,
            cliff: cliff,
            duration: duration,
            totalAmount: totalAmount,
            releasedAmount: 0
        });
    }

    /**
     * @notice Réclamer les tokens libérés
     */
    function claimVestedTokens() external nonReentrant {
        VestingSchedule storage schedule = vestingSchedules[msg.sender];
        require(schedule.totalAmount > 0, "No vesting");

        uint256 vested = getVestedAmount(msg.sender);
        uint256 releasable = vested - schedule.releasedAmount;

        require(releasable > 0, "Nothing to claim");

        schedule.releasedAmount += releasable;
        require(
            token.transfer(msg.sender, releasable),
            "Transfer failed"
        );
    }

    /**
     * @notice Montant total libéré à un instant T
     */
    function getVestedAmount(address beneficiary)
        public
        view
        returns (uint256)
    {
        VestingSchedule memory schedule =
            vestingSchedules[beneficiary];

        if (block.timestamp < schedule.cliff) {
            return 0;
        }

        uint256 elapsed = block.timestamp - schedule.cliff;

        if (elapsed >= schedule.duration) {
            return schedule.totalAmount;
        }

        return (schedule.totalAmount * elapsed) / schedule.duration;
    }
}

