# Resume Platform на Typst

Платформа для создания и автоматической публикации PDF-резюме. Разделяет дизайн и контент: контент каждого пользователя хранится в одном YAML-файле, а шаблоны (Typst) задают только вёрстку. Один и тот же контент можно публиковать в разных шаблонах и на разных языках. Работает на чистом Python и Typst без установки сторонних библиотек.

**Сайт-визитка:** [Slavabuchev.github.io/Resume](https://slavabuchnev.github.io/Resume/)

## 📂 Структура проекта
```text
├── templates/            # Шаблоны вёрстки
│   └── {name}/           # Название шаблона
│       ├── defaults.yaml # Дефолтные стили шаблона (шрифты, цвета, отступы)
│       ├── settings.typ  # Код загрузки и слияния стилей
│       └── template.typ  # Макет (функция resume(data))
├── users/                # Резюме пользователей: один файл {фио}.yaml на человека
│   ├── example.yaml      # Демонстрационный файл (образец для заполнения)
│   └── v.s.buchnev.yaml
├── web/                  # Исходники сайта-визитки (HTML/CSS/JS)
├── tools/                # Весь код на Typst (компиляция и валидация)
│   ├── main.typ          # Контроллер: валидация YAML и подготовка данных
│   ├── schema.typ        # Схемы данных и валидатор
│   ├── router.typ        # Выбор шаблона (коммутатор)
│   └── list.typ          # Служебный файл: список шаблонов/языков для build.py
├── build.py              # Скрипт сборки (без внешних зависимостей)
└── .github/workflows/    # CI/CD пайплайны (deploy + validate)
```

## 📝 Как добавить своё резюме
1. Создайте файл `users/{фио}.yaml` (например, `users/i.i.ivanov.yaml`).
2. Опишите контент: секция на каждый язык (`ru:`, `en:`, ...), внутри — `name`, `title`, `contacts` и словарь именованных блоков `blocks`.
3. В ключе `templates:` перечислите шаблоны и раскладку: какие блоки в какие колонки (`center` / `left` / `right`) класть. Порядок имён в списке = порядок блоков в PDF.
4. Сделайте Pull Request. GitHub Actions автоматически проверит файл на ошибки и, если всё ок, опубликует PDF на сайте.

Подробности о процессе — в [CONTRIBUTING.md](CONTRIBUTING.md).

### Формат файла
```yaml
ru:
  name: "Иван Примеров"
  title: "BACKEND-РАЗРАБОТЧИК"
  contacts:
    - "+7(999)000-00-00"
    - "example@example.com"

  blocks:
    about:
      type: text
      title: "ОБО МНЕ"
      data: "Короткий текст о себе"
    experience:
      type: experience
      title: "ОПЫТ РАБОТЫ"
      data:
        - company: "ООО Ромашка"
          role: "Backend-разработчик"
          date: "январь 2023 – настоящее время"
          points:
            - "Разработал микросервисы на Go."
    skills:
      type: skills
      title: "НАВЫКИ"
      data:
        - category: "Go"
          list: "gin, gorm"

templates:
  google-classic:
    center: [about]
    left: [experience]
    right: [skills]
  harvard:
    center: [about, experience, skills]
```

### Настройки шаблона
Каждый шаблон поддерживает опциональный ключ `settings` — частичное переопределение визуальных параметров (шрифт, размер, цвета, поля, отступы, ширина колонок и др.). Неуказанные ключи берутся из дефолтов шаблона.

Полный список дефолтов для каждого шаблона живёт в `templates/{name}/defaults.yaml` — можно посмотреть, что менять, не лезя в код.

```yaml
templates:
  google-classic:
    settings:
      text:
        font: "Liberation Serif"
        size: "12pt"
      colors:
        link: "#004488"
        heading: "#1E4D8C"
      layout:
        columns: ["60%", "40%"]
        gutter: "1.5em"
    center: [about]
    left: [experience]
    right: [skills]
```

Поддерживаемые параметры:
* `page.paper` — строка (например, `"a4"`).
* `page.margin.left/right/top/bottom` — строки с единицами (`"1.5cm"`, `"1cm"`).
* `text.font` — строка с именем шрифта.
* `text.size` — строка с размером (`"12pt"`).
* `text.justify` — `true`/`false`.
* `text.leading` — строка с межстрочным интервалом (`"0.55em"`).
* `colors.link` / `colors.heading` / `colors.header-line` / `colors.section-line` — hex-цвета (`"#0055CC"`).
* `header.name-size` / `header.title-size` / `header.contacts-size` — размеры шрифта в шапке.
* `header.spacing-after-name` / `header.spacing-after-title` / `header.spacing-after-contacts` — отступы в шапке.
* `header.grid-columns` — массив строк (`["auto", "1fr"]`, используется в `google-classic`).
* `header.grid-gutter` — отступ между колонками шапки.
* `header.line-stroke` — толщина линии под шапкой (`"1pt"`, используется в `harvard`).
* `header.line-spacing-after` — отступ после линии под шапкой.
* `section.heading-size` — размер шрифта заголовка секции.
* `section.spacing-above` / `section.spacing-below` — отступы вокруг заголовка секции.
* `section.line-stroke` — толщина линии под заголовком секции (`"0.5pt"`, используется в `harvard`).
* `section.line-spacing-before` / `section.line-spacing-after` — корректировка отступов линии.
* `section.entry-spacing` — отступ между элементами внутри `experience`/`projects`/`education`.
* `section.block-spacing` — отступ после `portfolio`/`awards`.
* `layout.columns` — массив ширин колонок (`["65%", "35%"]`, используется в `google-classic`).
* `layout.gutter` — отступ между колонками.

### Правила
* ⚠️ Используйте только пробелы для отступов (не Tab). Строки с `@` или `+` берите в кавычки. Не оставляйте текст `???` (платформа не даст собрать PDF с пустыми полями).
* Набор имён блоков (`blocks`) должен совпадать во всех языках — раскладка `templates:` общая для всех языков.
* Каждый блок должен использоваться хотя бы в одном шаблоне, иначе сборка упадёт с ошибкой.
* Типы блоков с `data`-массивом: `experience`, `projects`, `education`, `awards`, `skills`; типы со строкой: `text`, `portfolio`.
* Полный пример — в `users/example.yaml`.

## 🛠️ Локальная сборка и компиляция
Для работы нужен только [Typst](https://github.com/typst/typst) и Python 3 (сторонние библиотеки **не требуются**).

### Вариант 1: Использовать скрипт (рекомендуемый)
```bash
# Собрать все PDF и сгенерировать сайт в папку _site/
python3 build.py build

# Собрать только одного пользователя
python3 build.py build --filter users/v.s.buchnev.yaml

# Посмотреть результат: поднять сервер из _site/
cd _site && python3 -m http.server 8000
```

### Вариант 2: Ручная компиляция одного PDF
Если вы хотите собрать только один PDF без генерации сайта:

```bash
typst compile tools/main.typ output.pdf --root . \
  --input data="/users/v.s.buchnev.yaml" \
  --input template="google-classic" \
  --input lang="ru"
```
Если `lang` или `template` не указаны, возьмутся первые из файла. Путь в `data` начинается с `/` — он задаётся от корня репозитория (файл `main.typ` лежит в `tools/`).

## ⚙️ CI/CD
* **При пуше в `main`** срабатывает `deploy.yml`: собирает все PDF, генерирует `resumes.json` и публикует сайт на GitHub Pages.
* **При создании Pull Request** срабатывает `validate.yml`: собирает резюме, проверяет их валидацией (`tools/schema.typ`) и публикует превью на Netlify.

## 🌐 Превью для Pull Request
Для каждого PR собирается временная версия сайта и публикуется на Netlify. Ссылка приходит в sticky-комментарий в PR и обновляется при каждом пуше.

URL имеет вид:
```
https://pr-<номер-pr>--pre-resume.netlify.app
```

Превью действует до закрытия или мерджа PR, после чего deploy удаляется автоматически.

### Настройка (делается один раз владельцем репозитория)
1. В Netlify Dashboard нажать **Add new site** → **Deploy manually** и создать сайт с именем `pre-resume`.
2. На странице **Site settings** → **General** скопировать **Site ID**.
3. В настройках аккаунта Netlify (**User settings** → **Applications** → **Personal access tokens**) создать токен.
4. Добавить в GitHub Secrets репозитория:
   - `NETLIFY_SITE_ID`
   - `NETLIFY_AUTH_TOKEN`

### Как это работает
`.github/workflows/validate.yml` запускается на `pull_request` и состоит из двух job:

- **job `build`** собирает резюме и загружает `_site/` как артефакт `preview-site`.
- **job `deploy-preview`** после успешной сборки деплоит `_site/` на Netlify с alias `pr-<номер>` и оставляет sticky-комментарий со ссылкой и названием ветки.

Комментарий явно пишет, когда изменения будут применены: превью доступно сразу после сборки, а основной сайт обновится после мерджа в `main`.

> Для PR из форков job `deploy-preview` пропускается, потому что в `pull_request`-workflow недоступны секреты внешнего репозитория. Сборка всё равно выполняется и PDF-артефакты прикрепляются к прогону.
