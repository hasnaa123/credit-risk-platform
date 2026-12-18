# NorthBridge Bank — Entity Relationship Diagram

This document describes the database structure of the NorthBridge Bank credit management platform, including its entities, attributes, relationships, and important database constraints.

## Mermaid ER Diagram

```mermaid
erDiagram

    CUSTOMER ||--o{ LOAN_APPLICATION : submits
    LOAN_PRODUCT ||--o{ LOAN_APPLICATION : offers
    LOAN_PRODUCT ||--o{ PRODUCT_TYPE : has
    ANALYST ||--o{ CREDIT_ASSESSMENT : assesses
    LOAN_APPLICATION ||--o| CREDIT_ASSESSMENT : receives
    LOAN_APPLICATION ||--o| LOAN : becomes
    LOAN ||--|{ INSTALLMENT : has
    LOAN ||--o{ PAYMENT : receives
    PAYMENT ||--o{ PAYMENT_ALLOCATION : generates
    INSTALLMENT ||--o{ PAYMENT_ALLOCATION : receives

    CUSTOMER {
        bigint customer_id PK
        text national_id UK
        text full_name
        date birth_date
        decimal monthly_income
        text email UK
        timestamp created_at
    }
    PRODUCT_TYPE {
        bigint tyoe_id PK
        text type_code
        text type_name
        text description
        timestamp created_at
    }


    LOAN_PRODUCT {
        bigint product_id PK
        bigint type_id
        decimal minimum_amount
        decimal maximum_amount
        int minimum_term_months
        int maximum_term_months
        timestamp created_at
    }

    

    LOAN_APPLICATION {
        bigint application_id PK
        bigint customer_id FK
        bigint product_id FK
        decimal requested_amount
        int requested_term_months
        text status
        text rejection_reason
        timestamp created_at
    }

    ANALYST {
        bigint analyst_id PK
        text full_name
        timestamp created_at
    }

    CREDIT_ASSESSMENT {
        bigint assessment_id PK
        bigint application_id FK, UK
        bigint analyst_id FK
        int credit_score
        text risk_grade
        timestamp assessed_at
    }

    LOAN {
        bigint loan_id PK
        bigint application_id FK, UK
        decimal principal_amount
        int term_months
        date start_date
        decimal annual_interest_rate
        timestamp created_at
    }

    INSTALLMENT {
        bigint installment_id PK
        bigint loan_id FK
        int installment_number
        date due_date
        decimal scheduled_amount
        timestamp created_at
    }

    PAYMENT {
        bigint payment_id PK
        bigint loan_id FK
        date payment_date
        decimal payment_amount
        timestamp created_at
    }

    PAYMENT_ALLOCATION {
        bigint allocation_id PK
        bigint installment_id FK
        bigint payment_id FK
        decimal allocated_amount
        timestamp created_at
    }
```

## Relationships and Cardinalities

| Relationship | Cardinality | Description |
|---|---|---|
| Customer – LoanApplication | 1:N | A customer can submit multiple applications. |
| LoanProduct – LoanApplication | 1:N | A product can be requested in multiple applications. |
| Analyst – CreditAssessment | 1:N | An analyst can perform multiple assessments. |
| LoanApplication – CreditAssessment | 1:0..1 | An application can have at most one assessment. |
| LoanApplication – Loan | 1:0..1 | An application can create at most one loan. |
| Loan – Installment | 1:N | A loan has its repayment installments. |
| Loan – Payment | 1:N | A loan can receive multiple payments. |
| Payment – PaymentAllocation | 1:N | A payment can generate multiple allocations. |
| Installment – PaymentAllocation | 1:N | An installment can receive multiple allocations. |

## Constraints Not Fully Represented in the ER Diagram

### UNIQUE Constraints

- `customer.national_id`
- `customer.email` (optional but unique)
- `credit_assessment.application_id`
- `loan.application_id`
- `(loan_id, installment_number)` in `installment`
- `(payment_id, installment_id)` in `payment_allocation`

### CHECK Constraints

- Customer must be at least 18 years old.
- Monthly income cannot be negative.
- Product minimum amount and term cannot exceed their maximum values.
- Application status must be one of: `submitted`, `under_review`, `approved`, `rejected`.
- A rejected application must have a rejection reason.
- Credit score must be between 300 and 850.
- Risk grade must be A, B, C, D, or E.
- Annual interest rate must be between 0% and 40%.
- Installment scheduled amount must be greater than zero.
- Payment amount must be greater than zero.
- Allocation amount must be greater than zero.

### Business Logic and Referential Integrity

- Only approved applications can become loans.
- Every assessment must reference exactly one application and one analyst.
- Every payment must belong to exactly one loan.
- Every allocation must link a payment and an installment belonging to the same loan.
- Total allocations cannot exceed the payment amount or installment scheduled amount.
- Payments must be allocated using FIFO (oldest unpaid installment first).

These rules require appropriate foreign keys, composite foreign keys, CHECK constraints, triggers, or transaction-safe posting procedures.

## Calculated Values (Not Stored)

The following values are calculated dynamically rather than stored as database columns:

- Customer credit = Payment amount − Total allocated.
- Installment remaining amount = Scheduled amount − Total allocated.
- Loan outstanding balance = Total scheduled amount − Total allocated.
- Days overdue = Today − Due date of the oldest installment with a remaining amount, or zero if none is past due.
- Payment timing = Early, on time, or late based on payment date and the due date of the allocated installment.

See the Business Rules document for the complete definitions (BR-01 to BR-32).
