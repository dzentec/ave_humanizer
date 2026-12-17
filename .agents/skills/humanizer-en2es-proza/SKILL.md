---
name: humanizer-en2es-proza
description: |
  Translate and humanize an English Markdown article into tight Spanish prose
  (tight ~32 proza preset without bullet-list templates), verified via humanizar-es
  checks and saved to output/<name>.es.md.
argument-hint: '<path/to/source.md or output/name.en.md>'
---

# Humanizer EN → ES — Proza (`tight` ~32 preset)

Produce tight, natural Spanish prose (`output/<name>.es.md`) without bullet-list templates, preserving all facts, numbers, code, and exact links.

## References

- Engine root (`<ENGINE_ROOT>`): use `.` if `repos/humanizar-es` exists in the current workspace; otherwise `D:\Tasks\My\Humanizer`.
- English proza preset: `<ENGINE_ROOT>/.agents/skills/humanizer-en-proza/SKILL.md`
- Spanish humanizer & deterministic checks: `<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py` and `<ENGINE_ROOT>/repos/humanizar-es/scripts/join.py`
- Brand context: `<ENGINE_ROOT>/humanizer-context.md`
- Pipeline media/frontmatter reference: `<ENGINE_ROOT>/.agents/skills/article-translate/SKILL.md`

## Steps

1. Read the input file in full from disk (if `<source>` is inside `D:\Tasks\My\Avesom\ave_web\src\content\blog\`, read it directly and set target outputs to `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>-es.md` and `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\`; otherwise write to `output/<name>.es.md`). You may also pass a published URL per Step 1 of `article-translate`. Determine `<name>` (filename or URL slug without extension, stripping trailing `.en` if present).
   - **If the input is already `output/<name>.en.md` (or a finalized published EN article from `ave_web/src/content/blog/`):** use it directly as the English source without re-rewriting English.
   - **If the input is a raw draft (for example `input/<name>.md`):** first run `<ENGINE_ROOT>/.agents/skills/humanizer-en-proza/SKILL.md` to generate and fact-check `output/<name>.en.md`, then translate `output/<name>.en.md`.
2. Translate `output/<name>.en.md` into tight Spanish prose with a reflection pass:
   - Keep consistent `usted` address for B2B (unless informal `tú` is explicitly requested).
   - Follow the `proza` (`tight`) preset: fold advice into asymmetric prose (mix 4–7 word lines with 20–30 word explanations), cut textbook summary paragraphs, duplicate metaphors, rhetorical hooks, and formulaic `P.S.` endings.
   - Zero em dashes (`—`), proper Spanish punctuation (`«…»` or `"…"` matching target, `¿…?` / `¡…!` where natural), sentence-case headings, exact code/placeholders/links/UTMs, and all facts/numbers.
   - Eliminate Spanish AI clichés (*en el mundo actual, cabe destacar, es fundamental, marcar un antes y un después, profundizar, fomentar, subrayar, un sinfín de, holístico, disruptivo*) and English syntax calques.
   - If Astro YAML frontmatter is present, follow the `ave_web/src/content/config.ts` schema rules in Pass 3 of `article-translate` (`lang: "es"`, `title`/`seoTitle` ≤ 120, `description`/`seoDescription` ≤ 300, `quickAnswer` 40–600, `faq` `question` ≤ 200 / `answer` ≤ 800).
3. Save the draft to `<target_es_md>` and run `humanizar-es` deterministic checks:
   - Check extracted concepts, numbers, and quotes:
     ```bash
     python "<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py" "<target_es_md>" --list
     ```
   - After any polish edits (keeping a pre-edit draft copy if comparing), verify fidelity, Spanish accents (`á/é/í/ó/ú/ñ`), and zero accidental English code-switching:
     ```bash
     python "<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py" "<draft_es_md>" "<target_es_md>"
     ```
   - Check Claim-Lock against `output/<name>.en.md` (every number, currency, percentage, timeframe, code block, and URL intact).
4. If the article has attached images (in YAML frontmatter, co-located in the article folder, inline `![alt](...)` / `<img />` / `<Image />`, passed alongside the `.md`, or from a URL) or `{TABLE_IMAGE_PROMPT: ...}`, localize them following **Pass 5** in `<ENGINE_ROOT>/.agents/skills/article-translate/SKILL.md` (preserving the exact source raster format `avif`/`webp`/`png`/`jpg`, keeping translated labels within **85–110% of the English character count**, and running Visual QA via `read_file`).
5. Write the final Spanish text to `output/<name>.es.md` (or `ave_web` target path) with updated localized image paths/alt text.
6. Report clickable links to `output/<name>.es.md` (and `output/<name>.en.md` or `output/assets/*` if generated), the `check.py` summary, and number of sections reviewed.
