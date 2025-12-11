// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../liquidity/LiquidityPool.sol";
import "../perpetual/PerpetualTrading.sol";
import "../perpetual/OrderBook.sol";

/**
 * @title Router
 * @notice Simplified execution router for PerpX Protocol
 * @dev Combines pool operations, trading actions, and order placement
 */
contract Router {

    LiquidityPool public immutable liquidityPool;
    PerpetualTrading public immutable trading;
    OrderBook public immutable orderBook;

    constructor(
        address _pool,
        address _trading,
        address _orderBook
    ) {
        liquidityPool = LiquidityPool(_pool);
        trading = PerpetualTrading(_trading);
        orderBook = OrderBook(_orderBook);
    }

    // -----------------------------------------------------
    // Combined: Deposit → Open Position
    // -----------------------------------------------------
    function depositAndOpen(
        uint256 margin,
        bytes32 asset,
        uint256 size,
        bool isLong
    ) external {
        liquidityPool.deposit(margin);

        trading.openPosition(
            asset,
            size,
            margin,
            isLong
        );
    }

    // -----------------------------------------------------
    // Combined: Close Position → Withdraw
    // -----------------------------------------------------
    function closeAndWithdraw(bytes32 asset, uint256 amount) external {
        trading.closePosition(asset);
        liquidityPool.withdraw(amount);
    }

    // -----------------------------------------------------
    // Order Placement (simple wrapper)
    // -----------------------------------------------------
    function placeOrder(
        bytes32 asset,
        bool isLong,
        uint256 size,
        uint256 price,
        OrderBook.OrderType orderType
    ) external returns (uint256) {
        return orderBook.placeOrder(
            asset,
            isLong,
            size,
            price,
            orderType
        );
    }
}
