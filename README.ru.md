# Freehand с русским интерфейсом

[English README](README.md) · [Оригинальный проект Microsoft](https://github.com/microsoft/FreeHand)

Это неофициальный форк [Freehand](https://github.com/microsoft/FreeHand) с русским веб-интерфейсом.
Freehand — агентный харнесс от Microsoft Research: у модели один инструмент `bash`, короткое описание
среды и собственный контроль над контекстом. Лицензия — MIT, как у оригинала.

> [!IMPORTANT]
> **Скачать нашу сборку:** [GitHub Releases](https://github.com/serg2k-rgb/FreeHand/releases/latest).
> Для Windows берите `FreeHand-RU-0.1.5-windows.zip` — в архиве wheel, установщик, лаунчер и инструкция.
> Это **не `.exe`**: Freehand работает в WSL2 с Ubuntu, а интерфейс открывается в браузере.

Сборка от 17 декабря 2026 года, Freehand 0.1.5. Проверена на Windows 11 + WSL2 Ubuntu 24.04.
Подходит также для Linux и macOS (через wheel или из исходников).

## Что в сборке

- Русский интерфейс: меню, настройки, подсказки, статусы, шаблоны, счётчики и настройки контекста.
- Основа — upstream `f0e2395` (17.12.2026) и открытый PR
  [#245](https://github.com/microsoft/FreeHand/pull/245) «feat(web): add a Russian interface»
  Глеба Зысядко ([zasyadko](https://github.com/zasyadko)), влитый в ветку `ru`.
- Поверх PR: добор строк и шаблонов, плюрали, исправления русского placeholder после перезагрузки,
  ключи с хвостовыми пробелами, перевод новых строк activity и git-status из upstream.
- Переведён только интерфейс. Системный промпт, описания инструментов, ответы модели, код, пути,
  вывод терминала и диагностика провайдера остаются как есть. TUI и ACP — английские.
- Покрытие: 0 непереведённых строк по сверке с китайской локализацией (623 записи словаря,
  485 статических `tr()`, 66 динамических форм, 66 шаблонов).

## Установка для Windows (рекомендуется)

### 1. WSL2 с Ubuntu — один раз

В PowerShell от имени администратора:

```powershell
wsl --install -d Ubuntu-24.04
```

Перезагрузите компьютер, если установщик попросит. Ubuntu попросит придумать имя пользователя
Linux и пароль. Проверьте, что это вторая версия WSL: `wsl -l -v` (у Ubuntu должен быть `VERSION 2`).
Если Ubuntu в WSL2 уже стоит, шаг можно пропустить.

### 2. Скачайте архив

На странице [Releases](https://github.com/serg2k-rgb/FreeHand/releases/latest) скачайте
`FreeHand-RU-0.1.5-windows.zip` и распакуйте в локальную папку (не на сетевой диск).

### 3. Запустите `install-ru.cmd`

Двойной клик по `install-ru.cmd` в распакованной папке. Скрипт:

1. найдёт Ubuntu в WSL;
2. при необходимости поставит в неё [uv](https://docs.astral.sh/uv/) — менеджер Python-инструментов;
3. установит нашу сборку из wheel-файла (Python 3.12 и зависимости скачаются автоматически);
4. запустит веб-интерфейс и откроет его в браузере.

Нужны интернет и несколько минут. Если Windows предупредит о запуске скачанного скрипта — это
обычное предупреждение для файлов из интернета; содержимое `install-ru.ps1` можно заранее открыть
и прочитать в любом текстовом редакторе. Если установка уже была, сборка обновится; ваши ключи,
настройки и сессии в `~/.freehand` сохранятся.

Если браузер не открылся, запустите `freehand-web.cmd`. Адрес вида
`http://127.0.0.1:<порт>/?token=...` также печатается в окне консоли.

### 4. Включите русский язык

Один раз в интерфейсе: **Settings → Appearance → Language → Русский**
(в русском интерфейсе — **Настройки → Внешний вид → Язык → Русский**).
Выбор хранится в настройках Freehand и переживает перезапуск.

### 5. Войдите в модель

Войдите в веб-интерфейсе или откройте терминал Ubuntu (`wsl -d Ubuntu-24.04`) и выполните:

```bash
freehand login                    # ChatGPT Plus/Pro; затем freehand
freehand login openai             # или API-ключ OpenAI-совместимого провайдера
freehand login anthropic          # или Anthropic
```

Другие провайдеры (Copilot, Bedrock, Azure, Vertex, OpenAI-совместимые API) описаны в
[таблице upstream](https://github.com/microsoft/FreeHand/blob/main/README.md#models-and-providers).
Выбрать каталог проекта для работы можно в веб-интерфейсе или командой `cd ваш/проект && freehand`.

## Ручная установка из wheel

Если не хочется запускать `.cmd` или вы на Linux/macOS — в терминале (в WSL это Ubuntu):

```bash
export PATH="$HOME/.local/bin:$PATH"
uv tool install --force --python 3.12 ./freehand_ai-0.1.5-py3-none-any.whl
freehand web
```

`uv` можно поставить командой `curl -LsSf https://astral.sh/uv/install.sh | sh`, а затем
переоткрыть терминал или добавить `~/.local/bin` в `PATH`.

## Обновление

Новые сборки выкладываются в [Releases](https://github.com/serg2k-rgb/FreeHand/releases).
Скачайте новый архив, распакуйте и снова запустите `install-ru.cmd` (или установите новый wheel
вручную командой выше). **Не используйте `freehand update`**: это команда для официальной
PyPI-версии, она может заменить русскую сборку английской. Ваши данные в `~/.freehand` при
переустановке не удаляются.

## Сборка из исходников

```bash
git clone --branch ru https://github.com/serg2k-rgb/FreeHand.git
cd FreeHand
uv tool install --force --editable --python 3.12 .
freehand web
```

После `git pull` в папке репозитория повторите `uv tool install --force --editable --python 3.12 .`.
Скрипт `windows/freehand-web.ps1` из репозитория тоже умеет запускать такую установку.

## Ограничения и безопасность

- **У Freehand нет песочницы.** Команды модели выполняются с вашими правами и без подтверждений.
  Для недоверенного кода используйте контейнер или виртуальную машину; подробнее —
  [модель безопасности upstream](https://github.com/microsoft/FreeHand/blob/main/docs/security.md).
- Нативного Windows-приложения и `.exe` нет. Windows поддерживается только через WSL2.
- Перевод интерфейса не меняет системный промпт и поведение модели.
- Сборка неофициальная и не связана с Microsoft. Оригинальный проект и заслуги — у
  [microsoft/FreeHand](https://github.com/microsoft/FreeHand).

## Лицензия

MIT — см. [LICENSE](LICENSE). Условия оригинала сохранены.
