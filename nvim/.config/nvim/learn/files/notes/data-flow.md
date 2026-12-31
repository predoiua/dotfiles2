# Data flow

How an order travels from the shop to a report.

## Source views

`v_order_&1` hides the shop's tables. `vf_order_&1` adds amounts per order.

## Processing

`pkg_order_&1.process_order_in` reads the queue and fills the warehouse.
Amounts are converted to the [reference currency](glossary.md#reference-currency).

## Warehouse

Reports only read `wv_order_&1`.

| Layer | Object | Grain |
|---|---|---|
| Source | `v_order_&1` | order |
| Warehouse | `w_order_&1` | order |
| Reports | `wv_order_&1` | order |

Back to the [index](index.md).
