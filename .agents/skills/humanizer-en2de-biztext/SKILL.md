---
name: humanizer-en2de-biztext
description: |
  Translate and humanize an English Markdown business/newsletter article into German
  (scannable ~42 biztext preset with clean bullets), audited via humanizer-de and saved
  to output/<name>.de.md.
argument-hint: '<path/to/source.md or output/name.en.md>'
---

# Humanizer EN → DE — BizText (`scannable` ~42 preset)

Produce a natural, scannable German business/newsletter version (`output/<name>.de.md`) preserving clean bullet lists, all facts, numbers, code, and exact links.

## References

- Engine root (`<ENGINE_ROOT>`): use `.` if `repos/humanizer-de` exists in the current workspace; otherwise `D:\Tasks\My\Humanizer`.
- English biztext preset: `<ENGINE_ROOT>/.agents/skills/humanizer-en-biztext/SKILL.md`
- German humanizer & audit script: `<ENGINE_ROOT>/repos/humanizer-de/SKILL.md` and `<ENGINE_ROOT>/repos/humanizer-de/scripts/humanizer_audit.py`
- Brand context: `<ENGINE_ROOT>/humanizer-context.md`
- Pipeline media/frontmatter reference: `<ENGINE_ROOT>/.agents/skills/article-translate/SKILL.md`

## Steps

1. Read the input file in full from disk (if `<source>` is inside `D:\Tasks\My\Avesom\ave_web\src\content\blog\`, read it directly and set target outputs to `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>-de.md` and `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\`; otherwise write to `output/<name>.de.md`). You may also pass a published URL per Step 1 of `article-translate`. Determine `<name>` (filename or URL slug without extension, stripping trailing `.en` if present).
   - **If the input is already `output/<name>.en.md` (or a finalized published EN article from `ave_web/src/content/blog/`):** use it directly as the English source without re-rewriting English.
   - **If the input is a raw draft (for example `input/<name>.md`):** first run `<ENGINE_ROOT>/.agents/skills/humanizer-en-biztext/SKILL.md` to generate and fact-check `output/<name>.en.md`, then translate `output/<name>.en.md`.
2. Translate `output/<name>.en.md` into German with a reflection pass:
   - Keep consistent `Sie` address (unless informal `du` is explicitly requested).
   - Preserve the `biztext` structure: clean scannable bullets without `**Bold:**` label prefixes, varied item lengths, zero em dashes (`—`), German quotes (`„…“`), exact code/placeholders/links/UTMs, and all facts/numbers.
   - If Astro YAML frontmatter is present, follow the `ave_web/src/content/config.ts` schema rules in Pass 3 of `article-translate` (`lang: "de"`, `title`/`seoTitle` ≤ 120, `description`/`seoDescription` ≤ 300, `quickAnswer` 40–600, `faq` `question` ≤ 200 / `answer` ≤ 800).
   - Vary German sentence openings (Vorfeld) and avoid English syntax calques.
3. Read `<ENGINE_ROOT>/repos/humanizer-de/SKILL.md`, write the draft to the target `.de.md` file, and run the audit:
   ```bash
   python "<ENGINE_ROOT>/repos/humanizer-de/scripts/humanizer_audit.py" --file "<target_de_md>" --mode locker --format json --no-profile
   ```
   (Use `--mode sachlich` for formal B2B technical guides.)
   Fix any reported clusters (such as `subject_initial_cluster` or German AI clichés) while keeping Claim-Lock on all numbers and links, then re-run `humanizer_audit.py` once after the final edit.
4. If the article has attached images (in YAML frontmatter, co-located in the article folder, inline `![alt](...)` / `<img />` / `<Image />`, passed alongside the `.md`, or from a URL) or `{TABLE_IMAGE_PROMPT: ...}`, localize them following **Pass 5** in `<ENGINE_ROOT>/.agents/skills/article-translate/SKILL.md`, keeping translated labels within **85–110% of the English character count** to avoid text overlap and running Visual QA via `read_file` on any generated image.
5. Write the final German text to `output/<name>.de.md` (with updated localized image paths/alt text if media was localized).
6. Report clickable links to `output/<name>.de.md` (and `output/<name>.en.md` or `output/assets/*` if generated), the `humanizer_audit.py` summary, and number of sections reviewed.
