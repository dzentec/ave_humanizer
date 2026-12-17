---
name: humanizer-en-biztext
description: |
  Humanize raw English Markdown into structured business/newsletter prose (scannable ~42
  preset with clean bullets, no bold-label prefixes, zero em dashes, strict fact check)
  and save the result to output/<name>.en.md.
argument-hint: '<path/to/source.md>'
---

# Humanizer EN — BizText (`scannable` ~42 preset)

Humanize an English Markdown article for business newsletters, practical guides, and structured B2B posts while keeping clean scannable bullets and verifying 100% fact retention.

## References

- Engine root (`<ENGINE_ROOT>`): use `.` if `repos/humanizer-skill` exists in the current workspace; otherwise `D:\Tasks\My\Humanizer`.
- Brand voice & `scannable` / `biztext` rules: `<ENGINE_ROOT>/humanizer-context.md`
- Pattern catalog & craft (`--mode rewrite --voice professional`): `<ENGINE_ROOT>/repos/humanizer-skill/skills/humanizer/SKILL.md`
- Deterministic check CLI: `<ENGINE_ROOT>/repos/humanizer-skill/cli/index.js`

## Steps

1. Read `<source.md>` and `<ENGINE_ROOT>/humanizer-context.md` in full from disk. Derive `<name>` from the input filename without extension (strip trailing `.en` if present).
2. Read `<ENGINE_ROOT>/repos/humanizer-skill/skills/humanizer/SKILL.md` and rewrite the prose using `--mode rewrite --voice professional` with **Preset 2 (`scannable` / `biztext`)** from `humanizer-context.md`:
   - Restructure weak LLM framing (cut duplicate metaphors, textbook 3-benefit summary blocks, `Ask yourself:` hooks, `Key takeaways:` headers, and fake-casual filler).
   - Keep **clean bullet lists** for scannability without `**Bold Label:**` prefixes and with varied item length/structure.
   - Zero em dashes (`—`). Sentence-case headings.
   - Preserve every fact, number, currency, date, quote, inline code, code block, placeholder, and full URL/UTM parameter.
3. Write the result to `output/<name>.en.md` (leave the original `<source.md>` untouched).
4. Run deterministic verification:
   ```bash
   node "<ENGINE_ROOT>/repos/humanizer-skill/cli/index.js" compare --before "<source.md>" --after "output/<name>.en.md" --check-facts
   ```
   If `--check-facts` flags any dropped fact, number, or URL, restore it in `output/<name>.en.md` and re-run `compare --check-facts`.
5. Report the link to `output/<name>.en.md`, the CLI score/metrics, `--check-facts` status, and number of sections reviewed.
