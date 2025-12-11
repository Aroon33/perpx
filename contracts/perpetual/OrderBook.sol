// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title OrderBook
 * @notice Minimal order book for PerpX (suitable for off-chain execution engines)
 * @dev Stores user orders and emits events; off-chain backend performs matching.
 */
contract OrderBook {

    // -----------------------------------------------------
    // Structs
    // -----------------------------------------------------
    enum OrderType {
        MARKET,
        LIMIT
    }

    struct Order {
        uint256 id;
        bytes32 asset;
        bool isLong;
        uint256 size;
        uint256 price;        // limit price (ignored for market)
        OrderType orderType;
        uint256 timestamp;
        address user;
        bool active;
    }

    // -----------------------------------------------------
    // Storage
    // -----------------------------------------------------
    uint256 public nextOrderId = 1;
    mapping(uint256 => Order) public orders;
    mapping(address => uint256[]) public userOrders;

    // -----------------------------------------------------
    // Events
    // -----------------------------------------------------
    event OrderPlaced(
        uint256 indexed id,
        address indexed user,
        bytes32 asset,
        bool isLong,
        uint256 size,
        uint256 price,
        OrderType orderType
    );

    event OrderCancelled(uint256 indexed id, address indexed user);

    // -----------------------------------------------------
    // Create Order
    // -----------------------------------------------------
    function placeOrder(
        bytes32 asset,
        bool isLong,
        uint256 size,
        uint256 price,
        OrderType orderType
    ) external returns (uint256) {

        require(size > 0, "INVALID_SIZE");

        uint256 id = nextOrderId++;

        orders[id] = Order({
            id: id,
            asset: asset,
            isLong: isLong,
            size: size,
            price: price,
            orderType: orderType,
            timestamp: block.timestamp,
            user: msg.sender,
            active: true
        });

        userOrders[msg.sender].push(id);

        emit OrderPlaced(id, msg.sender, asset, isLong, size, price, orderType);
        return id;
    }

    // -----------------------------------------------------
    // Cancel Order
    // -----------------------------------------------------
    function cancelOrder(uint256 id) external {
        Order storage order = orders[id];
        require(order.active, "NOT_ACTIVE");
        require(order.user == msg.sender, "NOT_OWNER");

        order.active = false;

        emit OrderCancelled(id, msg.sender);
    }

    // -----------------------------------------------------
    // Read Functions
    // -----------------------------------------------------

    function getOrder(uint256 id) external view returns (Order memory) {
        return orders[id];
    }

    function getUserOrders(address user) external view returns (uint256[] memory) {
        return userOrders[user];
    }

    function isActive(uint256 id) external view returns (bool) {
        return orders[id].active;
    }
}
