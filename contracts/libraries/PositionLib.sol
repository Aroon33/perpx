// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MathLib.sol";

/**
 * @title PositionLib
 * @notice Helper library for position bookkeeping & calculations
 */
library PositionLib {

    using MathLib for uint256;
    using MathLib for int256;

    // --------------------------------------------------------
    // Position Structure
    // --------------------------------------------------------
    struct Position {
        bytes32 asset;        // trading asset (BTC/USD etc)
        uint256 size;         // position size in USD
        uint256 margin;       // margin allocated
        uint256 entryPrice;   // entry price
        uint256 lastFunding;  // cumulative funding at entry
        bool isLong;          // direction
        bool exists;          // tracking flag
    }

    // --------------------------------------------------------
    // Position Management
    // --------------------------------------------------------

    function open(
        Position storage pos,
        bytes32 asset,
        uint256 size,
        uint256 margin,
        uint256 entryPrice,
        bool isLong
    ) internal {
        pos.asset = asset;
        pos.size = size;
        pos.margin = margin;
        pos.entryPrice = entryPrice;
        pos.lastFunding = 0;
        pos.isLong = isLong;
        pos.exists = true;
    }

    function clear(Position storage pos) internal {
        pos.asset = 0;
        pos.size = 0;
        pos.margin = 0;
        pos.entryPrice = 0;
        pos.lastFunding = 0;
        pos.isLong = false;
        pos.exists = false;
    }

    // --------------------------------------------------------
    // PnL Calculation
    // --------------------------------------------------------
    function calculatePnL(
        Position storage pos,
        uint256 price
    ) internal view returns (int256) {
        require(pos.exists, "NO_POSITION");

        return MathLib.calcPnl(
            pos.entryPrice,
            price,
            pos.size,
            pos.isLong
        );
    }

    // --------------------------------------------------------
    // Leverage Calculation
    // --------------------------------------------------------
    function leverage(Position storage pos) internal view returns (uint256) {
        require(pos.margin > 0, "MARGIN_ZERO");
        return (pos.size * 1e18) / pos.margin;
    }

    // --------------------------------------------------------
    // Margin Ratio Calculation
    // --------------------------------------------------------
    function marginRatio(
        Position storage pos,
        uint256 price
    ) internal view returns (int256) {
        int256 pnl = calculatePnL(pos, price);
        int256 equity = int256(pos.margin) + pnl;

        if (equity <= 0) return 0;

        return (equity * 1e18) / int256(pos.size);
    }

    // --------------------------------------------------------
    // Funding Adjustment
    // --------------------------------------------------------
    function applyFunding(
        Position storage pos,
        int256 fundingGrowth
    ) internal {
        // funding reduces or increases margin
        if (fundingGrowth != 0) {
            int256 newMargin = int256(pos.margin) - fundingGrowth;

            pos.margin = newMargin > 0 ? uint256(newMargin) : 0;
        }
    }
}
