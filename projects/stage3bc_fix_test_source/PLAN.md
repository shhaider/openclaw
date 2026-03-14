# PLAN

## Path Plan — Public Source Fetch

### Chosen Source: PubMed eUtils API
- No auth required
- No IP restrictions
- Stable public API, NCBI-maintained
- Returns structured JSON

### Lane Decision Tree for This Source
```
URL type: academic/pubmed
→ Try: direct HTTP GET to eutils.ncbi.nlm.nih.gov
  → Success? → extract result count + IDs → write provenance
  → Fail?    → try OpenAlex (also public) → try Crossref → fail gracefully
```

### Optimal Path (confirmed working)
1. `curl https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&term=<query>&retmax=10&retmode=json`
2. Parse JSON → extract `esearchresult.idlist`
3. Fetch abstracts: `esummary.fcgi?db=pubmed&id=<ids>&retmode=json`
4. Write raw + normalized artifacts

### For YouTube/Paywalled Sources (contrast)
- Cloud IP blocked → requires cookie file or pinchtab headed browser
- See: /home/claw/clawd/output/skill-research-engine/SKILL.md

## Milestones
- [x] M1: Identify reachable public source
- [x] M2: Fetch and verify response
- [x] M3: Write provenance artifact

## Verification Commands
- VERIFY_CMD: `python3 -c "import json; d=json.load(open('verification/raw/pubmed_search.json')); assert int(d['esearchresult']['count']) > 0"`

## Rollback Commands
- ROLLBACK_CMD: `rm -rf /home/claw/clawd/projects/stage3bc_fix_test_source/verification/raw/pubmed_search.json /home/claw/clawd/projects/stage3bc_fix_test_source/verification/provenance.json`
