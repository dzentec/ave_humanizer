---
name: humanizer-en-proza
description: |
  Humanize raw English Markdown into tight, asymmetric prose (tight ~32 preset without
  bullet-list templates, zero em dashes, strict fact check) and save to output/<name>.en.md.
argument-hint: '<path/to/source.md>'
---

# Humanizer EN — Proza (`tight` ~32 preset)

Humanize an English Markdown article into tight, natural prose for blogs, essays, and SEO pages, removing LLM structural symmetry and verifying 100% fact retention.

## References

- Engine root (`<ENGINE_ROOT>`): use `.` if `repos/humanizer-skill` exists in the current workspace; otherwise `D:\Tasks\My\Humanizer`.
- Brand voice & `tight` / `proza` rules: `<ENGINE_ROOT>/humanizer-context.md`
- Pattern catalog & craft (`--mode rewrite --voice professional`): `<ENGINE_ROOT>/repos/humanizer-skill/skills/humanizer/SKILL.md`
- Deterministic check CLI: `<ENGINE_ROOT>/repos/humanizer-skill/cli/index.js`

## Steps

1. Read `<source.md>` and `<ENGINE_ROOT>/humanizer-context.md` in full from disk. Derive `<name>` from the input filename without extension (strip trailing `.en` if present).
2. Read `<ENGINE_ROOT>/repos/humanizer-skill/skills/humanizer/SKILL.md` and rewrite the prose using `--mode rewrite --voice professional` with **Preset 1 (`tight` / `proza`)** from `humanizer-context.md`:
   - Open directly inside the incident or real dollar contradiction; cut cinematic pauses, duplicate metaphors, textbook 3-benefit blocks, rhetorical hooks (`Ask yourself:`), `Key takeaways:` lists, and formulaic `P.S.` wrappers.
   - Fold practical thresholds into asymmetric prose, mixing short 4–7 word lines with longer 20–30 word explanations.
   - Zero em dashes (`—`). Sentence-case headings.
   - Preserve every fact, number, currency, date, quote, inline code, code block, placeholder, and full URL/UTM parameter.
3. Write the result to `output/<name>.en.md` (leave the original `<source.md>` untouched).
4. Run deterministic verification:
   ```bash
   node "<ENGINE_ROOT>/repos/humanizer-skill/cli/index.js" compare --before "<source.md>" --after "output/<name>.en.md" --check-facts
   ```
   If `--check-facts` flags any dropped fact, number, or URL, restore it in `output/<name>.en.md` and re-run `compare --check-facts`.
5. Report the link to `output/<name>.en.md`, the CLI score/metrics, `--check-facts` status, and number of sections reviewed.
