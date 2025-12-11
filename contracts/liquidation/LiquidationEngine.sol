// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../interfaces/IOracle.sol";
import "../interfaces/ILiquidityPool.sol";
import "../libraries/PositionLib.sol";
import "../libraries/MathLib.sol";
import "../utils/PerpErrors.sol";
import "../utils/PerpEvents.sol";

/**
 * @title LiquidationEngine
 * @notice Handles forced liquidation when margin is insufficient
 * @dev E2: Full liquidation logic (margin ratio & penalty)
 */
contract LiquidationEngine {

    using PositionLib for PositionLib.Position;

    IOracle public oracle;
    ILiquidityPool public liquidityPool;

    uint256 public constant MAINTENANCE_MARGIN = 625e12;  // 0.625%
    uint256 public constant LIQUIDATION_PENALTY = 5e16;   // 5% penalty

    mapping(address => PositionLib.Position) public positions;

    constructor(address _oracle, address _liquidityPool) {
        oracle = IOracle(_oracle);
        liquidityPool = ILiquidityPool(_liquidityPool);
    }

    // -------------------------------------------------------
    // Check if liquidatable
    // -------------------------------------------------------
    function isLiquidatable(address user) public view returns (bool) {
        PositionLib.Position memory pos = positions[user];
        if (!pos.exists) return false;

        uint256 price = oracle.getPrice(pos.asset);
        int256 mr = pos.marginRatio(price);

        return mr < int256(MAINTENANCE_MARGIN);
    }

    // -------------------------------------------------------
    // Execute Liquidation
    // -------------------------------------------------------
    function liquidate(address user) external {
        PositionLib.Position storage pos = positions[user];
        require(pos.exists, PerpErrors.NO_POSITION);

        uint256 price = oracle.getPrice(pos.asset);
        int256 mr = pos.marginRatio(price);

        require(mr < int256(MAINTENANCE_MARGIN), PerpErrors.NOT_LIQUIDATABLE);

        // Calculate PnL
        int256 pnl = pos.calculatePnL(price);

        // Penalty (fixed % of margin)
        uint256 penalty = (pos.margin * LIQUIDATION_PENALTY) / 1e18;

        // Settle PnL into liquidity pool
        liquidityPool.settlePnL(user, pnl);

        // Apply penalty to user's balance
        if (penalty > 0) {
            liquidityPool.settlePnL(user, -int256(penalty));
        }

        emit PerpEvents.Liquidated(
            user,
            pos.asset,
            pos.size,
            price,
            pnl,
            penalty
        );

        // Remove position
        pos.clear();
    }
}
