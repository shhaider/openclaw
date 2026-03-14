# variant-system — STATE

**status: DONE**
**commit: d7d3fd49c**
**branch: softspot-2-quotes**
**date: 2026-03-14**

## What was built

Implemented a variant system for the SoftSpot content pipeline that allows
re-running the pipeline on the same source material with different form/voice
configurations, enabling A/B testing of editorial approaches without repeating
research.

### Files changed

| File | Action |
|------|--------|
| `skills/newsroom/content_v2/variant_system.js` | Created — core variant system module |
| `skills/newsroom/content_v2/manifest.js` | Modified — added `variant_id: 'default'` to manifest schema |
| `tests/unit/variant_system.test.js` | Created — 17 unit tests, all passing |

### Requirements fulfilled

1. ✅ `variant_id` field added to pipeline state (default: `"default"`)
2. ✅ `runVariant(variantConfig)` function in `variant_system.js`:
   - Takes `variant_id` + override params (`form_type`, `tone_sliders`, `worldview_pack`)
   - Copies research/source_ledger from original run via `copyResearchArtifacts()`
   - Re-runs from `draft` phase onward with new params
3. ✅ Variant outputs stored in `outputs/<article_id>/<variant_id>/`
4. ✅ Tests in `tests/unit/variant_system.test.js` — 17 tests, all passing
5. ✅ Committed to `softspot-2-quotes` with message:
   `"feat: variant-system - re-run pipeline on same source with different forms"`

### Test results

```
Tests: 17 passed, 17 total
Time: 0.432s
```
