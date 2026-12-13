# Mermaid Test

```mermaid
erDiagram
    CUSTOMER ||--o{ LOAN_APPLICATION : submits

    CUSTOMER {
        bigint customer_id PK
        text national_id
    }

    LOAN_APPLICATION {
        bigint application_id PK
        bigint customer_id FK
    }
```