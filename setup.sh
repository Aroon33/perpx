#!/bin/bash

echo "=== Creating PerpX Full Project Structure ==="

# Root
mkdir -p perpx-backend
mkdir -p perpx-frontend
mkdir -p perpx-smart-contracts
mkdir -p perpx-indexer
mkdir -p perpx-keeper
mkdir -p perpx-oracle
mkdir -p perpx-database
mkdir -p perpx-monitoring

###############################################
# Backend API Server
###############################################
echo "Creating backend API server..."

mkdir -p perpx-backend/src/{routes,controllers,services,sockets,middleware,utils,config}
mkdir -p perpx-backend/tests

cat <<EOF > perpx-backend/package.json
{
  "name": "perpx-backend",
  "version": "1.0.0",
  "main": "src/app.js",
  "scripts": {
    "start": "node src/app.js",
    "dev": "nodemon src/app.js"
  },
  "dependencies": {
    "express": "^4.18.0",
    "cors": "^2.8.5",
    "ws": "^8.13.0",
    "pg": "^8.11.0",
    "jsonwebtoken": "^9.0.0"
  }
}
EOF

cat <<EOF > perpx-backend/src/app.js
const express = require('express');
const app = express();
app.use(express.json());
app.get('/', (req, res) => res.json({ message: "PerpX API Running" }));
module.exports = app;
EOF

###############################################
# Frontend (Next.js style structure)
###############################################
echo "Creating frontend..."

mkdir -p perpx-frontend/src/{components,pages,styles,lib,hooks,context}
mkdir -p perpx-frontend/public

cat <<EOF > perpx-frontend/package.json
{
  "name": "perpx-frontend",
  "version": "1.0.0",
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start"
  }
}
EOF

cat <<EOF > perpx-frontend/src/pages/index.js
export default function Home() {
  return <h1>PerpX DEX Frontend</h1>;
}
EOF

###############################################
# Smart Contracts (Hardhat)
###############################################
echo "Creating smart contract structure..."

mkdir -p perpx-smart-contracts/{contracts,scripts,test}

cat <<EOF > perpx-smart-contracts/hardhat.config.js
require("@nomicfoundation/hardhat-toolbox");

module.exports = {
  solidity: "0.8.20",
  networks: {
    arbitrum: {
      url: "",
      accounts: []
    }
  }
};
EOF

cat <<EOF > perpx-smart-contracts/contracts/PerpX.sol
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PerpX {
    uint public version = 1;
}
EOF

###############################################
# Indexer (Graph Protocol)
###############################################
echo "Creating The Graph indexer..."

mkdir -p perpx-indexer/{src,generated}

cat <<EOF > perpx-indexer/subgraph.yaml
specVersion: 0.0.4
schema:
  file: ./schema.graphql
dataSources: []
EOF

cat <<EOF > perpx-indexer/schema.graphql
type Position @entity {
  id: ID!
  trader: Bytes!
  sizeUSD: BigInt!
}
EOF

###############################################
# Keeper Bot (Liquidation bot)
###############################################
echo "Creating keeper bot..."

mkdir -p perpx-keeper/src

cat <<EOF > perpx-keeper/package.json
{
  "name": "perpx-keeper",
  "version": "1.0.0",
  "scripts": {
    "start": "node src/bot.js"
  }
}
EOF

cat <<EOF > perpx-keeper/src/bot.js
console.log("Keeper bot running...");
EOF

###############################################
# Oracle aggregator
###############################################
echo "Creating oracle service..."

mkdir -p perpx-oracle/src

cat <<EOF > perpx-oracle/src/aggregator.js
console.log("Oracle price aggregator running...");
EOF

###############################################
# Database (PostgreSQL schema)
###############################################
echo "Creating database schema..."

mkdir -p perpx-database/migrations

cat <<EOF > perpx-database/schema.sql
CREATE TABLE positions (
  id SERIAL PRIMARY KEY,
  trader VARCHAR(64),
  market VARCHAR(32),
  size_usd NUMERIC,
  collateral_usd NUMERIC
);
EOF

###############################################
# Monitoring (Prometheus + Grafana)
###############################################
echo "Creating monitoring stack..."

mkdir -p perpx-monitoring/{prometheus,grafana}

cat <<EOF > perpx-monitoring/prometheus/prometheus.yml
global:
  scrape_interval: 5s
scrape_configs:
  - job_name: "perpx-api"
    static_configs:
      - targets: ["localhost:3000"]
EOF

###############################################
# Finish
###############################################
echo "=================================="
echo " PerpX Full Stack Project Created!"
echo "=================================="
