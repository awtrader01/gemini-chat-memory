<div align="center">

# gemini-chat-memory

**Нить разговора переживает новый чат в Gemini — Antigravity (приложение и CLI `agy`) и Gemini CLI: один короткий файл, два символа чтобы сохранить, ноль — чтобы вспомнить.**

![Antigravity](https://img.shields.io/badge/Antigravity-app%20%2B%20agy%20CLI-4285F4)
![Gemini CLI](https://img.shields.io/badge/Gemini%20CLI-поддерживается-8E75B2)
![No code](https://img.shields.io/badge/runtime-нет%2C%20только%20правила-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

[English version](README.md)

</div>

---

Близнец [claude-chat-memory](https://github.com/awtrader01/claude-chat-memory), только для Gemini.
Длинные разговоры тормозят и съедают квоту: каждое сообщение пересылает всю историю. Решение —
почаще начинать новый чат, но тогда Gemini забывает, на чём остановились. Здесь и то и другое:
маленькая записка «где остановились», которую Gemini пишет по команде и сам читает в следующем чате
того же проекта.

```text
ты:      почини повторы отправки в алерт-боте +з
gemini:  ...делает задачу...
         Запомнил

(новый чат, та же папка проекта)

ты:      теперь добавь команду /help
gemini:  Остановились на алерт-боте: повторы починены и задеплоены, дальше /help. Делаю…
```

## Как это работает

```
   чат 1                             .gemini/chat-memory.md                    чат 2 (новый)
 ┌──────────┐   сообщение      ┌──────────────────────────────┐  первое         ┌──────────┐
 │ задача…  │ ── кончается ──▶ │ цель · сделано · состояние · │ ─ сообщение ──▶ │ «Остано- │
 │          │    на +з         │ решения · файлы · дальше     │   (само)        │ вились   │
 └──────────┘  (перезапись)    │ ≤ 30 строк, без истории      │                 │ на…»     │
                               └──────────────────────────────┘                 └──────────┘
```

- **Запомнить:** закончите сообщение на `+з` (или напишите «запомни чат»). Gemini сначала делает
  задачу, потом **перезаписывает** `.gemini/chat-memory.md` в папке проекта (или
  `~/.gemini/chat-memory.md`, если проекта нет): цель, что сделано, текущее состояние, решения и
  почему, ключевые файлы, открытые вопросы, следующий шаг. До ~30 строк, устаревшее удаляется,
  истории нет.
- **Вспомнить:** в первом сообщении нового чата Gemini сам читает файл, одним предложением говорит,
  на чём остановились, и продолжает. Если новая задача не связана — записка просто остаётся фоном.

| Команда | То же, что |
|---|---|
| `/remember` | `+з` в конце сообщения / «запомни чат» |
| `/recall` | «вспомни чат»: прочитать записку сейчас, в любой момент чата |

В английских правилах команда — `+m`, «remember chat» и «recall chat»; slash-команды те же.

### Куда встраивается

| | Antigravity (приложение и CLI `agy`) | Gemini CLI |
|---|---|---|
| Правила | плагин `~/.gemini/config/plugins/chat-memory/rules/AGENTS.md`, всегда включены | блок с метками в `~/.gemini/GEMINI.md` |
| `/remember`, `/recall` | skills плагина (`skills/remember`, `skills/recall`) | `~/.gemini/commands/remember.toml`, `recall.toml` |
| Выключить | страница Customizations в Antigravity или удаление | удаление |

### Выключатель для отданных задач

Если работу Gemini отдаёт другой агент (например, Claude Code через
[claude-gemini-helper](https://github.com/awtrader01/claude-gemini-helper)), каждая задача — «новый
чат», и Gemini читал бы вашу личную записку. В папке, где `GEMINI.md` говорит *«Chat memory is OFF
here»*, память пропускается: там `chat-memory.md` не читается и не пишется. claude-gemini-helper
сам кладёт эту строку в свою рабочую папку.

### Почему не глобальные правила?

Они решают разные задачи и хорошо работают вместе:

| | Глобальные правила `GEMINI.md` (и `/memory add` в Gemini CLI) | chat-memory.md |
|---|---|---|
| Хранит | долгие факты и предпочтения | текущую нить: что делаем прямо сейчас |
| Живёт | месяцы | до следующего `+з` |
| Размер | растёт | ~30 строк, всегда переписывается |
| Область | глобально | своя для каждой папки проекта |

## Установка

**Windows (PowerShell):**

```powershell
git clone https://github.com/awtrader01/gemini-chat-memory.git
cd gemini-chat-memory
.\install.ps1 -Lang ru          # Antigravity, русские правила, команда +з / «запомни чат»
.\install.ps1                   # английские правила, команда +m
.\install.ps1 -Lang ru -GeminiCli   # плюс Gemini CLI
```

**macOS / Linux:**

```bash
git clone https://github.com/awtrader01/gemini-chat-memory.git
cd gemini-chat-memory
./install.sh --lang ru          # или ./install.sh --lang ru --gemini-cli
```

После установки начните новый чат (новый разговор в Antigravity или новую сессию `agy`), чтобы
правила подгрузились. Повторный запуск заменяет то, что поставлено; `-Uninstall` / `--uninstall`
удаляет (с `-GeminiCli` / `--gemini-cli` — и часть для Gemini CLI), остальной `GEMINI.md` не
трогается.

Хотите руками — скопируйте [`rules/memory-rules.ru.md`](rules/memory-rules.ru.md) в свой
`GEMINI.md`. Команду `+з` можно заменить на любую.

Совет: добавьте `.gemini/chat-memory.md` в `.gitignore` проекта, если записка не нужна в коммитах.
Пример хорошей записки: [`templates/chat-memory.example.md`](templates/chat-memory.example.md).

Проверено с Antigravity CLI на Windows 11: «вспомнить» в новом чате, сохранение по `+з` и
выключатель в рабочей папке отданных задач.

## Связанные проекты

- [claude-chat-memory](https://github.com/awtrader01/claude-chat-memory) — такая же память для
  Claude Code.
- [claude-gemini-helper](https://github.com/awtrader01/claude-gemini-helper) — Claude Code отдаёт
  рутину Gemini, с памятью задач, сделанной специально для отданных задач.

## Лицензия

[MIT](LICENSE)
