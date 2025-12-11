// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title LiquidityPool
 * @notice Holds collateral, settles PnL, updates user balance
 * @dev Simplified GMX-style pool (single-asset collateral)
 */
contract LiquidityPool {

    // -----------------------------------------------------
    // Storage
    // -----------------------------------------------------

    mapping(address => uint256) public balances;  // trader → collateral balance
    uint256 public totalLiquidity;                 // total collateral held in pool

    // -----------------------------------------------------
    // Events
    // -----------------------------------------------------

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);
    event PnLSettled(address indexed user, int256 pnl, uint256 newBalance);

    // -----------------------------------------------------
    // Deposit collateral (send in from frontend)
    // -----------------------------------------------------
    function deposit(uint256 amount) external {
        require(amount > 0, "INVALID_AMOUNT");

        balances[msg.sender] += amount;
        totalLiquidity += amount;

        emit Deposited(msg.sender, amount);
    }

    // -----------------------------------------------------
    // Withdraw collateral (only if margin allows)
    // -----------------------------------------------------
    function withdraw(uint256 amount) external {
        require(amount > 0, "INVALID_AMOUNT");
        require(balances[msg.sender] >= amount, "INSUFFICIENT_BALANCE");

        balances[msg.sender] -= amount;
        totalLiquidity -= amount;

        emit Withdrawn(msg.sender, amount);
    }

    // -----------------------------------------------------
    // PnL Settlement (called by PerpetualTrading)
    // -----------------------------------------------------
    function settlePnL(address user, int256 pnl) external {
        uint256 oldBalance = balances[user];

        // Positive PnL → increase balance
        if (pnl > 0) {
            uint256 gain = uint256(pnl);
            balances[user] = oldBalance + gain;
            totalLiquidity -= gain; // traders' gain reduces pool
        }

        // Negative PnL → reduce balance
        else if (pnl < 0) {
            uint256 loss = uint256(-pnl);

            if (loss >= oldBalance) {
                balances[user] = 0;
                totalLiquidity += oldBalance; // loss absorbed
            } else {
                balances[user] = oldBalance - loss;
                totalLiquidity += loss;
            }
        }

        emit PnLSettled(user, pnl, balances[user]);
    }

    // -----------------------------------------------------
    // View
    // -----------------------------------------------------
    function getBalance(address user) external view returns (uint256) {
        return balances[user];
    }
}
