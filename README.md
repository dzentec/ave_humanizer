# ave_humanizer

Пайплайн гуманизации и локализации технических и B2B-статей (`EN → DE / FR`) под голос бренда **avesom web** (`web.avesom.com`), с детерминированными проверками фактов и качества текста, интеграцией с Astro-сайтом и локализацией графики.

## Возможности

- **Гуманизация английских черновиков** (`output/<name>.en.md`) в двух структурных пресетах:
  - `proza` / `tight` (~32 AI-профиль) — плотная асимметричная проза для блога и SEO-статей без шаблонных списков.
  - `biztext` / `scannable` (~42–45) — структурированные рассылки и B2B-гайды с чистыми буллетами (без `**Bold Label:**` и `Key takeaways:`).
- **Перевод и анти-ИИ полировка на немецкий (`DE`) и французский (`FR`)** с сохранением фактов, цифр, кода, таблиц и точных URL/UTM-параметров (**Claim-Lock**).
- **Детерминированные проверки:**
  - EN: CLI `Aboudjem/humanizer-skill` (`compare --check-facts`).
  - DE: `humanizer_audit.py` из `humanizer-de` (проверка Vorfeld / `subject_initial_ratio`, ритма, немецких ИИ-клише, регистра `Sie`/`du`, кавычек `„…“`).
  - FR: правила `humanizer-fr` (типографика `« … »`, анти-кальки, регистр `vous`).
- **Локализация графики (Pass 5):**
  - Поддержка растровых форматов (`avif`, `webp`, `png`, `jpg`) с **строгим сохранением формата оригинала** (для `<picture>` в Astro-статьях приоритет отдаётся `<source type="image/avif">`), а также SVG/Mermaid и `{TABLE_IMAGE_PROMPT: ...}`.
  - Бюджет длины подписей **85–110%** от английского оригинала и обязательный Visual QA.
- **Глобальная установка скиллов:** 7 скиллов из `.agents/skills/` регистрируются глобально через NTFS-junction в `~/.gemini/config/skills/` и работают из любого другого проекта (например, из `ave_web`), автоматически подтягивая движок из `<ENGINE_ROOT>`.

---

## Быстрый старт

### 1. Клонирование с сабмодулями

```bash
git clone --recursive https://github.com/dzentec/ave_humanizer.git
cd ave_humanizer
```

Если репозиторий уже склонирован без `--recursive`:

```bash
git submodule update --init --recursive
```

### 2. Зависимости

- **Node.js** — для запуска EN-чекера `repos/humanizer-skill/cli/index.js`
- **Python 3.10+** — для `repos/humanizer-de/scripts/humanizer_audit.py`, парсинга HTML (`beautifulsoup4`) и конвертации изображений (`Pillow` 12+ с поддержкой `AVIF` и `WEBP`)

```bash
pip install pillow beautifulsoup4
```

### 3. Регистрация глобальных скиллов (Windows / Antigravity)

```powershell
.\setup-global-skills.ps1
```

Скрипт создаёт NTFS-junction ссылки в `C:\Users\User\.gemini\config\skills\` на все 7 пользовательских скиллов из `.agents\skills\`. Чтобы дополнительно удалить устаревший глобальный скилл `humanizer`, передайте `-RemoveOldHumanizer`:

```powershell
.\setup-global-skills.ps1 -RemoveOldHumanizer
```

---

## Скиллы и команды

| Скилл | Назначение | Пресет | Выход по умолчанию |
|---|---|---|---|
| `humanizer-en-proza` | Гуманизация EN-черновика для блога / SEO | `tight` | `output/<name>.en.md` |
| `humanizer-en-biztext` | Гуманизация EN-черновика для рассылки / гайда | `scannable` | `output/<name>.en.md` |
| `humanizer-en2de-proza` | Перевод EN → DE и аудит (`proza`) | `tight` + `humanizer-de` | `output/<name>.de.md` |
| `humanizer-en2de-biztext` | Перевод EN → DE и аудит (`biztext`) | `scannable` + `humanizer-de` | `output/<name>.de.md` |
| `humanizer-en2fr-proza` | Перевод EN → FR и полировка (`proza`) | `tight` + `humanizer-fr` | `output/<name>.fr.md` |
| `humanizer-en2fr-biztext` | Перевод EN → FR и полировка (`biztext`) | `scannable` + `humanizer-fr` | `output/<name>.fr.md` |
| `article-translate` | Полный сквозной пайплайн `EN → EN → DE & FR` + графика | `tight` / `scannable` | `output/<name>.{en,de,fr}.md` |

> Если источником выступает файл внутри `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>.md`, переводы и локализованная графика записываются прямо в проект сайта (`<slug>-de.md`, `<slug>-fr.md` и `src/assets/blog/<slug>/`) с проверкой лимитов Zod-схемы `config.ts`.

---

## Структура репозитория

```text
ave_humanizer/
├── AGENT-GUIDE.md                # Архитектура, регламент и чеклист для ИИ-агента
├── humanizer-context.md          # Контекст бренда, пресеты, бан-лист, voice sample
├── setup-global-skills.ps1       # Установка 7 скиллов в ~/.gemini/config/skills/
├── input/                        # Сырые входные черновики
├── output/                       # Результаты обработки и локализованные ассеты
│   └── assets/blog/<slug>/
├── .agents/skills/               # 7 пользовательских скиллов (источник правды)
│   ├── article-translate/
│   ├── humanizer-en-biztext/
│   ├── humanizer-en-proza/
│   ├── humanizer-en2de-biztext/
│   ├── humanizer-en2de-proza/
│   ├── humanizer-en2fr-biztext/
│   └── humanizer-en2fr-proza/
└── repos/                        # Git-сабмодули базовых движков и линтеров
    ├── humanizer-skill/          # Aboudjem/humanizer-skill
    ├── humanizer/                # blader/humanizer
    ├── humanizer-de/             # F-DK/humanizer-de
    └── humanizer-fr/             # ferr079/humanizer-fr
```

---

## Ручной запуск проверок

Проверка сохранности фактов для английской версии:

```bash
node repos/humanizer-skill/cli/index.js compare --before input/<name>.md --after output/<name>.en.md --check-facts
```

Аудит немецкой версии (`--mode locker` для `biztext`, `--mode sachlich` для `proza`):

```bash
python repos/humanizer-de/scripts/humanizer_audit.py --file output/<name>.de.md --mode locker --format json --no-profile
```

Подробная документация для ИИ-агента и правила качества описаны в [AGENT-GUIDE.md](AGENT-GUIDE.md) и [humanizer-context.md](humanizer-context.md).
