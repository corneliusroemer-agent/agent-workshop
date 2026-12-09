---
name: pathoplexus-lapis
description: >
  Querying Pathoplexus/Loculus data through the LAPIS API - the per-organism instance model,
  discovering fields, exact vs substring (.regex) filtering, cross-field OR via advancedQuery,
  the /sample/{details,aggregated,databaseConfig} endpoints, and the silent-failure traps. Use
  whenever fetching Pathoplexus or Loculus records/metadata, searching by accession, author or
  institution, joining SRA/ENA run accessions to Pathoplexus records, or when a LAPIS query
  returns 400, wrong counts, or misses matches you expect.
---

> **In this workshop use the demo instance:** replace `lapis.pathoplexus.org` with `lapis-demo.pathoplexus.org` and `pathoplexus.org` with `demo.pathoplexus.org`.

# Pathoplexus / LAPIS: querying patterns & traps

Pathoplexus (https://pathoplexus.org) is a [Loculus](https://loculus.org) instance; its query API
is **LAPIS** (same engine as cov-spectrum/genspectrum), backed by **SILO**.

Verified against LAPIS **0.8.0** / SILO **0.11.0**, 2026-07-28. Version-check via `lapisVersion`
/ `siloVersion` in any response's `info` block, or `/<organism>/sample/info` — behaviour below has
already changed between versions.

For architecture/repos/where-code-lives, use the **`loculus-orientation`** skill.

## Read this first: the instance `llms.txt`

```
https://lapis.pathoplexus.org/<organism>/llms.txt
```

18 KB of **instance-specific**, LLM-oriented API docs: every metadata field, filter syntax per
field type, endpoint list, worked examples. Rendered per instance from a template in the LAPIS
source. **Fetch it before guessing at syntax** — it is the cheapest ground truth available.

It only exists on that per-organism path. `lapis.pathoplexus.org/llms.txt`,
`/<organism>/sample/llms.txt`, `lapis.genspectrum.org/llms.txt`, `loculus.org/llms.txt` are all 404.

## The one thing to internalise: LAPIS is PER-ORGANISM

One LAPIS instance per organism, mounted on its own path. **There is no cross-organism query.**
To cover many organisms, query each and join locally (fan out concurrently — every organism in
~0.25 s, no throttling observed up to 60 concurrent requests).

```
https://lapis.pathoplexus.org/<organism>/sample/<endpoint>
```

### Discovering organisms (do NOT scrape the homepage)

**`GET <website host>/loculus-info`** is the sanctioned discovery endpoint — unauthenticated, CORS
`*`, one small JSON document. The Loculus CLI (`cli/src/loculus_cli/instance_info.py`) and
`raw-reads-processing/build-index.sh` both consume it:

```bash
curl -s https://pathoplexus.org/loculus-info \
  | python3 -c "import sys,json; print(list(json.load(sys.stdin)['organisms']))"
```

It lives on the **website** host — `pathoplexus.org`, *not* `lapis.pathoplexus.org` and *not*
`backend.pathoplexus.org`. Alongside `organisms` (keyed by name, each carrying `schema` and
`referenceGenomes`) it returns **`hosts.lapis`**, a name→LAPIS-base-URL map, which is exactly what
you need next — plus `hosts.{backend,keycloak,website}`, `title` and `minCliVersion`. It is served
by the Astro route `website/src/pages/loculus-info/index.ts`, so it exists on every Loculus
deployment; on a host behind basic auth it 401s
unauthenticated, like everything else there — pass `-u` as usual.

**Live, fetched when this skill loaded:**

Organisms: !`curl -s --max-time 8 https://pathoplexus.org/loculus-info 2>/dev/null | python3 -c "import sys,json;print(' '.join(json.load(sys.stdin)['organisms']))" 2>/dev/null || echo '(fetch failed - run the curl above yourself)'`

**No list is written down here on purpose.** A previous version of this section named the
organisms inline ("14 organisms as of 2026-07-28"), and on 2026-09-11 a session read that line
instead of running the command, missed `zika`, and swept 14 of 15 organisms. The enumeration next
to the recipe is what gets used; that is why the line above is generated rather than typed.

**Fallback — the backend OpenAPI enum**, where the `organism` path parameter is a closed enum. Use
it when you are already holding the backend host and not the website one:

```bash
curl -s --compressed https://backend.pathoplexus.org/api-docs \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['components']['schemas']['Organism']['enum'])"
```

- **The backend is what has no organisms endpoint** — `backend.pathoplexus.org/organisms` is 401,
  and `pathoplexus.org/api/organisms`, `/organisms`, `/config.json` and
  `lapis.pathoplexus.org/organisms` are all 404 (the website 404s return a 33 KB HTML page, so
  check the status, not the body). `/loculus-info` on the website host is the one that exists.
- Listing OpenAPI `paths` does **not** work: paths are generic templates (`/{organism}/submit`).
  The enum is the list.
- Use `/api-docs`; `/v3/api-docs` returns 401.
- **Always pass `--compressed`** on `/api-docs`: 238 KB raw vs **14.5 KB** gzipped, ~0.08 s.
  `/loculus-info` is small enough not to care.
- Every organism in the list serves LAPIS — all 15 answered `/sample/aggregated` with 200 on
  2026-09-11 — so it needs no cross-check before you fan out.
- Both recipes work on any Loculus instance: `<website host>/loculus-info`, `<backend
  host>/api-docs`, same JSON paths.
- `pathoplexus.org`, `backend.pathoplexus.org` and `lapis.pathoplexus.org` all send
  `access-control-allow-origin: *`, so browser-side tools need no proxy (works from `file://` too).

### Discovering an organism's fields — `databaseConfig`

```bash
curl -s https://lapis.pathoplexus.org/cchf/sample/databaseConfig
```

Returns `schema.instanceName` (the **human display name**, same string the website shows),
`schema.primaryKey`, `schema.features`, and `schema.metadata[]` with a **`type` per field**
(`string` / `int` / `float` / `date` / `boolean`). ~157 fields for cchf, ~102 of them `string`.

This is the right way to enumerate fields — it gives types, which you need because **only
`string` fields support `.regex`**. (Asking for a bogus field and parsing the 400 also lists field
names, but without types.)

**Field sets genuinely differ across organisms.** Segmented organisms carry per-segment suffixes
(`insdcAccessionFull_L/_M/_S`, `completeness_L`, …) while unsegmented ones have the bare name. So
a fixed field list reused across organisms **will** break — see the 400 rule below.

## Endpoints (under `/<organism>/sample/`)

- **`/details`** — metadata rows. The workhorse.
- **`/aggregated`** — counts. Bare = total; `fields=<a,b>` = GROUP BY; add filters to count a subset.
- **`/unalignedNucleotideSequences`**, **`/alignedNucleotideSequences`** — FASTA (per-segment
  variants for segmented organisms). `/alignedAminoAcidSequences` for genes.
- **`/databaseConfig`**, **`/info`**, **`/referenceGenome`** — instance introspection.

Two useful endpoints sit at the **organism root, NOT under `/sample/`**:

- **`POST /<organism>/query/parse`** — validates an `advancedQuery` **without executing it**, and
  returns the parsed SILO filter tree. Use it to debug syntax instead of guessing.
  Body is `{"queries": ["<query>", …]}` (an **array**, not an `advancedQuery` key), plus optional
  `"doFullValidation": true` to also have SILO check semantics (unknown genes, invalid mutation
  positions). `/sample/query/parse` is a **404**.
  ```bash
  curl -s -X POST https://lapis.pathoplexus.org/cchf/query/parse \
    -H 'Content-Type: application/json' -d '{"queries":["accession.regex = '\''x'\''"]}'
  # -> {"data":[{"filter":{"column":"accession","searchExpression":"x","type":"StringSearch"},"type":"success"}], ...}
  ```
  That `StringSearch` (vs `StringEquals`) in the output is a direct confirmation of what `.regex` compiles to.
- **`GET /<organism>/api-docs`** — OpenAPI. (`/sample/openapi.json` does not exist.)
- **`GET /<organism>/llms.txt`** — see the top of this skill.

## Query params that matter

- `dataFormat=json|csv|tsv` (default JSON). TSV is compact for bulk metadata.
- **`limit`** — **there is NO default limit and no cap; omitting it returns everything.** Verified
  2026-07-29 against LAPIS 0.8.0: source is `limit: Int? = null` and SILO gets a `limit` step only
  when it is non-null (`lapis/.../silo/SiloQuery.kt`); no `DEFAULT_LIMIT`/`limit = 100` appears
  anywhere in the LAPIS v2 repo's history (LAPIS v1 was a separate codebase and was **not**
  checked); empirically 162,720/162,720 rows returned with no `limit` from the 9.4M-record
  cov-spectrum open instance, and 62,010/62,010 from PPX dengue.
  **Do not believe the OpenAPI spec here**: the `Limit` schema carries `example: 100` and **no
  `default`** (`.example(100)` in `OpenApiDocs.kt`), which Swagger UI pre-fills into the try-it-out
  form and reads exactly like a default of 100. Setting a high explicit limit is harmless, but
  omitting it is not a truncation risk. Not allowed on `/aggregated` group-by
  ("Offset and limit can only be applied if the output has ordering") — omit it there.
- `offset` — pagination (details/FASTA only).
- **`versionStatus=LATEST_VERSION` + `isRevocation=false`** — Loculus keeps every version; without
  this a revised sequence appears once per version. Almost always what you want for "current
  state". These change counts a lot (cchf: 8731 total vs ~3100 latest/non-revoked).
- `downloadAsFile=true` — sets a Content-Disposition attachment header.
- `orderBy` — **note**: SILO does a full sort, not top-k, so `orderBy=random&limit=10` is slow.
  Omit `orderBy` if you don't need ordering.
- Any metadata field name = a filter (semantics below).

## Filtering: exact, substring, and OR

### Plain params are EXACT, full-value, case-sensitive — and AND together

```bash
geoLocCountry=Turkey     # -> 1934   exact
geoLocCountry=turkey     # -> 0      case-sensitive
```

Multiple params **AND**. An array (`{"geoLocCountry": ["Turkey","Iran"]}`, or a repeated GET param)
**ORs within that one field only**, still exact. `<field>.isNull=true|false` filters nulls.
Date/int/float fields take `From`/`To` suffixes for ranges (`versionFrom`, `sampleReceivedDateTo`).

### `.regex` = substring search

Appending `.regex` to a **string** field gives an RE2 match, **unanchored** (so substring by
default), **case-sensitive**:

```bash
curl -s --get 'https://lapis.pathoplexus.org/cchf/sample/aggregated' \
  --data-urlencode 'geoLocCountry.regex=urk'        # -> 1947  (> 1934 exact: real substring)
```

- The RE2 inline flag **`(?i)` works** — `geoLocCountry.regex=(?i)URK` → 1947, while bare `URK` → 0.
  **Prepend `(?i)` for any human-entered term** (authors, institutions).
- Non-string fields 400 with a clear message. **Check the type in `databaseConfig`, not the name** —
  `sampleCollectionDate` is typed `string` (so `.regex` works), while genuinely `date`-typed fields
  reject it.

### Cross-field OR needs `advancedQuery`

Because plain params AND, ORing across *different* fields requires the `advancedQuery` parameter
(top-level, GET param or POST body key). Grammar supports `|` / `&` / `!` / parens / `>=` `<=`:

```
accession.regex = '(?i)PQ221693' | authors.regex = '(?i)PQ221693' | insdcRawReadsAccession.regex = '(?i)PQ221693'
```

Enabled on Pathoplexus — every organism advertises `features: [{"name":"generalizedAdvancedQuery"}]`.
`advancedQuery` **ANDs with plain params**, so `versionStatus=LATEST_VERSION` still applies.

**Use POST.** GET hits a proxy-level ceiling around ~225 OR clauses (~7.8 KB of encoded query) and
then returns a bare **Tomcat HTML 400** — not LAPIS's JSON error body, so naive JSON parsing
crashes. POST has no practical limit (tested to 10 000 clauses).

### Escaping: doubled backslashes (the real footgun)

The advancedQuery grammar **unescapes one backslash level before RE2 sees the pattern**. So
single-escaping metacharacters is wrong — it either 400s or silently leaves a wildcard:

| Sent | Result |
|---|---|
| `authors.regex = '\(x'` | **400** SILO "Invalid Regular Expression" |
| `authors.regex = '\\(x'` | correct literal `(` |
| `authors.regex = 'Q\.ng'` | backslash stripped — `.` **still a wildcard** |
| `authors.regex = 'Q\\.ng'` | correct literal `.` |

Two layers, different depths: **metacharacters `\\x` (doubled)**, but the string-literal
**quote `\'` (single)** — `authors.regex = 'O\'Toole'` works (611 hits), unescaped 400s.

```js
const esc = s => [...s].map(ch =>
  ch === '\\'                  ? '\\\\\\\\' :
  '.^$|()[]{}*+?'.includes(ch) ? '\\\\' + ch :
  ch === "'"                   ? "\\'"      : ch).join('');
// query: `${field}.regex = '(?i)${esc(term)}'`
```

## Silent-failure checklist

- **An empty `.regex` pattern matches EVERYTHING** (`authors.regex=''` → all 8731 cchf records),
  it does not match nothing. Guard empty input before building a query.
- **One unknown field 400s the WHOLE query.** `accession.regex='X' | bogus.regex='X'` fails
  entirely even though the first clause is valid. LAPIS 0.8.0 also 400s on an unknown field in
  `fields=` (it used to drop it silently). ⇒ Build field lists **per organism** from
  `databaseConfig`; never reuse one list across organisms.
- **Assert row count against `/aggregated`** after any bulk `details` pull, using the *same*
  filters. Not because of a default limit (there is none — see `limit` above), but because a
  truncated download, a wrong filter, or a mis-parsed TSV all fail silently and this one
  cheap check catches all three.
- **Count rows with a real CSV/TSV parser, not `wc -l`.** Fields like `authorAffiliations` and
  `comment` contain embedded newlines inside quoted values, so line-counting over-counts. Parse
  from a stream/StringIO so quoted newlines are honoured, and raise `csv.field_size_limit`.
- **Identical queries are cached server-side** (~2 s → ~0.16 s on repeat). Benchmark with varied
  terms or you're measuring cache hits.
- **Multi-valued fields defeat exact match** — see below.

## Multi-valued fields: the `insdcRawReadsAccession` join

Pathoplexus stores the raw-read run accession(s) a consensus came from in
**`insdcRawReadsAccession`** (singular "Reads" — easy to mistype). It is **comma-joined** when a
consensus came from several runs, and plain filtering is exact-full-value:

```bash
insdcRawReadsAccession=SRR19793480          # -> 0   (stored as "SRR19793480,SRR19793481")
insdcRawReadsAccession.regex=SRR19793480    # -> 1   correct record (mpox PP_000TGTA)
```

Two working strategies:

1. **`.regex` per accession** — fine for a handful of lookups. Beware substring false positives if
   one accession is a prefix of another; anchor with `(^|,)ACC(,|$)` if that matters.
2. **Bulk download + local join** — better for large lists. Pull all records per organism, split
   the field on commas, and join **globally** (run accessions are unique across organisms; keep the
   organism as a QC column). Note **one run can map to several records** (segmented viruses = one
   record per segment; multi-isolate submissions) — decide multi-match semantics explicitly.

Fields worth knowing: `authors`, `authorAffiliations` (submitting institute — the thing INSDC
exposes poorly), `submitter`/`groupName`, `geoLocCountry`/`geoLocAdmin1`, `sampleCollectionDate`,
`hostNameScientific`, `bioprojectAccession`/`biosampleAccession`, `dataUseTerms`, `ncbiSourceDb`
(`GenBank` ⇒ ingested from NCBI; empty ⇒ direct submission). Host demographics (`hostGender`,
`hostAge`, `hostDisease`) are usually EMPTY for GenBank-ingested records.

## Linking back to the website

```
https://pathoplexus.org/seq/<accessionVersion>
```

**No organism in the path** — `/cchf/seq/...` is a 404. Omitting the version (`/seq/PP_000PMPM`)
302-redirects to the latest. Because the organism is absent, the website itself resolves it by
racing every organism's LAPIS, so this fan-out pattern matches its own architecture.

## Where to look next

- **Instance docs**: `https://lapis.pathoplexus.org/<organism>/llms.txt` (start here),
  `/<organism>/api-docs`.
- **SILO filter grammar / Boolean logic**: `GenSpectrum/LAPIS-SILO` →
  `documentation/query_documentation.md` (plus `api.md`, `input_format.md`, `maybe_documentation.md`).
- **LAPIS source**: `GenSpectrum/LAPIS` — advancedQuery grammar at
  `lapis/src/main/antlr/**/AdvancedQuery.g4`; the `.regex` suffix is **not** in the grammar, it's
  handled post-parse in `AdvancedQueryCustomListener.kt`, dispatched in
  `SiloFilterExpressionMapper.kt` (`StringEquals` vs `StringSearch`). Query examples in `lapis-e2e/`.

## POST takes NO query parameters — except `dataFormat`, which leaks through

Verified 2026-08-27 against `lapis.pathoplexus.org` (LAPIS OpenAPI at `/{organism}/api-docs`).
`GET /sample/details` declares 14 query parameters (`limit`, `offset`, `fields`, `orderBy`,
`dataFormat`, ...). `POST /sample/details` declares **only the `X-Request-ID` header** plus a
`requestBody`; every query option lives in the body schema (435 properties, including `limit`,
`offset`, `fields`, `orderBy`, `dataFormat`).

So on a POST, query-string options are **not** part of the contract and are dropped:

    # WRONG - returns the ENTIRE dataset, all 131 fields
    curl -X POST '.../sample/details?limit=1&fields=accession&dataFormat=TSV' -d '{}'
      -> 17 575 lines, 131 columns

    # RIGHT - options in the body
    curl -X POST '.../sample/details' -d '{"limit":1,"fields":["accession"],"dataFormat":"TSV"}'
      -> 2 lines, 1 column

**The trap is that `dataFormat` IS honoured from the query string on POST** even though it is not a
declared POST parameter, while `limit` and `fields` are silently ignored. So a request like
`POST ...?limit=1&dataFormat=TSV` with body `{}` hands back TSV exactly as asked — making it look
like the query string was read — and, because there is **no default limit** (see `limit` above),
quietly returns every record. An 18 MB response to a `limit=1` request is the giveaway.

This is distinct from the misleading-OpenAPI-`limit`-example trap documented above; do not conflate
them. No upstream issue exists for the `dataFormat` inconsistency as of 2026-08-27 (searched
GenSpectrum/LAPIS).

Cheap self-check whenever a POST returns more than expected: `wc -l` the response, or assert the
row count matches what `/sample/aggregated` reports for the same filter.

**Is dropping query params on POST a spec violation? No — don't report it as one.** RFC 9110 §9.3.3
says POST "requests that the target resource process the representation enclosed in the request
according to the resource's own specific semantics", so what a POST does with its query string is
the resource's business; there is no MUST to honour or reject it. OpenAPI 3.1 says only that
`parameters` is "a list of parameters that are applicable for this operation" and MUST NOT contain
duplicates — it has no `additionalParameters: false` and says nothing about undeclared ones. And
ignoring unrecognised query parameters is the normal convention (the GitHub API returns 200 for a
bogus query param), because proxies and analytics append them. The mechanism is just the Spring
default: a handler binding `@RequestBody` does not bind query parameters and does not error (LAPIS
is Spring Boot — Actuator endpoints appear in its api-docs). So the only defensible complaint is
that the OpenAPI description declares *no* query params for POST while `dataFormat` and
`compression` do work — i.e. a documentation-accuracy bug, not a protocol or correctness bug.

## `versionStatus` partitions rows — use an allowlist, never a subtraction (verified 2026-09-11)

`versionStatus` is a property of a **version**, not an accession, and its three values
(`LATEST_VERSION`, `REVISED`, `REVOKED`) partition every released row — computed in the Loculus
backend by `ReleasedDataModel.computeVersionStatus` (`SubmissionTypes.kt:430-434`). Measured on
Pathoplexus cchf with `version=1`: 429 + 2680 + 121 = 3230, exactly the unfiltered count, no nulls.

Two consequences worth not re-deriving:

- **"All except X" is one query, not two.** `{"version":1,"versionStatus":["REVISED","LATEST_VERSION"]}`
  returns 3109, identical to `{"version":1}` minus `{"version":1,"versionStatus":"REVOKED"}`
  (3230 − 121). Exactly equal, by the partition. `advancedQuery: "!(versionStatus='REVOKED')"` also
  gives 3109 but needs the per-instance `generalizedAdvancedQuery` feature flag, so prefer the array
  allowlist. The loculus website carried the two-query subtraction for two years because the field
  was read as per-accession ("version 1 AND revoked … will be 0?") — it isn't.
- **`version: 1` is the idiom for "one row per accession, dated by first release."** Version 1 is
  always present in released data (a revision requires the latest version to be released first), so
  filtering `version=1` counts accessions rather than versions, with the date fields carrying that
  accession's first release.

**The revoked-then-revised ladder** (live-verified 2026-09-11, west-nile `PP_003RSKH`/`PP_003RSLF`,
cchf `PP_000QFTH`): every version *below* the revocation is `REVOKED`, the revocation row itself
becomes `REVISED` once a later revision supersedes it, and the newest version is `LATEST_VERSION`.
So a three-version accession reads v1 `REVOKED`, v2 `REVISED` (`isRevocation=true`), v3
`LATEST_VERSION` — **not** "revoked, revoked, latest" and **not** "revised, revised, latest". A row
with `isRevocation=true` *and* `REVOKED` needs two revocations and does not occur on Pathoplexus
today (0 rows). Find these cases with `{"isRevocation":"true","versionStatus":"REVISED"}`.
Consequence: **v1 stays `REVOKED` forever even when the accession is live again**, so any
count over `version=1` that excludes `REVOKED` undercounts revoked-then-revised sequences.

**What this still cannot express:** a predicate on one version conjoined with a predicate on a
*different* version of the same accession — e.g. "v1 was released in this window AND the accession's
latest version is not a revocation". There is no cross-version join, so a revoked-then-revised
accession's v1 stays `REVOKED` forever and any window count over v1 undercounts it. Fixing that
genuinely needs an accession list as an intermediate step; do not go looking for a filter that does
it.

## Empty vs broken: 200-with-0 vs 503 (verified 2026-09-11, SILO 0.11.0 / LAPIS 0.8.0)

A legitimately **empty** organism answers **200** with a real `lapis-data-version` and
`{"data":[{"count":0}]}` — measured on `main.loculus.org` for `not-aligned-organism`,
`dummy-organism-with-files` and `dummy-organism`, alongside non-zero counts for `cchf`/`west-nile`
through the same probe. So `count: 0` is a real, reachable state and must not be treated as a
failure.

A SILO with **no data loaded** answers **503** — on `/query` and `/lineageDefinition` as well as
`/info`, because every data endpoint goes through `getActiveDatabase()` — with
`"Database not initialized yet."` and, if configured, `Retry-After`. LAPIS relays that as its own 503
with a ProblemDetail body; an unreachable SILO gives the same shape without `Retry-After`. So:
**non-200 means broken, 200 means the count is real.** Don't infer more than that from the status
code alone.

One trap when consuming this from a client:

- **A LAPIS 503 has a parseable ProblemDetail body; an ingress/proxy 503 does not.** Parse success is
  the discriminator between "LAPIS says SILO is unavailable" and "this pod is not in the ingress" —
  the two are indistinguishable by status code, and conflating them is how a "database initializing"
  message ends up shown for an evicted pod.

Not exposed by LAPIS: SILO's `/info` carries `sequence_count`, but LAPIS's `SiloInfo` keeps only
`version`, so there is no cheap "is there data?" call through LAPIS.
