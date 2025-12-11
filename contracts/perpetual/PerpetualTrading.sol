// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title PerpetualTrading
 * @notice Core contract for perpetual trading (open/close positions & PnL handling)
 * @dev Step C1: Initial core logic implementation (margin check / leverage / PnL skeleton)
 */

import "../interfaces/IPerp.sol";
import "../interfaces/IOracle.sol";
import "../interfaces/ILiquidityPool.sol";
import "../interfaces/IFundingRate.sol";
import "../libraries/MathLib.sol";
import "../libraries/PositionLib.sol";
import "../utils/PerpErrors.sol";
import "../utils/PerpEvents.sol";

contract PerpetualTrading is IPerp {

    using PositionLib for PositionLib.Position;

    // ------------------------------------------------------------
    // Storage
    // ------------------------------------------------------------

    IOracle public oracle;
    ILiquidityPool public liquidityPool;
    IFundingRate public fundingRate;

    mapping(address => PositionLib.Position) public positions;

    uint256 public constant MIN_MARGIN = 5e16; // 5%
    uint256 public constant MAX_LEVERAGE = 20; // 20x

    // ------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------
    constructor(
        address _oracle,
        address _liquidityPool,
        address _fundingRate
    ) {
        oracle = IOracle(_oracle);
        liquidityPool = ILiquidityPool(_liquidityPool);
        fundingRate = IFundingRate(_fundingRate);
    }

    // ------------------------------------------------------------
    // Internal Helpers
    // ------------------------------------------------------------

    function _checkLeverage(uint256 margin, uint256 size) internal pure {
        uint256 leverage = (size * 1e18) / margin;
        require(leverage <= MAX_LEVERAGE * 1e18, PerpErrors.LEVERAGE_TOO_HIGH);
    }

    function _checkMargin(uint256 margin) internal pure {
        require(margin >= MIN_MARGIN, PerpErrors.MARGIN_TOO_LOW);
    }

    function _getPrice(bytes32 asset) internal view returns (uint256) {
        return oracle.getPrice(asset);
    }

    // ------------------------------------------------------------
    // User Functions
    // ------------------------------------------------------------

    /**
     * @notice Opens a long or short position
     */
    function openPosition(
        bytes32 asset,
        uint256 size,
        uint256 margin,
        bool isLong
    ) external override {

        _checkMargin(margin);
        _checkLeverage(margin, size);

        uint256 price = _getPrice(asset);

        positions[msg.sender].open(
            asset,
            size,
            margin,
            price,
            isLong
        );

        emit PerpEvents.PositionOpened(
            msg.sender,
            asset,
            size,
            margin,
            price,
            isLong
        );
    }

    /**
     * @notice Closes an existing position
     */
    function closePosition(bytes32 asset) external override {

        PositionLib.Position storage pos = positions[msg.sender];
        require(pos.size > 0, PerpErrors.NO_POSITION);

        uint256 price = _getPrice(asset);

        int256 pnl = pos.calculatePnL(price);

        // Update liquidity pool balance
        liquidityPool.settlePnL(msg.sender, pnl);

        emit PerpEvents.PositionClosed(
            msg.sender,
            asset,
            pos.size,
            pnl,
            price
        );

        pos.clear();
    }
}
