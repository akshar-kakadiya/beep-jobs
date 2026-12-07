# Notes
- `normalize_city` matched aliases case-sensitively; it now trims input and matches aliases case-insensitively.
- `min_years` selected the last number in a range; it now selects the lowest stated number.
- `dedupe` compared raw strings; it now compares company, title, and normalized city case-insensitively.
- Tracking query strings do not affect duplicate identity because URLs are not part of the documented identity key.
- Added `search()` with city and case-insensitive title filtering, optional fresher filtering, and newest-first ordering.
- Added a dependency-free HTTP endpoint: `python -m jobfeed.server` then `GET /jobs?city=Pune&q=analyst`.
- Kept the supplied tests unchanged; no implementation approach was discarded.
