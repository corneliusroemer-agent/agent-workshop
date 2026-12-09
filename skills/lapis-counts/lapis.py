#!/usr/bin/env python3
"""Small LAPIS helper for Loculus sites (e.g. Pathoplexus). Standard library only.

  lapis.py instances                              organism -> LAPIS URL, read from the site
  lapis.py agg ORGANISM|all [-f FIELD ...] [-n N] [--all-versions] [--json] [KEY=VALUE ...]

agg POSTs to <lapis>/sample/aggregated. By default it counts current sequences only
(versionStatus=LATEST_VERSION, isRevocation=false). With -f it groups by FIELD(s),
sorts by count descending and drops rows where a grouped field is empty; -n N keeps
the first N. KEY=VALUE adds an exact-match filter (fetch <lapis>/llms.txt for fields).
Use --site for another Loculus website (default https://pathoplexus.org).
"""
import argparse
import json
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor

CURRENT = {"versionStatus": "LATEST_VERSION", "isRevocation": False}


def get_json(url, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def instances(site):
    # The site lists its organisms and their LAPIS URLs; never hard-code the list.
    return get_json(f"{site.rstrip('/')}/loculus-info")["hosts"]["lapis"]


def aggregated(lapis_url, fields, top, all_versions, filters):
    # Everything goes in the POST body: query-string options are ignored on POST.
    body = {} if all_versions else dict(CURRENT)
    body.update(filters)
    if fields:
        body["fields"] = fields
    rows = get_json(f"{lapis_url}/sample/aggregated", body)["data"]
    if fields:
        # Sort and drop empties here rather than with orderBy/limit in the request,
        # so an empty value never takes one of the top N places.
        rows = [r for r in rows if all(r.get(f) not in (None, "") for f in fields)]
        rows.sort(key=lambda r: (-r["count"], [str(r[f]) for f in fields]))
        if top:
            rows = rows[:top]
    return rows


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--site", default="https://pathoplexus.org")
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("instances")
    a_ = sub.add_parser("agg")
    a_.add_argument("organism")
    a_.add_argument("-f", "--field", action="append", default=[])
    a_.add_argument("-n", "--top", type=int)
    a_.add_argument("--all-versions", action="store_true", help="count every version and revocation too")
    a_.add_argument("--json", action="store_true")
    a_.add_argument("filter", nargs="*", help="KEY=VALUE exact-match filters")
    a = p.parse_args()

    inst = instances(a.site)
    if a.cmd == "instances":
        for org, url in inst.items():
            print(f"{org}\t{url}")
        return
    filters = dict(kv.split("=", 1) for kv in a.filter)
    orgs = list(inst) if a.organism == "all" else [a.organism]
    with ThreadPoolExecutor(4) as ex:
        res = dict(zip(orgs, ex.map(lambda o: aggregated(inst[o], a.field, a.top, a.all_versions, filters), orgs)))
    if a.json:
        print(json.dumps(res, indent=1))
        return
    cols = a.field + ["count"]
    print("| organism | " + " | ".join(cols) + " |\n|" + "---|" * (len(cols) + 1))
    for org, rows in res.items():
        for r in rows:
            print(f"| {org} | " + " | ".join(str(r[c]) for c in cols) + " |")


if __name__ == "__main__":
    sys.exit(main())
