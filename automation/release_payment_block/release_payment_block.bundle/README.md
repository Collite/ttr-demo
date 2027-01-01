# release_payment_block

## What this recipe decides

- `not_active`
- `hand_over`
- `keep`
- `release`

## What it reads

- `er.entity.invoice`
- `er.entity.order_block`
- `er.entity.payment_allocation`
- `er.entity.sales_order`
- `er.entity.stock_day`

## What it uses

- rule set `overdue_invoice`
- rule set `block_state`

## Parameters

- Tolerance for overdue invoices (CZK) (`invoice_tolerance`) = `100.00` (decimal)

## Mode

`per-candidate`
