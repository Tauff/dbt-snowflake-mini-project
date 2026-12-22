# dbt-on-Snowflake mini-project

A hands-on learning project rebuilding a small slice of Snowflake ELT
the dbt way: declared sources with freshness checks, staging models
that clean and deduplicate, a reusable intermediate join, and an
incremental mart with data tests.

> Scope note: this is a learning project on synthetic data, not
> production dbt experience. It shows how my Snowflake ELT judgement
> (incremental loads, data-quality checks, orchestration) transfers
> to dbt.

## Architecture

raw_customers / raw_orders (declared sources, freshness-checked)
  -> stg_customers / stg_orders   (trim, lowercase, dedupe via QUALIFY)
  -> int_customer_orders          (orders + customers joined once, reused)
  -> fct_orders                   (incremental merge on order_id)

![Lineage](docs/lineage.png)

## Design decisions

- **Staging cleans one raw table at a time.** `stg_orders` dedupes
  with `QUALIFY ROW_NUMBER() ... = 1` and standardises status casing,
  so every downstream model sees one clean row per order.
- **Intermediate holds reusable logic.** The customer–order join lives
  in `int_customer_orders` once; marts `ref()` it instead of each
  repeating the join.
- **The mart is incremental.** `fct_orders` uses
  `materialized='incremental'`, `unique_key='order_id'` and the
  `merge` strategy, so new orders insert and changed orders update
  without a full rebuild — the same pattern as incremental loads in
  my production Snowflake pipelines.
- **Tests point at the master table.** The `relationships` test on
  `fct_orders.customer_id` targets `stg_customers` (one row per
  customer), not the intermediate model it was built from — testing
  against its own input would always pass and prove nothing.
- **Bad data fails loudly.** `unique`, `not_null`, `accepted_values`
  and `relationships` tests run with the build; I verified a
  deliberately invalid status makes `accepted_values` fail.

## How it would run in production

Airflow stays the scheduler; dbt is one well-tested step inside it:

1. Source freshness check (alert if the raw drop is late)
2. `dbt build` (models + tests in DAG order)
3. Notify on failure with the failing test/model name

Retries, alerting and SLAs stay in Airflow, where the team already
manages them. dbt doesn't replace orchestration — it makes the
transformation layer version-controlled, tested and documented.

## Running it

Requires a Snowflake account and a local dbt profile
(`~/.dbt/profiles.yml`, never committed). Then:

    dbt build
    dbt docs generate

## Sessions

- [x] 1. Setup, sources, freshness
- [x] 2. Staging + intermediate models
- [x] 3. Incremental mart
- [x] 4. Tests + documentation
- [x] 5. Deployment thinking + polish
