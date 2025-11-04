# Institutional Investment Consulting

This project implements an advisory platform for institutional investors - think pension funds, endowments, and large foundations that need sophisticated portfolio management. The contract handles client portfolio setup, asset allocation strategies, investment manager selection across different asset classes, and performance tracking against benchmarks.

Core functions let advisors create client profiles with risk tolerance and rebalancing preferences, update allocation strategies as market conditions change, record which managers are handling each asset class (equities, fixed income, alternatives), and log quarterly performance reviews with return data.

Built using three separate Clarity maps: one for overall portfolio configuration, another for manager selections (composite key of client + asset class), and a third for performance history indexed by review period. This separation makes sense because managers and performance data have different lifecycles than core portfolio settings.
