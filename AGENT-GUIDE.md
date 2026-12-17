# Гайд для ИИ-агента: архитектура и работа с пайплайном Humanizer + Article Translate

Этот документ описывает устройство проекта, правила выбора скиллов, детерминированные проверки и регламент работы ИИ-агента при гуманизации и локализации статей (`EN → DE / FR`), включая интеграцию с сайтом Astro (`D:\Tasks\My\Avesom\ave_web\`) и локализацию графики.

---

## 1. Назначение и общая архитектура

Пайплайн решает две задачи:
1. **Гуманизация английских черновиков** под голос бренда `avesom web` без потери фактов, цифр, кода, плейсхолдеров и ссылок (`output/<name>.en.md`).
2. **Локализация готовых EN-статей или черновиков на немецкий и французский языки** (`DE`, `FR`), включая YAML frontmatter, таблицы, SEO-поля и текстовые подписи на баннерах/инфографиках.

### Принцип `<ENGINE_ROOT>` (локальный и глобальный запуск)
Все 7 пользовательских скиллов поддерживают запуск как из папки самого движка, так и **глобально из любого другого проекта** (например, из `D:\Tasks\My\Avesom\ave_web\`):
- Если в текущем workspace существует папка `repos/humanizer-skill` (или `repos/humanizer-de`, `repos/humanizer-fr` согласно конкретному скиллу), используй `<ENGINE_ROOT> = .`
- Иначе используй `<ENGINE_ROOT> = D:\Tasks\My\Humanizer`

> При переносе репозитория в `D:\Tasks\My\Humanizer` (и после правок в скиллах) пользователь запускает `setup-global-skills.ps1`, который копирует 7 скиллов из `<ENGINE_ROOT>/.agents/skills/` в `C:\Users\User\.gemini\config\skills\` (реальные папки, т.к. сканер скиллов Antigravity на Windows не индексирует NTFS-junction ссылки). Редактировать скиллы и конфиг нужно только в `<ENGINE_ROOT>`, не создавая правок внутри сторонних проектов.

---

## 2. Структура репозитория

```text
<ENGINE_ROOT>/
├── AGENT-GUIDE.md                # Этот гайд для ИИ-агента
├── humanizer-context.md          # Контекст бренда, оба пресета, бан-лист фраз, voice sample
├── setup-global-skills.ps1       # Регистрация 7 скиллов в ~/.gemini/config/skills/
├── input/                        # Сырые входные черновики (не перезаписывать без запроса)
├── output/                       # Результаты обработки черновиков и внешних URL
│   ├── <name>.en.md
│   ├── <name>.de.md
│   ├── <name>.fr.md
│   └── assets/blog/<slug>/       # Локализованные картинки для не-ave_web материалов
├── .agents/skills/               # 7 пользовательских скиллов (источник правды)
│   ├── humanizer-article/
│   ├── humanizer-en-biztext/
│   ├── humanizer-en-proza/
│   ├── humanizer-en2de-biztext/
│   ├── humanizer-en2de-proza/
│   ├── humanizer-en2fr-biztext/
│   └── humanizer-en2fr-proza/
└── repos/                        # Базовые движки и линтеры (подключены как движки, не как slash-команды)
    ├── humanizer-skill/          # Aboudjem/humanizer-skill (основной EN-движок + Node CLI)
    ├── humanizer/                # blader/humanizer v5.0.0 (вторичный EN-справочник)
    ├── humanizer-de/             # Правила DE + scripts/humanizer_audit.py
    ├── humanizer-fr/             # Правила FR (типографика, кальки, анти-ИИ паттерны)
    └── humanizar-es/             # Правила ES + scripts/check.py, scripts/join.py
```

---

## 3. Какие скиллы существуют и какой выбирать

| Скилл / Команда | Когда применять | Пресет / Режим | Куда пишет по умолчанию (если источник не в `ave_web`) |
|---|---|---|---|
| `humanizer-en-proza` | Сырой EN-черновик для блога, эссе, SEO-статьи без шаблонных списков | `tight` (~32 AI-профиль) | `output/<name>.en.md` |
| `humanizer-en-biztext` | Сырой EN-черновик для рассылки или практического B2B-гайда с буллетами | `scannable` (~42–45) | `output/<name>.en.md` |
| `humanizer-en2de-proza` | Перевод и полировка в DE в стиле `proza` | `tight` + `humanizer_audit.py --mode sachlich` (или `locker`) | `output/<name>.de.md` |
| `humanizer-en2de-biztext` | Перевод и полировка в DE в стиле `biztext` (со структурированными списками) | `scannable` + `humanizer_audit.py --mode locker` (или `sachlich`) | `output/<name>.de.md` |
| `humanizer-en2fr-proza` | Перевод и полировка в FR в стиле `proza` | `tight` + `humanizer-fr` | `output/<name>.fr.md` |
| `humanizer-en2fr-biztext` | Перевод и полировка в FR в стиле `biztext` | `scannable` + `humanizer-fr` | `output/<name>.fr.md` |
| `humanizer-en2es-proza` | Перевод и полировка в ES в стиле `proza` | `tight` + `humanizar-es/scripts/check.py` | `output/<name>.es.md` |
| `humanizer-en2es-biztext` | Перевод и полировка в ES в стиле `biztext` (со структурированными списками) | `scannable` + `humanizar-es/scripts/check.py` | `output/<name>.es.md` |
| `humanizer-article` | Полный сквозной пайплайн `EN → EN → DE / FR / ES` с флагами `-de`, `-fr`, `-es` (+ URL, + графика) | `--preset tight\|scannable`, `-de -fr -es` | `output/<name>.{en,de,fr,es}.md` + `output/assets/` |

### Правило определения `<name>` и входа для переводческих скиллов
1. Убери расширение файла и суффикс `.en`, если он есть (например, `temp.en.md` → `<name> = temp`).
2. **Если вход — уже финализированный EN-текст** (`output/<name>.en.md` или опубликованная EN-статья в `D:\Tasks\My\Avesom\ave_web\src\content\blog\`): **не переписывай английский повторно**, переводи его напрямую.
3. **Если вход — сырой черновик** (например, из `input/`): сначала прогони соответствующий EN-скилл (`humanizer-en-biztext` или `humanizer-en-proza`), сохрани и проверь `output/<name>.en.md`, и только потом переводи.

---

## 4. Пресеты и жёсткие инварианты качества

Источник всех брендовых правил — `<ENGINE_ROOT>/humanizer-context.md`. Агент обязан читать его целиком перед работой.

### Два структурных пресета
1. **`tight` / `proza` (~32):**
   - Вход сразу в конкретный бизнес-инцидент или денежное противоречие (без кинематографических пауз и цитат-панчей).
   - Убираются учебниковые summary-абзацы («малый бизнес с менее чем... снижает X, устраняет Y и предотвращает Z»), дублирующиеся метафоры, риторические крючки (`Ask yourself:`), блоки `Key takeaways:` и шаблонные `P.S.`.
   - Пороги и советы вплетаются в **асимметричную прозу**: короткие фразы 4–7 слов чередуются с развёрнутыми объяснениями на 20–30 слов.
   - Финальный CTA органично вшит в последний абзац.
2. **`scannable` / `biztext` (~42–45):**
   - Та же зачистка воды, дублей метафор и textbook-абзацев, что и в `proza`, но **чистые буллеты сохраняются** там, где читатель сравнивает варианты или пороги.
   - Правила буллетов: **никаких `**Bold Label:**` префиксов**, никаких заголовков `Key takeaways:`, разная длина и синтаксис пунктов (запрещён повтор шаблона `If X, do Y` во всех пунктах).
   - Допускается живая прямая речь и короткий `P.S.` только если в нём есть конкретная ссылка/действие без воды (`Found this useful?`).

### Общие запреты и Claim-Lock (для всех языков)
- **Ноль длинных тире (`—`)** в тексте на EN, DE и FR. (Короткое тире `–` допустимо только в числовых диапазонах, если требуется).
- **Заголовки в Sentence case** (не Title Case).
- **Claim-Lock:** запрещено менять, округлять или терять числа, суммы, проценты, сроки, даты, прямые цитаты, inline-код, code-блоки, таблицы, плейсхолдеры (`{TABLE_IMAGE_PROMPT: ...}`) и полные URL включая `?utm_source=...`.
- **Запрет фейк-разговорной воды и клише:** никогда не вставляй от себя `"Think about it."`, `"Nope."`, `"Here's the thing."`, `"Let's dive in."`, `"does the trick"`, а также слова вроде `delve`, `leverage`, `tapestry`, `crucial`, `seamless`, `robust`, `at its core` и искусственные контрасты `"It's not X, it's Y"`.
- **Запрет выдумывания фактов:** нельзя дописывать истории клиентов, имена или статистику, которых не было в исходнике.

---

## 5. Детерминированные проверки (обязательны к запуску)

Агент не должен «на глаз» оценивать сохранность фактов или качество немецкого текста. После записи результата обязательны следующие проверки:

### Для английского (`EN`)
После записи `output/<name>.en.md` запусти CLI `Aboudjem/humanizer-skill`:
```bash
node "<ENGINE_ROOT>/repos/humanizer-skill/cli/index.js" compare --before "<source.md>" --after "output/<name>.en.md" --check-facts
```
Если `--check-facts` сообщает о потерянном числе, дате или URL — восстанови факт в `output/<name>.en.md` и **повтори запуск** `compare --check-facts` до чистого прохождения.

### Для немецкого (`DE`)
1. Прочитай `<ENGINE_ROOT>/repos/humanizer-de/SKILL.md`.
2. После перевода и рефлексии (выбор регистра `Sie` по умолчанию для B2B; немецкие кавычки `„…“`; вариация первого места в предложении — Vorfeld; отказ от английских калек) запиши `.de.md` и запусти аудит:
```bash
python "<ENGINE_ROOT>/repos/humanizer-de/scripts/humanizer_audit.py" --file "<target_de_md>" --mode sachlich --format json --no-profile
```
*(Для `biztext` / неформальных рассылок используй `--mode locker`, для `proza` / технических B2B-гайдов — `--mode sachlich`.)*
3. Исправь найденные кластеры (например, `subject_initial_cluster` или немецкие ИИ-клише), не нарушая Claim-Lock, и **повтори запуск `humanizer_audit.py` после финальной правки**.

### Для французского (`FR`)
1. Прочитай `<ENGINE_ROOT>/repos/humanizer-fr/SKILL.md`.
2. Проверь текст на типовые антипаттерны: кальки (`adresser`, `supporter`, `digital` вместо `numérique`, `faire du sens`), избыточные связки (`en effet`, `par ailleurs`, `de plus`, `ainsi`), конструкции `pas X mais Y`, декоративный жир и типографику (`« … »`, неразрывный/тонкий пробел перед `:`, `;`, `?`, `!`, sentence-case заголовки). Регистр по умолчанию — `vous`.

### Для испанского (`ES`)
1. Прочитай `<ENGINE_ROOT>/repos/humanizar-es/SKILL.md` и `references/evidence.md`.
2. Проверь сохранность концептов, цифр, цитат, испанских диакритик (`á/é/í/ó/ú/ñ`) и отсутствие срывов в английский:
```bash
python "<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py" "<target_es_md>" --list
```
(И при полировке: `python "<ENGINE_ROOT>/repos/humanizar-es/scripts/check.py" "<draft_es_md>" "<target_es_md>"`.) Регистр по умолчанию для B2B — `usted`.

---

## 6. Интеграция с Astro-сайтом (`ave_web`) и работа с URL/графикой

Проект сайта: `D:\Tasks\My\Avesom\ave_web\`.

### Режим работы с файлами сайта
Когда источник `<source>` находится внутри `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>.md` (и пользователь не просил складывать черновик в `output/`):
- **Тексты переводов** пиши рядом:
  - `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>-de.md`
  - `D:\Tasks\My\Avesom\ave_web\src\content\blog\<slug>-fr.md`
- **Локализованная графика** пишется в ту же папку ассетов поста:
  - `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\<stem>-de.<ext>`
  - `D:\Tasks\My\Avesom\ave_web\src\assets\blog\<slug>\<stem>-fr.<ext>`
- **Frontmatter (схема `D:\Tasks\My\Avesom\ave_web\src\content\config.ts`)**:
  - Установи `lang: "de"` или `lang: "fr"`.
  - Переведи `title`, `seoTitle`, `description`, `seoDescription`, `coverAlt`, `quickAnswer`, `faq` (`question`, `answer`), обнови путь `coverImage` (если локализована обложка).
  - Сохрани без изменений `publishedAt`, `updatedAt`, `author`, `platform`, `draft`, `readingTimeMin`.
  - Соблюдай жёсткие лимиты Zod-схемы:
    - `title` ≤ 120 символов, `seoTitle` ≤ 120 символов
    - `description` ≤ 300 символов, `seoDescription` ≤ 300 символов
    - `quickAnswer`: от 40 до 600 символов
    - `faq`: 3–4 вопроса; `question` 5–200 символов, `answer` 20–800 символов

### Режим работы с опубликованным URL
Если передан URL статьи (например, `https://web.avesom.com/blog/.../`):
1. Извлеки только содержимое `<article>`, заголовок, hero-баннер (`article-hero-image`) и встроенные иллюстрации внутри статьи.
2. **Игнорируй** логотипы шапки/футера (`logo-img`), трекинг-пиксели и превью соседних карточек (`card-image`).
3. Скачай релевантные картинки локально в `output/assets/blog/<slug>/source/` перед инспекцией и редактированием.

### Локализация графики (Pass 5)
1. Собери все визуалы: `coverImage` из YAML, файлы в папке ассетов статьи, inline-ссылки `![alt](...)` / `<img />` / `<Image />`, либо плейсхолдеры `{TABLE_IMAGE_PROMPT: ...}`. Если визуалов нет — пропусти шаг.
2. **Бюджет длины текста (защита от наезда надписей):** немецкий и французский обычно длиннее английского на 20–35%. Для подписей на кнопках, бейджах, заголовках таблиц и блоках инфографики держи перевод в пределах **85–110% от числа символов в английской надписи** за счёт лаконичных формулировок (цифры не урезай).
3. **SVG / Mermaid / HTML:** переводи текстовые узлы с учётом бюджета, сохраняя в `<target_assets_dir>/<stem>-{de,fr}.svg`.
4. **Растр (`avif`/`webp`/`png`/`jpg`):**
   - Сначала открой оригинал через `read_file` и выпиши все текстовые зоны и тесноту вокруг них.
   - Передай оригинал и переведённые подписи в сабагент `image-generator` с требованием сохранить иконки, цвета и отступы.
   - **Сохраняй точный формат оригинала (`<ext>`):** если исходник `.avif`, итоговый файл обязан быть `.avif`; если `.webp` — `.webp`; если `.png` — `.png`; если `.jpg` — `.jpg`. Так как `image-generator` сохраняет `.jpg` в папку артефактов, конвертируй сгенерированный файл в `<target_assets_dir>/<stem>-{de,fr}.<ext>` через Python Pillow (`PIL.Image`, поддерживает `AVIF`, `WEBP`, `PNG`, `JPEG`).
   - **Обязательный Visual QA:** прочитай каждый сгенерированный файл через `read_file`, проверь умлауты (`ä/ö/ü/ß`), диакритику (`é/è/à/ç`), цифры и отсутствие наложений/обрезаний. При дефекте — укороти подпись и перегенерируй один раз; если проблема осталась, честно пометь её в отчёте.
5. Обнови пути к картинкам и `alt`/`coverAlt` внутри итоговых `.de.md` и `.fr.md`.

---

## 7. Краткий чеклист выполнения для агента

1. Определи `<ENGINE_ROOT>` (`.` если есть `repos/humanizer-*`, иначе `D:\Tasks\My\Humanizer`).
2. Прочитай целиком исходный файл (или URL) и `<ENGINE_ROOT>/humanizer-context.md`.
3. Выбери нужный пресет (`proza`/`tight` или `biztext`/`scannable`) и целевую директорию (`ave_web` или `output/`).
4. Не перезаписывай файлы в `input/` и не переписывай повторно уже готовый EN-оригинал, если запущен только перевод.
5. После каждой генерации/правки прогоняй профильные проверки (`compare --check-facts` для EN, `humanizer_audit.py` для DE, `humanizer-fr` для FR, `read_file` для картинок, лимиты `config.ts` для `ave_web`).
6. В финальном отчёте всегда прикладывай кликабельные `file:///`-ссылки на созданные файлы, фактические результаты CLI/линтера, число проверенных секций и статус локализованной графики.
