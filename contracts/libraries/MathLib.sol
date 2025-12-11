// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

library MathLib {
    uint256 constant BPS_DIVISOR = 10000;

    function abs(int256 x) internal pure returns (uint256) {
        return uint256(x >= 0 ? x : -x);
    }

    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }

    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a : b;
    }

    // Safe mul-div: (x * y) / z
    function mulDiv(uint256 x, uint256 y, uint256 z) internal pure returns (uint256) {
        require(z != 0, "DIV_BY_ZERO");
        return (x * y) / z;
    }

    // PnL: (priceDiff / entryPrice) * size
    function calcPnl(
        uint256 entry,
        uint256 exit,
        uint256 size,
        bool isLong
    ) internal pure returns (int256) {
        if (isLong) {
            return int256((exit - entry) * size / entry);
        } else {
            return int256((entry - exit) * size / entry);
        }
    }

    // Leverage = size / margin
    function calcLeverage(uint256 size, uint256 margin) internal pure returns (uint256) {
        require(margin > 0, "MARGIN_ZERO");
        return (size * 1e18) / margin;
    }
}
