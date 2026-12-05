# NorthBridge Bank: Business Rules

## Customers
- BR-01: Each customer has a national ID. No two customers share one.
- BR-02: Customers must be at least 18 years old.
- BR-03: Monthly income cannot be negative.

## Loan products
- BR-04: We sell Personal and Auto loans.
- BR-05: Each product has a minimum and maximum amount, and a minimum
  and maximum term in months.

## Applications
- BR-06: A customer applies for a product, requesting an amount and a term.
- BR-07: An application is submitted, under_review, approved, or rejected.
- BR-08: A rejected application must have a reason.

## Credit assessment
- BR-09: An analyst assesses an application with a credit score (300-850)
  and a risk grade (A to E).
- BR-10: Each application has at most one assessment.

## Loans
- BR-11: Only approved applications become loans.
- BR-12: A loan has an annual interest rate between 0% and 40%.

## Repayments
- BR-13: A loan has a monthly schedule of installments.
- BR-14: Customers make payments, which can be late, partial, or early.
- BR-15: The outstanding balance and days overdue are calculated from the
  schedule and payments. Nobody types them in.