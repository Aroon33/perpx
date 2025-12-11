// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IPerp {
    function openPosition(
        bytes32 asset,
        uint256 size,
        uint256 margin,
        bool isLong
    ) external;

    function closePosition(bytes32 asset) external;
}
