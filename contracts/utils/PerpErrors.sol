// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

library PerpErrors {
    // Generic
    string constant NOT_AUTHORIZED = "NOT_AUTHORIZED";
    string constant INVALID_AMOUNT = "INVALID_AMOUNT";
    string constant INVALID_PRICE = "INVALID_PRICE";
    string constant STALE_PRICE = "STALE_PRICE";
    string constant PRICE_DEVIATION_TOO_HIGH = "PRICE_DEVIATION_TOO_HIGH";
    string constant ORACLE_NOT_AVAILABLE = "ORACLE_NOT_AVAILABLE";

    // Liquidity
    string constant INSUFFICIENT_LP_SHARES = "INSUFFICIENT_LP_SHARES";

    // Margin
    string constant INSUFFICIENT_MARGIN = "INSUFFICIENT_MARGIN";
    string constant BELOW_LIQUIDATION_THRESHOLD = "BELOW_LIQUIDATION_THRESHOLD";
    string constant ABOVE_MAX_LEVERAGE = "ABOVE_MAX_LEVERAGE";

    // Trading
    string constant POSITION_NOT_FOUND = "POSITION_NOT_FOUND";
    string constant POSITION_SIZE_ZERO = "POSITION_SIZE_ZERO";
    string constant INVALID_SIDE = "INVALID_SIDE";

    // Funding
    string constant FUNDING_RATE_TOO_HIGH = "FUNDING_RATE_TOO_HIGH";

    // Order
    string constant ORDER_NOT_FOUND = "ORDER_NOT_FOUND";
    string constant INVALID_ORDER_TYPE = "INVALID_ORDER_TYPE";

    // System
    string constant INVALID_STATE = "INVALID_STATE";
}
