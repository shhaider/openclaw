# SOURCE DOSSIER

## Task / Query
Find one public source reachable from this server without auth or browser. Verify fetch and save provenance.

## Source Plan
- primary_source: PubMed eUtils API (NCBI)
- fallback_sources: OpenAlex API, Crossref API, Wikipedia API

## Connectors Attempted
| connector | status | auth_class | notes |
|---|---|---|---|
| NASA RSS | FAIL | none | empty response (feed may have moved) |
| PubMed eUtils | SUCCESS | none | 44,078 results for "long covid", 3 sample IDs returned |

## Provenance
- artifact_path: verification/raw/pubmed_search.json
- fetched_at: 2026-03-09T14:09:49Z
- source_url: https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&term=long+covid&retmax=3&retmode=json
- method: direct HTTP GET, no auth

## Reliability Notes
- confidence: high
- known_gaps: unauthenticated rate limit is 3 req/sec; add NCBI_API_KEY env var for 10 req/sec
