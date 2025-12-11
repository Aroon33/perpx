// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title PriceOracle (Enhanced TWAP + Safety Checks)
 * @notice Secure price feed for the PerpX protocol
 * @dev Includes: direct price update, TWAP, deviation guard
 */
contract PriceOracle {

    // -----------------------------------------------------
    // Storage
    // -----------------------------------------------------

    struct PriceData {
        uint256 price;
        uint256 timestamp;
    }

    PriceData public lastPrice;
    PriceData public prevPrice;

    uint256 public constant MAX_DEVIATION = 15e16; // 15%
    uint256 public constant TWAP_INTERVAL = 30 minutes;

    address public admin;

    constructor() {
        admin = msg.sender;
    }

    // -----------------------------------------------------
    // Modifiers
    // -----------------------------------------------------
    modifier onlyAdmin() {
        require(msg.sender == admin, "NOT_ADMIN");
        _;
    }

    // -----------------------------------------------------
    // Admin Price Update
    // -----------------------------------------------------
    function updatePrice(uint256 newPrice) external onlyAdmin {
        require(newPrice > 0, "INVALID_PRICE");

        // Store previous
        prevPrice = lastPrice;

        // Update new
        lastPrice = PriceData({
            price: newPrice,
            timestamp: block.timestamp
        });

        // Deviation safety
        if (prevPrice.timestamp != 0) {
            uint256 diff = newPrice > prevPrice.price 
                ? newPrice - prevPrice.price 
                : prevPrice.price - newPrice;

            require(diff * 1e18 / prevPrice.price <= MAX_DEVIATION, "DEVIATION_TOO_HIGH");
        }
    }

    // -----------------------------------------------------
    // TWAP (Time-Weighted Average Price)
    // -----------------------------------------------------
    function getTwapPrice() public view returns (uint256) {
        if (prevPrice.timestamp == 0) {
            return lastPrice.price;
        }

        uint256 timeSinceLast = block.timestamp - lastPrice.timestamp;
        if (timeSinceLast >= TWAP_INTERVAL) {
            return lastPrice.price;
        }

        uint256 weightedPrev = prevPrice.price * (TWAP_INTERVAL - timeSinceLast);
        uint256 weightedLast = lastPrice.price * timeSinceLast;

        return (weightedPrev + weightedLast) / TWAP_INTERVAL;
    }

    // -----------------------------------------------------
    // Public read price (safe)
    // -----------------------------------------------------
    function getPrice(bytes32 /*asset*/) external view returns (uint256) {
        return getTwapPrice();
    }
}
