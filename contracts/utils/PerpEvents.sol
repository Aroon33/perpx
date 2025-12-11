// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

library PerpEvents {
    // Liquidity
    event Deposit(address indexed user, uint256 amount, uint256 shares);
    event Withdraw(address indexed user, uint256 shares, uint256 amountOut);

    // Trading
    event PositionOpened(
        address indexed user,
        bytes32 indexed asset,
        bool isLong,
        uint256 size,
        uint256 entryPrice,
        uint256 margin
    );

    event PositionClosed(
        address indexed user,
        bytes32 indexed asset,
        uint256 size,
        uint256 exitPrice,
        int256 pnl
    );

    // Liquidation
    event Liquidated(
        address indexed user,
        bytes32 indexed asset,
        uint256 size,
        uint256 price,
        address liquidator
    );

    // Funding
    event FundingPaid(
        bytes32 indexed asset,
        uint256 fundingRate,
        uint256 timestamp
    );

    // Oracle
    event PriceUpdated(bytes32 indexed asset, uint256 price);
}
