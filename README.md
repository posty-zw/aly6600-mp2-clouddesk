# CloudDesk dbt Pipeline: ALY6600 Mini Project 2

A layered dbt project on Snowflake that transforms four raw CloudDesk tables into
tested marts: staging → intermediate → marts, plus an SCD Type 2 snapshot of
subscriptions.

CloudDesk is a B2B SaaS company: accounts hold subscriptions and users, and raise
support tickets.

## 1. Loading the raw data in Snowsight

I created the schema and loaded the four CSVs with **Data → Add Data → Load files
into a table**, letting Snowflake detect column types.

```sql
USE DATABASE ALY6600_LAB;
CREATE SCHEMA IF NOT EXISTS CLOUDDESK;
```

| CSV file | Table | Rows |
|---|---|---|
| mp2_accounts.csv | MP2_ACCOUNTS | 60 |
| mp2_subscriptions.csv | MP2_SUBSCRIPTIONS | 70 |
| mp2_users.csv | MP2_USERS | 301 |
| mp2_tickets.csv | MP2_TICKETS | 600 |

Type detection loaded some timestamp columns (including `updated_at`) as text.
The staging models cast them explicitly.

## 2. Setting up the dbt project in Snowflake

Under **Transformation** in Snowsight, I created a new dbt project, connected it to
this GitHub repository, and ran the commands from the workspace (dbt 1.9.4,
Snowflake adapter 1.9.2, target `dev`). The workspace holds the connection profile,
so no credentials are in this repo.

## 3. Running it

| Command | Result |
|---|---|
| `dbt debug` | Used to check the connection and configuration |
| `dbt run` | 9 models built: 4 staging views, 2 intermediate views, 3 mart tables |
| `dbt test` | 27 tests: 26 passed, 1 warning |
| `dbt snapshot` | `snap_subscriptions` created (with a data-type warning, see Known limitations) |

The warning is `assert_active_subscriptions_have_mrr` (13 rows): active subscriptions
whose placeholder price of 99999 was set to NULL in staging. I set it to warn
severity because the NULL is a deliberate cleaning decision.

## 4. Structure

| Layer | Models | Materialization | What it does |
|---|---|---|---|
| Staging | stg_accounts, stg_subscriptions, stg_users, stg_tickets | view | One per source table: casts types, trims and lowercases codes (`URGENT`/`High`/`high`, `Active`/`active`, `Admin`/`admin`; `URGENT` becomes `critical`), and sets `mrr = 99999` to NULL with an `is_mrr_outlier` flag. Only layer using `source()`. |
| Intermediate | int_tickets_enriched, int_account_health | view | Joins tickets to accounts and calculates `resolution_hours`; rolls subscriptions, users and tickets up to one row per account, starting from accounts so no account is dropped. `ref()` only. |
| Marts | fct_tickets, dim_account, dim_date | table | One row per ticket with date keys; one row per account with health metrics; a generated calendar. `ref()` only. |
| Snapshot | snap_subscriptions | snapshot | Timestamp strategy on `updated_at`, unique key `subscription_id`, read from the raw `MP2_SUBSCRIPTIONS` table. |

## 5. Tests

Defined in `models/staging/stg_schema.yml`, `models/marts/marts_schema.yml` and `tests/`:

- **unique / not_null** on every primary key, plus `not_null` on `dim_account.ticket_count`
- **accepted_values** on subscription status, ticket priority, ticket status and user role
- **relationships**: subscriptions, tickets and users → accounts; `fct_tickets` → `dim_account` and `dim_date`
- **dbt_utils.accepted_range** on `fct_tickets.resolution_hours`
- **Custom SQL**:
  - `assert_dim_account_ticket_count_matches_fact`: ticket counts in `dim_account` must add up to the rows in `fct_tickets`
  - `assert_active_subscriptions_have_mrr` (warn)
  - `assert_no_negative_resolution`

Each test has a description explaining why it matters for this data and what would
break downstream if it failed.

## 6. Known limitations

- **Snapshot strategy.** I used the timestamp strategy because the source has an
  `updated_at` column. However, 8 of 70 subscriptions have `updated_at` earlier than
  `started_at`, so the column is not fully reliable as a change signal. The check
  strategy (comparing plan, seats, mrr and status) would avoid depending on it.
- **Snapshot data type.** `updated_at` was loaded as text, so dbt warned that it
  doesn't match the snapshot's TIMESTAMP_NTZ columns. Reading the snapshot from
  `stg_subscriptions`, which casts the column, would remove the warning.
- **dim_date** is a fixed 2022–2025 range rather than being derived from the data.
- **Open tickets** get `closed_date_key = 0`, which has no matching row in `dim_date`.
- **fct_tickets** repeats account attributes (company, industry, region) that also
  live in `dim_account`.
- **4 accounts** have no industry and appear as NULL in industry reporting.
