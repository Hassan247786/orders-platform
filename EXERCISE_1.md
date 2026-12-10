# Exercise 1 — prompt and verification

## Structured prompt (reconstructed from the request and repository)
Role: Act as a dbt analytics engineer.
Context: Read AGENTS.md, notebooks/orders_cleaning.ipynb, models/sources.yml and the dbt configuration.
Goal: Implement stg_orders and fct_daily_revenue with tests, matching the notebook.
Constraints: Dev only; do not edit raw data or Exercise 2; preserve guest orders and cleaning order.
Skills: DuckDB SQL, dbt source/ref, window functions, generic and singular tests, pandas reconciliation.
Done when: dbt build passes and daily and overall counts and revenue match the notebook for the same CSV.

## Verification
The notebook logic was executed using pandas on the supplied CSV. Expected results:

| Date | Orders | Revenue GBP |
|---|---:|---:|
| 2026-01-10 | 40 | 1861.97 |
| 2026-01-11 | 37 | 1596.42 |
| 2026-01-12 | 43 | 2110.15 |
| 2026-01-13 | 40 | 1829.52 |
| 2026-01-14 | 46 | 2221.69 |
| Total | 206 | 9619.75 |

Actual verification on 10 December 2026 (user-supplied terminal output; dbt 1.12.8, DuckDB adapter 1.11.1):

```text
Done. PASS=12 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=12
```

Both models built and all 10 data tests passed. The following query was run:

```sh
dbt show --profiles-dir . --target dev --inline "SELECT SUM(orders) AS total_orders, SUM(revenue_gbp) AS total_revenue FROM {{ ref('fct_daily_revenue') }}"
```

| Metric | Notebook | dbt | Result |
|---|---:|---:|---|
| Total orders | 206 | 206 | Match |
| Revenue GBP | 9619.75 | 9619.75 | Match |

The README's aggregate verification requirement is satisfied. Individual daily output has not been independently checked in the terminal; the daily reconciliation test passed against staging. To check daily output as well, run:

```sh
dbt show --profiles-dir . --target dev --inline "select * from {{ ref('fct_daily_revenue') }} order by order_date" --limit 10
```

## Reflection
The first local build found no models because the agent had not ensured that the generated files had been received and placed in the original repository. It reported “Nothing to do” and the reconciliation query failed because `fct_daily_revenue` was missing. The agent supplied the files again; after extraction both models and all tests passed and the aggregate totals matched. The delivery and model-discovery rule in AGENTS.md records this lesson.

A separate preventative review identified that a bare SQL NOT LIKE would discard NULL guest emails, unlike pandas endswith(..., na=False). The implemented model preserves these emails and AGENTS.md records the rule. No SQL defect was observed in the first build that actually discovered the models.
