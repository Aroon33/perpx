#!/bin/bash

echo "==== Creating PerpX Smart Contract Directory Structure ===="

# base directory
BASE_DIR="contracts"

# create folders
mkdir -p $BASE_DIR/core
mkdir -p $BASE_DIR/oracle
mkdir -p $BASE_DIR/liquidation
mkdir -p $BASE_DIR/liquidity
mkdir -p $BASE_DIR/perpetual
mkdir -p $BASE_DIR/interfaces
mkdir -p $BASE_DIR/libraries
mkdir -p $BASE_DIR/utils
mkdir -p $BASE_DIR/mock

# create skeleton contract files
touch $BASE_DIR/core/PerpetualTrading.sol
touch $BASE_DIR/liquidity/LiquidityPool.sol
touch $BASE_DIR/oracle/PriceOracle.sol
touch $BASE_DIR/liquidation/LiquidationEngine.sol
touch $BASE_DIR/perpetual/FundingRate.sol
touch $BASE_DIR/perpetual/OrderBook.sol

# interfaces
touch $BASE_DIR/interfaces/IPerp.sol
touch $BASE_DIR/interfaces/ILiquidityPool.sol
touch $BASE_DIR/interfaces/IOracle.sol
touch $BASE_DIR/interfaces/ILiquidationEngine.sol
touch $BASE_DIR/interfaces/IFundingRate.sol
touch $BASE_DIR/interfaces/IOrderBook.sol

# libraries
touch $BASE_DIR/libraries/MathLib.sol
touch $BASE_DIR/libraries/PositionLib.sol
touch $BASE_DIR/libraries/FundingLib.sol
touch $BASE_DIR/libraries/PriceLib.sol

# utils
touch $BASE_DIR/utils/PerpErrors.sol
touch $BASE_DIR/utils/PerpEvents.sol

# mocks
touch $BASE_DIR/mock/MockOracle.sol
touch $BASE_DIR/mock/MockToken.sol

echo "==== Directory structure created successfully ====
