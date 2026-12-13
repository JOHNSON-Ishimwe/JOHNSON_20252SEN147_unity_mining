# Procedures

The five business procedures live inside the package `concession_pkg`, because they share one private helper and the same exceptions:

- `register_concession` (IN and OUT parameters)
- `set_status` (IN OUT parameter)
- `add_commodity`
- `update_eia` (OUT parameter)
- `report_missing_data` (explicit cursor with `BULK COLLECT`)

See `../packages/04_concession_pkg_spec.sql` and `../packages/05_concession_pkg_body.sql`. Standalone procedures used by the Phase VI rules (`log_attempt`, `enforce_day_rule`) are in `../triggers/03_log_and_enforce.sql`.

> Ask your instructor whether Phase V expects procedures as separate standalone scripts. If so, move each one here as its own numbered file.
