// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title FundingRate
 * @notice Calculates funding payments between long & short positions
 * @dev D1: Funding rate system based on premium index
 */
contract FundingRate {

    // ----------------------------------------
    // Storage
    // ----------------------------------------

    uint256 public lastFundingTime;          // timestamp of last funding update
    int256 public fundingRate;               // funding rate (scaled 1e18)
    int256 public premiumIndex;              // index reflecting market imbalance

    uint256 public constant FUNDING_INTERVAL = 1 hours;
    int256 public constant MAX_FUNDING_RATE = 1e16; // 1% max per hour

    // asset → funding growth (global)
    mapping(bytes32 => int256) public cumulativeFundingRate;

    // ----------------------------------------
    // Events
    // ----------------------------------------

    event FundingUpdated(
        bytes32 indexed asset,
        int256 fundingRate,
        int256 premiumIndex,
        uint256 timestamp
    );

    // ----------------------------------------
    // Admin (oracle) update premium index
    // ----------------------------------------

    function updatePremiumIndex(bytes32 asset, int256 _premium) external {
        premiumIndex = _premium;
        _updateFunding(asset);
    }

    // ----------------------------------------
    // Core Funding Logic
    // ----------------------------------------

    function _updateFunding(bytes32 asset) internal {
        uint256 current = block.timestamp;
        if (lastFundingTime == 0) {
            lastFundingTime = current;
            return;
        }

        uint256 elapsed = current - lastFundingTime;
        if (elapsed < FUNDING_INTERVAL) return;

        // Calculate new funding rate based on premium index
        int256 rawFunding = premiumIndex;

        // Clamp to MAX_FUNDING_RATE
        if (rawFunding > MAX_FUNDING_RATE) {
            rawFunding = MAX_FUNDING_RATE;
        } else if (rawFunding < -MAX_FUNDING_RATE) {
            rawFunding = -MAX_FUNDING_RATE;
        }

        fundingRate = rawFunding;

        // Apply funding over time
        int256 fundingGrowth = (fundingRate * int256(elapsed)) / int256(FUNDING_INTERVAL);

        cumulativeFundingRate[asset] += fundingGrowth;

        lastFundingTime = current;

        emit FundingUpdated(asset, fundingRate, premiumIndex, current);
    }

    // ----------------------------------------
    // View functions
    // ----------------------------------------

    /// @notice Returns the current cumulative funding rate for a given asset
    function getCumulativeFunding(bytes32 asset) external view returns (int256) {
        return cumulativeFundingRate[asset];
    }
}
