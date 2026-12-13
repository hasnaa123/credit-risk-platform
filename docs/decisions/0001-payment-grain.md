# ADR 0001: Payment grain, allocation, and excess credit

Status: Accepted
Date: 2026-12-13

## Context
Customers pay their loans in ways that don't match the repayment schedule.
One payment can cover several installments (a customer pays 3,000 when each
installment is 1,000), and one installment can be paid by several payments
(500 now, 500 next week). A payment can also exceed what is currently owed.
The model must record these cases without losing history or storing values
that go stale.

## Decision
1. `payment`: one row = one transfer of money received from a customer for one loan.
2. `payment_allocation`: one row = the portion of one payment applied to one installment.
3. Allocation is a separate table because the table resolves the many-to-many relationship between payments and installments, since one payment can cover multiple installments and one installment can be paid through multiple payments.
4. Customer credit is calculated, not stored (BR-28). The credit of a payment is `payment_amount - SUM(allocated_amount)` for that payment. Credit of a loan is the sum of its payments' credits. Storing it would duplicate data and let it go stale.
5. Allocation results are stored, not recomputed (BR-27). They are financial records needed for audit, and a future change in allocation policy must not rewrite how past payments were applied.

## Consequences
### Easier
- Partial, early, late, and multi-installment payments all fit one model (BR-21, BR-22).
- Remaining amount, loan balance, and customer credit are always correct, because they are calculated and never stored (BR-28 to BR-30).
- Every payment is a separate record, so the transaction history is complete and auditable (BR-20).
- Allocation records show exactly how each payment was distributed.
- A change in allocation policy does not rewrite how past payments were applied (BR-27).

### Harder
- **BR-25 and BR-26 can't be enforced by a `CHECK`.** A `CHECK` sees one row, but these rules compare sums across many allocation rows. Fix: a posting procedure that locks rows and runs in one transaction.
- **FIFO allocation (BR-27) needs a procedure, not a single `INSERT`.** The payment and its allocations must be saved all or nothing. Fix: wrap them in a transaction.
- **The same-loan rule (BR-23) isn't enforced by basic foreign keys.** An allocation could link a payment to another loan's installment. Fix: a composite foreign key in a later ticket.
- **Computed values cost query time (BR-28 to BR-31).** They need joins and `SUM`. Fix: indexes on the foreign keys, and views or a warehouse layer if tables grow.
- **Refunds aren't modeled (BR-28).** A refunded overpayment would still look like available credit. Fix: a future `payment_refund` table.

## Alternatives considered
- `installment_id` on `payment`: rejected because one payment cannot point to three installments.
- Payment linked only to the loan: rejected because allocation would be recomputed each time and could change if the policy changes.
- Stored `customer_credit` table: rejected because it duplicates data and goes stale when allocations are added.

## Open questions / future extensions
- **Mistaken payments:** payments are never deleted (BR-20). A wrong payment is corrected with a reversal: a new `payment_reversal` row linked to the original, with a reason and date, so both stay visible. Reversed payments and their allocations are excluded from calculations.
- **Refunds:** a future `payment_refund` table tracks money returned to the customer. Then the credit of a payment becomes:
  `payment_amount - SUM(allocated_amount) - SUM(refunded_amount)`