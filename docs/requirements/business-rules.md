# NorthBridge Bank: Business Rules

## Customers
- BR-01: Each customer has a national ID. No two customers share one.
- BR-02: Customers must be at least 18 years old.
- BR-03: Monthly income cannot be negative.
- BR-04: Email is optional, but if provided it must be unique.
- BR-33: A national ID has 8 to 11 characters.
- BR-34: An email, when provided, must have a valid format.
- BR-35: Full name and national ID cannot be blank.

## Loan Products
- BR-05: The bank sells Personal and Auto loans.
- BR-06: Each product has a minimum and maximum amount and a minimum and
  maximum term in months. A minimum can never exceed its maximum.
- BR-36: A product type has a unique code and a unique name.
- BR-37: Product type code and name cannot be blank.
- BR-38: Product amounts and terms must be greater than zero.
- BR-39: Product names are unique and cannot be blank.
- BR-40: Every product belongs to exactly one product type.
- BR-41: A product type code has exactly 8 characters and is uppercase.

## Loan Applications
- BR-07: A customer applies for one product, requesting a positive amount
  and a term of at least 1 month.
- BR-08: An application status is one of: submitted, under_review,
  approved, rejected.
- BR-09: A rejected application must have a rejection reason.
- BR-10: The requested amount and term must fall within the product limits.

## Credit Assessment
- BR-11: An assessment has a credit score between 300 and 850 and a risk
  grade of A, B, C, D, or E.
- BR-12: Each application has at most one assessment.
- BR-13: Every assessment is performed by exactly one analyst.

## Loans
- BR-14: Only approved applications become loans, and one application
  creates at most one loan.
- BR-15: A loan's annual interest rate is between 0% and 40%.
- BR-16: A loan has a principal amount, a term in months, and a start date.
  The principal can differ from the requested amount.

## Repayment Schedule
- BR-17: A loan has a monthly schedule of installments, numbered 1, 2, 3...
  Installment numbers are unique within a loan.
- BR-18: Each installment has a due date and a scheduled amount greater
  than zero.

## Payments
- BR-19: Each payment belongs to exactly one loan.
- BR-20: A payment amount must be greater than zero. Payments are never
  deleted (audit trail).
- BR-21: A payment can be partial, full, or greater than the amount
  currently due.

## Payment Allocation
- BR-22: A payment can cover one or more installments, and an installment
  can be covered by one or more payments.
- BR-23: Every allocation links one payment to one installment of the
  same loan.
- BR-24: Each allocated amount must be greater than zero. The same
  (payment, installment) pair appears at most once.
- BR-25: The total allocated from a payment cannot exceed the payment amount.
- BR-26: The total allocated to an installment cannot exceed its scheduled amount.
- BR-27: Payments are allocated to the oldest unpaid installment first (FIFO).

## Excess Payments
- BR-28: Any part of a payment that is not allocated is customer credit.
  It is calculated as payment amount minus total allocated, not stored
  as a separate record (see ADR 0001).

## Calculated Values (never stored)
- BR-29: Remaining amount of an installment = scheduled amount minus the
  total allocated to it.
- BR-30: Outstanding balance of a loan = total scheduled amount minus
  total allocated amount.
- BR-31: Days overdue of a loan = today minus the due date of its oldest
  installment that still has a remaining amount, or 0 if none is past due.
- BR-32: A payment is early, on time, or late by comparing payment date
  with the due date of the installment it is allocated to.

## Enforcement Plan

| Rule | Mechanism |
|---|---|
| BR-01, BR-04, BR-12, BR-14, BR-17, BR-24 (pair) | `UNIQUE` constraints |
| BR-02, BR-03, BR-06, BR-08, BR-09, BR-11, BR-15, BR-18, BR-20, BR-24 (amount) | `CHECK` constraints |
| BR-07, BR-13, BR-14, BR-19 | `NOT NULL` + foreign keys |
| BR-10, BR-23 | Composite foreign key or trigger |
| BR-25, BR-26, BR-27 | Posting procedure with locking (transactions milestone) |
| BR-28 to BR-32 | Views and queries, never stored columns |