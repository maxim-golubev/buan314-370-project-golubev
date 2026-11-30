# Wrangling log

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Kept flights departing San Diego (`Origin == "SAN"`) from the 13 monthly files; kept 27 of 110 columns | Scope of the project: SAN departures. Other columns are not needed (actual wheel/gate times, other airports' codes, diverted-leg detail) | 7,620,135 | 110,162 | `02_extract_san.R` |
