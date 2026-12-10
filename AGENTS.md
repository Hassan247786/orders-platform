# Agent instructions

- Stack: Python 3.10+, pandas/Jupyter, dbt-core and dbt-duckdb, local DuckDB. Run from the repository root.
- Setup: `pip install -r requirements.txt`.
- Commands: `dbt debug --profiles-dir . --target dev`, `dbt build --profiles-dir . --target dev`, `dbt test --profiles-dir . --target dev`.
- Use snake_case, `stg_` for staging views and `fct_` for fact tables. Use `source()` for raw data and `ref()` for model dependencies. Put tests in model YAML or `tests/`.
- Work only against dev; never run prod, modify raw CSVs, or expose real customer data.
- Treat the notebook as the specification. Compare daily and overall totals against the same CSV; a successful build alone is not sufficient.
- Review rule: SQL filters must explicitly preserve NULL guest emails. Filter QA rows before deduplicating, and preserve the notebook's case-sensitive suffix matching. Do not use a bare NOT LIKE predicate on nullable emails.

- Delivery rule: provide the actual changed files with paths relative to the repository root. Before running dbt build, confirm `dbt ls --profiles-dir . --target dev --resource-type model` discovers both expected models; a successful connection or a build with nothing to do is not evidence of implementation.
