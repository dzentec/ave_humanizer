---
name: humanizer-en2fr-biztext
description: |
  Translate and humanize an English Markdown business/newsletter article into French
  (scannable ~42 biztext preset with clean bullets), polished via humanizer-fr and saved
  to output/<name>.fr.md.
argument-hint: '<path/to/source.md or output/name.en.md>'
---

# Humanizer EN → FR — BizText (`scannable` ~42 preset)

Produce a natural, scannable French business/newsletter version (`output/<name>.fr.md`) preserving clean bullet lists, all facts, numbers, code, and exact links.

## References

- Engine root (`<ENGINE_ROOT>`): use `.` if `repos/humanizer-fr` exists in the current workspace; otherwise `D:\Tasks\My\Humanizer`.
- English biztext preset: `<ENGINE_ROOT>/.agents/skills/humanizer-en-biztext/SKILL.md`
- French humanizer rules: `<ENGINE_ROOT>/repos/humanizer-fr/SKILL.md`
- Brand context: `<ENGINE_ROOT>/humanizer-context.md`
- Pipeline media/frontmatter reference: `<ENGINE_ROOT>/.agents/skills/article-translate/SKILL.md`

## Steps

1. Read the input file in full from disk (if `<source>` is inside `D:\Tasks\My\Avesom\ave_web\src\content\blog\`, read it directly and set target outputs to `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>-fr.md` and `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\`; otherwise write to `output/<name>.fr.md`). You may also pass a published URL per Step 1 of `article-translate`. Determine `<name>` (filename or URL slug without extension, stripping trailing `.en` if present).
   - **If the input is already `output/<name>.en.md` (or a finalized published EN article from `ave_web/src/content/blog/`):** use it directly as the English source without re-rewriting English.
   - **If the input is a raw draft (for example `input/<name>.md`):** first run `<ENGINE_ROOT>/.agents/skills/humanizer-en-biztext/SKILL.md` to generate and fact-check `output/<name>.en.md`, then translate `output/<name>.en.md`.
2. Translate `output/<name>.en.md` into French with a reflection pass:
   - Keep consistent `vous` address (unless informal `tu` is explicitly requested).
   - Preserve the `biztext` structure: clean scannable bullets without `**Bold:**` label prefixes, varied item lengths, zero em dashes (`—`), exact code/placeholders/links/UTMs, and all facts/numbers.
   - If Astro YAML frontmatter is present, follow the `ave_web/src/content/config.ts` schema rules in Pass 3 of `article-translate` (`lang: "fr"`, `title`/`seoTitle` ≤ 120, `description`/`seoDescription` ≤ 300, `quickAnswer` 40–600, `faq` `question` ≤ 200 / `answer` ≤ 800).
   - Eliminate English word-order calques and anglicisms (*adresser*, *supporter*, *digital* → *numérique*, *faire du sens*, etc.).
3. Read and apply `<ENGINE_ROOT>/repos/humanizer-fr/SKILL.md` to polish the French text:
   - Sentence-case headings, French guillemets `« … »`, proper spacing before `:`, `;`, `?`, `!`, no decorative bolding or excessive connectors (*en effet*, *par ailleurs*, *de plus*, *ainsi*).
4. If the article has attached images (in YAML frontmatter, co-located in the article folder, inline `![alt](...)` / `<img />` / `<Image />`, passed alongside the `.md`, or from a URL) or `{TABLE_IMAGE_PROMPT: ...}`, localize them following **Pass 5** in `<ENGINE_ROOT>/.agents/skills/article-translate/SKILL.md`, keeping translated labels within **85–110% of the English character count** to avoid text overlap and running Visual QA via `read_file` on any generated image.
5. Write the final French text to `output/<name>.fr.md` (with updated localized image paths/alt text, if media was localized).
6. Report clickable links to `output/<name>.fr.md` (and `output/<name>.en.md` or `output/assets/*` if generated) plus the number of sections reviewed.
