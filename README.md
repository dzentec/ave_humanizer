<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/dzentec/ave_humanizer/main/.github/assets/hero-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/dzentec/ave_humanizer/main/.github/assets/hero-light.svg">
  <img alt="ave_humanizer: гуманизация, локализация EN → DE / FR и детерминированный аудит статей без потери фактов" src="https://raw.githubusercontent.com/dzentec/ave_humanizer/main/.github/assets/hero-light.svg" width="100%">
</picture>

<p align="center">
  <img src="https://img.shields.io/badge/languages-EN%20%C2%B7%20DE%20%C2%B7%20FR%20%C2%B7%20ES-0969DA?style=flat-square" alt="Languages EN DE FR ES">
  <img src="https://img.shields.io/badge/presets-proza%20%7C%20biztext-1A7F37?style=flat-square" alt="Presets proza and biztext">
  <img src="https://img.shields.io/badge/skills-9%20global-7C3AED?style=flat-square" alt="9 Global Skills">
  <img src="https://img.shields.io/badge/media-AVIF%20%C2%B7%20WEBP%20%C2%B7%20PNG%20%C2%B7%20SVG-D97706?style=flat-square" alt="Media formats">
  <img src="https://img.shields.io/badge/runtime-Node.js%20%2B%20Python%203.10%2B-24292F?style=flat-square" alt="Node.js and Python 3.10+">
</p>

<p align="center"><b>Гуманизация, локализация (EN → DE / FR) и детерминированный аудит технических и B2B-статей под голос бренда avesom web.</b></p>

Пайплайн убирает ИИ-штампы, проверяет сохранность всех чисел и ссылок через CLI, переводит текст на немецкий и французский с проверкой ритма и локализует графику 1:1 в формате оригинала.

| Claim-Lock на факты и URL | Два пресета под формат | Локализация графики 1:1 |
|:--|:--|:--|
| Каждое число, сумма, дата, код, таблица и UTM-ссылка проверяются автоматически через `--check-facts`. | `proza` (~32) для блога и SEO без шаблонных списков; `biztext` (~42–45) для гайдов с чистыми буллетами. | `AVIF`, `WEBP`, `PNG`, `SVG`: сохраняет формат оригинала, держит длину подписей в `85–110%` и делает Visual QA. |

<p align="center">
  <a href="#быстрый-старт">Быстрый старт</a> ·
  <a href="#что-на-выходе">Что на выходе</a> ·
  <a href="#скиллы-и-пресеты">Скиллы и пресеты</a> ·
  <a href="#детерминированные-проверки">Проверки</a> ·
  <a href="#интеграция-с-ave_web-и-графика">ave_web и графика</a> ·
  <a href="#структура-репозитория">Структура</a>
</p>

---

## Быстрый старт

```bash
git clone --recursive https://github.com/dzentec/ave_humanizer.git
cd ave_humanizer
pip install pillow beautifulsoup4
```

Регистрация 7 глобальных скиллов для Antigravity (копирование в `~/.gemini/config/skills/`):

```powershell
.\setup-global-skills.ps1
```

После этого скиллы можно вызывать из любого проекта (включая `D:\Tasks\My\Avesom\ave_web\`) — они автоматически находят движок в `<ENGINE_ROOT>`.

<details>
<summary>Если репозиторий уже клонирован без <code>--recursive</code> или нужно удалить старый скилл <code>humanizer</code></summary>

```bash
git submodule update --init --recursive
```

```powershell
.\setup-global-skills.ps1 -RemoveOldHumanizer
```

</details>

---

## Что на выходе

Пример реального прогона `humanizer_audit.py` после локализации статьи в пресете `biztext`:

```json
{
  "file": "output/art_22_161226_1000.de.md",
  "mode": "locker",
  "ok": true,
  "summary": {
    "rhythm": {
      "sentence_count": 113,
      "mean_sentence_length": 18.177,
      "stddev_mean_ratio": 0.509,
      "subject_initial_ratio": 0.832,
      "heading_count": 17
    },
    "preflight": { "risk": "low", "score": 0, "drivers": [] },
    "counts": { "unicode": 0, "rhythm": 0, "german_pattern": 0, "register": 0 }
  },
  "findings": []
}
```

---

## Скиллы и пресеты

<p>
  <a href="#скиллы-и-пресеты"><img src="https://img.shields.io/badge/humanizer--article-Full%20Pipeline-0969DA?style=flat-square" height="22" alt="humanizer-article"></a>
  <a href="#скиллы-и-пресеты"><img src="https://img.shields.io/badge/humanizer--en--proza-tight%20~32-1A7F37?style=flat-square" height="22" alt="humanizer-en-proza"></a>
  <a href="#скиллы-и-пресеты"><img src="https://img.shields.io/badge/humanizer--en--biztext-scannable%20~45-1A7F37?style=flat-square" height="22" alt="humanizer-en-biztext"></a>
  <a href="#скиллы-и-пресеты"><img src="https://img.shields.io/badge/humanizer--en2de-DE%20%2B%20Audit-D97706?style=flat-square" height="22" alt="humanizer-en2de"></a>
  <a href="#скиллы-и-пресеты"><img src="https://img.shields.io/badge/humanizer--en2fr-FR%20%2B%20Typo-7C3AED?style=flat-square" height="22" alt="humanizer-en2fr"></a>
</p>

| Команда | Когда применять | Пресет / Движок | Куда пишет по умолчанию |
|---|---|---|---|
| `/humanizer-en-proza` | Сырой EN-черновик для блога или SEO-статьи | `tight` (~32) | `output/<name>.en.md` |
| `/humanizer-en-biztext` | Сырой EN-черновик для рассылки или B2B-гайда | `scannable` (~42–45) | `output/<name>.en.md` |
| `/humanizer-en2de-proza` | Перевод и полировка в DE (статья/блог) | `tight` + `humanizer_audit.py --mode sachlich` | `output/<name>.de.md` |
| `/humanizer-en2de-biztext` | Перевод и полировка в DE (гайд/рассылка) | `scannable` + `humanizer_audit.py --mode locker` | `output/<name>.de.md` |
| `/humanizer-en2fr-proza` | Перевод и полировка в FR (статья/блог) | `tight` + `humanizer-fr` | `output/<name>.fr.md` |
| `/humanizer-en2fr-biztext` | Перевод и полировка в FR (гайд/рассылка) | `scannable` + `humanizer-fr` | `output/<name>.fr.md` |
| `/humanizer-en2es-proza` | Перевод и полировка в ES (статья/блог) | `tight` + `humanizar-es/scripts/check.py` | `output/<name>.es.md` |
| `/humanizer-en2es-biztext` | Перевод и полировка в ES (гайд/рассылка) | `scannable` + `humanizar-es/scripts/check.py` | `output/<name>.es.md` |
| `/humanizer-article` | Сквозной пайплайн `EN → EN → DE / FR / ES` + графика (ключи `-de`, `-fr`, `-es`; без ключей — все 3) | `--preset tight\|scannable` | `output/<name>.{en,de,fr,es}.md` |

> Если вход — уже готовая EN-статья (`output/<name>.en.md` или опубликованная статья с URL / из `ave_web`), английский текст не переписывается повторно.

---

## Детерминированные проверки

1. **English (`Aboudjem/humanizer-skill`):**

```bash
node repos/humanizer-skill/cli/index.js compare --before input/<name>.md --after output/<name>.en.md --check-facts
```

2. **Deutsch (`humanizer-de`):**

```bash
python repos/humanizer-de/scripts/humanizer_audit.py --file output/<name>.de.md --mode locker --format json --no-profile
```

3. **Français (`humanizer-fr`):** проверка калек (`adresser`, `supporter`, `digital`), конструкций `pas X mais Y`, регистра `vous` и типографики (`« … »`, пробелы перед `:`, `;`, `?`, `!`).

4. **Español (`ervin-mo/humanizar-es`, Вариант А без локальной 4B-модели):**

```bash
python repos/humanizar-es/scripts/check.py output/<name>.es.md --list
```

---

## `ave_web` и графика

- **Режим Astro-сайта (`D:\Tasks\My\Avesom\ave_web\`):** если исходник находится в `src/content/blog/<slug>.md`, переводы пишутся рядом (`<slug>-de.md`, `<slug>-fr.md`), а графика — в `src/assets/blog/<slug>/`.
- **Точный формат растра:** расширение на выходе всегда совпадает с исходником (`avif` → `avif`, `webp` → `webp`, `png` → `png`, `jpg` → `jpg`). Для `<picture>` на опубликованных страницах берётся `<source type="image/avif">`.
- **Защита от наезда подписей:** переведённые подписи на баннерах и инфографиках укладываются в **85–110%** от длины английского текста, после чего каждый файл проходит Visual QA.

<details>
<summary>Лимиты Zod-схемы frontmatter для <code>ave_web/src/content/config.ts</code></summary>

- `title` ≤ 120 символов, `seoTitle` ≤ 120 символов
- `description` ≤ 300 символов, `seoDescription` ≤ 300 символов
- `quickAnswer`: от 40 до 600 символов
- `faq`: 3–4 вопроса (`question` 5–200 символов, `answer` 20–800 символов)

</details>

---

## Структура репозитория

```text
ave_humanizer/
├── .github/assets/               # Адаптивные SVG-баннеры (hero-dark.svg / hero-light.svg)
├── AGENT-GUIDE.md                # Регламент работы и чеклист для ИИ-агента
├── humanizer-context.md          # Контекст бренда, пресеты, бан-лист, voice sample
├── setup-global-skills.ps1       # Установка 7 скиллов в ~/.gemini/config/skills/
├── input/                        # Сырые входные черновики
├── output/                       # Готовые переводы и локализованные ассеты
├── .agents/skills/               # 9 пользовательских скиллов (источник правды)
└── repos/                        # Git-сабмодули движков (humanizer, -de, -fr, -es, -skill)
```

Полная спецификация правил и анти-ИИ инвариантов описана в [AGENT-GUIDE.md](AGENT-GUIDE.md) и [humanizer-context.md](humanizer-context.md).

---

## Возможные расширения

- **Русский язык (`RU`) для статей и художественной прозы:** подключение [ilyautov/humanizer-ru](https://github.com/ilyautov/humanizer-ru) как сабмодуля в `repos/humanizer-ru` (67 признаков, 21 жёсткий запрет, Python-сканер, сверка фактов, калибровка под голос автора и отдельный дискурсный слой `N` для беллетристики) с добавлением скиллов `humanizer-ru-*` / `humanizer-en2ru-*`.
