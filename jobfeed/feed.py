"""Tiny job feed for freshers. Read data/jobs.json, clean it, and filter."""
import json
import re

CITY_ALIASES = {
    "bangalore": "Bengaluru",
    "gurgaon": "Gurugram",
    "delhi": "New Delhi",
    "navi mumbai": "Mumbai",
}


def load(path="data/jobs.json"):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def normalize_city(city):
    """Normalize city names and aliases without depending on input casing."""
    c = (city or "").strip()
    if not c:
        return c
    return CITY_ALIASES.get(c.casefold(), c.title())


def min_years(experience):
    """Return the lowest stated number of years; Fresher/Internship means 0."""
    e = str(experience or "").lower()
    if "fresher" in e or "intern" in e:
        return 0
    nums = re.findall(r"\d+(?:\.\d+)?", e)
    values = [float(n) for n in nums]
    if not values:
        return None
    lowest = min(values)
    return int(lowest) if lowest.is_integer() else lowest


def is_fresher(job):
    """A post is for freshers if it accepts 0 or 1 years."""
    y = min_years(job.get("experience"))
    return y is not None and y <= 1


def dedupe(jobs):
    """Remove duplicate posts using case-insensitive company/title/city."""
    seen, out = set(), []
    for j in jobs:
        key = (
            str(j.get("company", "")).strip().casefold(),
            str(j.get("title", "")).strip().casefold(),
            normalize_city(j.get("city", "")).casefold(),
        )
        # URL query strings (for example, tracking parameters) do not affect
        # identity: the issue defines duplicates by company, title, and city.
        if key not in seen:
            seen.add(key)
            out.append(j)
    return out


def fresher_feed(jobs):
    return [dict(j, city=normalize_city(j.get("city", "")))
            for j in dedupe(jobs) if is_fresher(j)]


def search(jobs, city=None, role_contains=None, fresher_only=True):
    """Filter jobs by normalized city and title substring; newest posts first."""
    selected = fresher_feed(jobs) if fresher_only else [
        dict(j, city=normalize_city(j.get("city", ""))) for j in dedupe(jobs)
    ]
    if city:
        wanted_city = normalize_city(city).casefold()
        selected = [j for j in selected if j.get("city", "").casefold() == wanted_city]
    if role_contains:
        needle = str(role_contains).strip().casefold()
        selected = [j for j in selected if needle in str(j.get("title", "")).casefold()]
    return sorted(selected, key=lambda j: str(j.get("posted_on", "")), reverse=True)
