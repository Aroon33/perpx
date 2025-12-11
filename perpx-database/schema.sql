CREATE TABLE positions (
  id SERIAL PRIMARY KEY,
  trader VARCHAR(64),
  market VARCHAR(32),
  size_usd NUMERIC,
  collateral_usd NUMERIC
);
