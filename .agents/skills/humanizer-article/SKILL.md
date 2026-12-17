---
name: humanizer-article
description: |
  End-to-end Markdown article pipeline: humanize English source prose using selectable
  structural presets (tight ~32 for blog/SEO or scannable ~45 with bullets for newsletters),
  verify facts and metrics with Aboudjem CLI, translate and polish into selected target
  languages (-de, -fr, -es; defaults to all three) using humanizer-de, humanizer-fr,
  and humanizar-es, and localize article graphics in their exact source formats.
argument-hint: '<path/to/file.md or URL> [--preset tight|scannable] [-de] [-fr] [-es]'
---

# Humanizer Article Pipeline (EN → Humanized EN → DE / FR / ES)

Use this skill when the user wants to run the end-to-end localization pipeline on an English Markdown article (`<source>.md` or published URL) to produce publication-ready English and selected target-language versions (`-de`, `-fr`, `-es`) without losing facts, formatting, links, or visual layouts.

## Arguments & language flags

- **Target languages (`-de`, `-fr`, `-es`):**
  - If one or more flags are passed (for example `-de -fr` or `-es`), run **only** those target languages (prose, frontmatter, audits, and Pass 5 graphics).
  - If no language flag is passed, default to **all three** (`de`, `fr`, `es`).
- **Preset (`--preset tight|scannable`):**
  - `tight` (~32): blog posts and SEO essays (asymmetric prose, no bullet-list templates).
  - `scannable` (~45, default for newsletters/guides): keeps clean bullet lists without `**Bold Label:**` prefixes or `Key takeaways:`.

## Workspace layout

- **Engine root (`<ENGINE_ROOT>`):** use `.` if `repos/humanizer-skill` exists in the current workspace; otherwise use `D:\Tasks\My\Humanizer`.
- Primary English humanizer (`Aboudjem/humanizer-skill`, `--mode rewrite --voice professional` + `humanizer-context.md`): `<ENGINE_ROOT>/repos/humanizer-skill/skills/humanizer/SKILL.md` and `<ENGINE_ROOT>/humanizer-context.md`
- Secondary English reference (`blader/humanizer` v5.0.0): `<ENGINE_ROOT>/repos/humanizer/SKILL.md`
- Deterministic metrics & fact check CLI: `<ENGINE_ROOT>/repos/humanizer-skill/cli/index.js`
- German humanizer & audit script: `<ENGINE_ROOT>/repos/humanizer-de/SKILL.md` and `<ENGINE_ROOT>/repos/humanizer-de/scripts/humanizer_audit.py`
- French humanizer: `<ENGINE_ROOT>/repos/humanizer-fr/SKILL.md`
- Spanish humanizer & fidelity checks: `<ENGINE_ROOT>/repos/humanizar-es/SKILL.md` and `<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py`
- Astro site repo (read & write target when localizing `ave_web` blog posts): `D:\Tasks\My\Avesom\ave_web\` (`src/content/blog/<slug>.md` and `src/assets/blog/<slug>/`)
- Default outputs for drafts or external URLs: `<current_workspace>/output/<name>.en.md`, `output/<name>.{de,fr,es}.md`, and localized visuals under `output/assets/blog/<slug>/` (never overwrite raw drafts in `input/` unless asked).
- Direct site outputs when `<source>` is inside `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>.md`: write `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>-{de,fr,es}.md` and localized visuals to `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\` unless the user explicitly asks to stage outputs in `output/` instead.

## Pipeline steps

1. **Read the source article and `humanizer-context.md` in full.**
   - **If `<source>` is a file path or blog slug (e.g., `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>.md` or `art_22_161226_1000`):** read it completely from disk. Note any relative image paths like `../../assets/blog/<slug>/img001.webp` so Pass 5 resolves them against `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\`.
   - **If `<source>` is a published article URL (e.g., `https://web.avesom.com/blog/.../`):** fetch the page HTML, extract only the article title, body prose, hero banner (`article-hero-image`), and inline body images inside `<article>` (skip site header/footer logos such as `logo-img` and related-article thumbnails such as `card-image`), and save the extracted English Markdown to `output/<slug>.en.md` (using it directly without re-rewriting finalized published English).
   - Read `<ENGINE_ROOT>/humanizer-context.md` in full. Note the genre, preset (`tight` or `scannable`), selected target languages (`-de`, `-fr`, `-es`), target output directory (`ave_web` vs `output/`), and target register (`Sie`/`du` for DE, `vous`/`tu` for FR, `usted`/`tú` for ES; default to formal B2B `Sie`, `vous`, `usted` unless asked otherwise).

2. **Pass 1 — Humanize English (skip if source is already finalized `output/<name>.en.md`, `ave_web` published EN, or live URL).**
   Apply `<ENGINE_ROOT>/repos/humanizer-skill/skills/humanizer/SKILL.md` (`--mode rewrite --voice professional`) and the chosen preset in `<ENGINE_ROOT>/humanizer-context.md` to produce `output/<name>.en.md`.
   - Preserve all facts, numbers, currencies, dates, quotes, inline code, code blocks, YAML frontmatter, placeholders (such as `{TABLE_IMAGE_PROMPT: ...}`), and exact URLs/UTM query strings.
   - Never inject fake-casual filler banned in `humanizer-context.md` and never invent facts not in the source.

3. **Pass 2 — Deterministic check (`humanizer-skill` CLI, when EN was rewritten).**
   Run the local CLI to verify that the English rewrite keeps high lexical diversity / healthy metrics and drops zero facts:
   ```bash
   node "<ENGINE_ROOT>/repos/humanizer-skill/cli/index.js" compare --before "<source.md>" --after "output/<name>.en.md" --check-facts
   ```
   - If `--check-facts` exits non-zero or flags a dropped number, date, or URL, restore the missing fact in `output/<name>.en.md` and re-run `compare --check-facts`.

4. **Pass 3 — Translate EN → selected target languages (`-de`, `-fr`, `-es`, with reflection).**
   For each selected target language, translate `output/<name>.en.md` (or the finalized published source) in two mental steps before writing:
   - **Draft translation (prose + Astro YAML frontmatter):**
     - Translate body prose accurately while keeping Markdown headings (sentence case), bullet structure (in `scannable` preset), tables, inline code, code blocks, placeholders, zero em dashes (`—`), and link URLs unchanged. Keep brand names, product names, and technical acronyms (`TCO`, `WCAG`, `CMS`, `SaaS`, `API`, `UTM`, etc.) intact.
     - If Astro YAML frontmatter is present: set `lang: "de"` / `"fr"` / `"es"`, translate `title`, `seoTitle`, `description`, `seoDescription`, `coverAlt`, `quickAnswer`, and `faq` (`question`/`answer`), keep dates/enums/flags (`publishedAt`, `updatedAt`, `author`, `platform`, `draft`, `readingTimeMin`) unchanged, and verify **every Zod schema length limit** from `ave_web/src/content/config.ts`:
       - `title` ≤ 120 chars, `seoTitle` ≤ 120 chars
       - `description` ≤ 300 chars, `seoDescription` ≤ 300 chars
       - `quickAnswer`: 40–600 chars
       - `faq`: 3–4 items, `question` 5–200 chars, `answer` 20–800 chars
   - **Native reflection:** Review the draft as a native German/French/Spanish technical editor. Fix English word-order calques, literal idioms, and stiff passive constructions so the text reads naturally in the target language.

5. **Pass 4a — Polish German (`humanizer-de`, when `-de` is selected).**
   Read `<ENGINE_ROOT>/repos/humanizer-de/SKILL.md` and audit the `.de.md` file using the local linter:
   ```bash
   python "<ENGINE_ROOT>/repos/humanizer-de/scripts/humanizer_audit.py" --file "<target_de_md>" --mode sachlich --format json --no-profile
   ```
   (Use `--mode locker` for casual newsletters or `biztext` guides.)
   Fix genuine AI-pattern clusters, high `subject_initial_ratio` (Vorfeld variation), calques, and dash-connectors while preserving all facts, numbers, links, and proper German capitalization and quotation marks (`„…“`). Re-run `humanizer_audit.py` once after the final edit.

6. **Pass 4b — Polish French (`humanizer-fr`, when `-fr` is selected).**
   Read `<ENGINE_ROOT>/repos/humanizer-fr/SKILL.md` and review the `.fr.md` file against its French AI patterns (calques, excessive connectors, *pas X mais Y*, *au cœur de*, inflated claims, bold-label lists, and French typography: `« … »`, non-breaking/thin spacing before `:`, `;`, `?`, `!`, sentence-case headings). Preserve all facts, numbers, code, and links.

7. **Pass 4c — Polish Spanish (`humanizar-es`, when `-es` is selected).**
   Eliminate Spanish AI clichés (*en el mundo actual, cabe destacar, es fundamental, marcar un antes y un después, profundizar, fomentar, subrayar, un sinfín de, holístico, disruptivo*), English syntax calques, and uniform sentence lengths. Run `humanizar-es` deterministic checks:
   ```bash
   python "<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py" "<target_es_md>" --list
   ```
   And after final polish edits (comparing against pre-polish Spanish draft if modified):
   ```bash
   python "<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py" "<draft_es_md>" "<target_es_md>"
   ```

8. **Pass 5 — Localize graphics, banners, and image prompts (only if present, for selected languages).**
   Collect all article visuals across every way `ave_web` or external pages attach them:
   - **YAML frontmatter `coverImage`** (`../../assets/blog/<slug>/img001.webp`, resolved read-only under `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\`)
   - **Co-located or attached asset files** in `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\` or next to the `.md` file
   - **Inline Markdown / MDX / HTML image refs** (`![alt](../../assets/blog/<slug>/img002.webp)`, `<img src="...">`, Astro `<Image src={...} />`)
   - **Remote article images from a published URL** (from `<article>` / `article-hero-image` when fetching a live URL — always skip site logos like `logo-img`, tracking pixels, and related-post thumbnails like `card-image`)
   - **`{TABLE_IMAGE_PROMPT: ...}` placeholders**
   If none exist, skip this step.
   - **Download remote visuals first (only when input is a URL):** fetch each article hero/infographic into `output/assets/blog/<slug>/source/` (e.g., `img001.avif`, `img002.webp`) so `read_file` and `image-generator` can inspect and edit them locally. When the page uses `<picture>` (such as Astro hero banners), prefer the primary `<source type="image/avif">` (or highest-resolution `<source>`) over the fallback `<img src>`. For `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\*`, read the source images directly from disk.
   - **Character-budget rule (prevent layout overlap):** German, French, and Spanish typically expand 20–35% beyond English. For every badge, button, table header, callout, or infographic node, keep the translated label within **85–110% of the English character count** using concise idiomatic phrasing (never cut or invent numbers). Relax this limit only for open headlines with generous whitespace.
   - **SVG / Mermaid / HTML graphics:** Save localized copies to `<target_assets_dir>/<stem>-{de,fr,es}.svg`, translate text nodes within the character budget, adjust line wraps if needed, and update the frontmatter/body image path and localized `alt`/`coverAlt` text.
   - **Raster banners & infographics (`avif`/`webp`/`png`/`jpg`):** Read the image via `read_file`, list every text region with its spatial tightness, translate within the character budget, and call the `image-generator` subagent to edit the original image while keeping icons, colors, and margins intact. **Preserve the exact source format (`<ext>`):** if the original is `.avif`, save `<stem>-{de,fr,es}.avif`; if `.webp`, save `.webp`; if `.png`, save `.png`. Because `image-generator` outputs `.jpg` into the artifact directory, convert the generated file into `<target_assets_dir>/<stem>-{de,fr,es}.<ext>` using Python Pillow (`PIL.Image`, which supports `AVIF`, `WEBP`, `PNG`, and `JPEG` natively), then update `coverImage` and inline `![alt](...)` / `coverAlt` inside the localized `.md` file.
   - **Visual QA:** Read each generated raster image back with `read_file` to verify umlauts (`ä/ö/ü/ß`), French accents (`é/è/à/ç`), Spanish accents (`á/é/í/ó/ú/ñ`), numbers, and zero overlapping or clipped text. If a label collides or text is garbled, shorten the label and regenerate once, or flag it in the final summary.
   - **`{TABLE_IMAGE_PROMPT: ...}` blocks:** Translate only the quoted visual labels inside the prompt into concise, length-matched DE/FR/ES (keeping style directives and flags like `--ar 16:9` intact); generate the localized image via `image-generator` if requested.

9. **Report results.**
   Return clickable links to the generated `.md` files and any localized images, along with:
   - Preset used (`tight` or `scannable`) and target languages run
   - EN CLI score before → after and `--check-facts` status (if EN was rewritten)
   - `humanizer_audit.py` summary (if `-de`), `humanizer-fr` review (if `-fr`), and `check.py` summary (if `-es`)
   - Number of sections reviewed in each file and any graphics localized or flagged
