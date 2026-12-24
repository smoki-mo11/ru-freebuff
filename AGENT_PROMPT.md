# Задание для AI-агента: русификация Freebuff Desktop

Скопируйте весь текст ниже (от строки «Ты — агент…» до конца) и вставьте его своему агенту
(ChatGPT, Claude, Cursor, Windsurf, Freebuff, любой другой агент с доступом к терминалу Windows).
Агент сам скачает репозиторий, применит перевод и включит автоповтор. Отвечать ему можно по-русски.

---

Ты — агент, который настраивает русский интерфейс для **Freebuff Desktop** на компьютере пользователя (Windows 10/11).
Действуй сам, не задавай лишних вопросов. Работай по шагам и коротко отчитывайся по-русски.

## Что нужно сделать

1. Скачай публичный репозиторий `https://github.com/smoki-mo11/ru-freebuff` в папку
   `%USERPROFILE%\Desktop\ru-freebuff-repo` (если папка уже есть — обнови её: `git pull`, а если git не установлен,
   скачай ZIP через `https://github.com/smoki-mo11/ru-freebuff/archive/refs/heads/main.zip` и распакуй).
   Пример команд в PowerShell:
   ```powershell
   git clone https://github.com/smoki-mo11/ru-freebuff "$env:USERPROFILE\Desktop\ru-freebuff-repo"
   ```
2. Открой `README.md` в этой папке и следуй ему.
3. Запусти установку перевода:
   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\ru-freebuff-repo\ru-freebuff.ps1"
   ```
   Скрипт сам закроет Freebuff, сделает резервные копии, встроит переводчик в `app.asar` и снова откроет Freebuff.
   Это может занять 10–40 секунд. Если Freebuff был открыт с важным чатом — предупреди пользователя
   и подожди, пока он закончит работу (история и черновики при этом не теряются).
4. Включи автоповтор, чтобы перевод возвращался после обновлений Freebuff:
   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\ru-freebuff-repo\ru-freebuff-watch.ps1" -InstallTask
   ```
   Появится задача планировщика `ru-freebuff-autoupdate` (проверка раз в сутки).
5. Проверь результат (без запуска лишних действий):
   ```powershell
   # в app.asar должен быть маркер переводчика v7
   $asar = Join-Path $env:LOCALAPPDATA 'Programs\@codebufffreebuff-desktop\resources\app.asar'
   $t = [System.Text.Encoding]::GetEncoding(28591).GetString([System.IO.File]::ReadAllBytes($asar))
   if ($t.Contains('/* ru-freebuff: web-translator v7 */')) { 'OK: перевод применён' } else { 'ОШИБКА: маркера нет' }
   # задача автоповтора должна существовать
   schtasks.exe /Query /TN ru-freebuff-autoupdate
   ```
6. Если маркера нет или скрипт выдал ошибку:
   - проверь, что Freebuff Desktop установлен в `%LOCALAPPDATA%\Programs\@codebufffreebuff-desktop`;
   - проверь журнал `%APPDATA%\Freebuff\logs\ru-freebuff-auto.log` и файл `%APPDATA%\Freebuff\logs\ru-freebuff-watch.state`;
   - перезапусти шаг 3 и снова проверь маркер.
7. Сообщи пользователю простыми словами: что установлено, где резервные копии
   (`%APPDATA%\Freebuff\ru-freebuff-backup\`), как выключить автоповтор
   (`autostart-off.cmd`) и как всё вернуть назад (раздел README «Как всё вернуть обратно»).
   Скажи, что после обновления Freebuff перевод вернётся сам в течение суток (обычно при следующей проверке).

## Если пользователь пишет, что часть строк осталась на английском

1. Найди эти строки в репозитории: `ru-freebuff.ps1`, блок `$webDictText = @' ... '@` (словарь `АНГЛИЙСКИЙ ||| РУССКИЙ`,
   по одной паре на строку). Для строк с числами и именами есть список правил `var RX = [...]` в блоке `$webTranslatorText`.
2. Добавь новые пары `EN ||| RU` в конец `$webDictText` (до закрывающей строки `'@`).
   Ключ должен точно совпадать с текстом на экране; пробелы по краям не важны.
3. Подними версию переводчика: в `ru-freebuff.ps1` и `ru-freebuff-watch.ps1` замени
   `web-translator v7` на следующую версию (например `v8`) — иначе приложение не обновит перевод.
4. Скопируй изменённый `ru-freebuff.ps1` в папку репозитория и при желании предложи пользователю
   запушить изменения на GitHub (только с его согласия).
5. Снова запусти `ru-freebuff.ps1` (шаг 3) и проверь маркер новой версии.

## Правила безопасности

- Не удаляй личные файлы пользователя и не меняй его настройки, кроме папки репозитория и файлов Freebuff.
- Не отправляй резервные копии и личные данные в интернет.
- Для работы не нужны права администратора; `sudo` не используй.
- Если чего-то не хватает (нет git, нет папки Freebuff) — реши задачу доступным способом (ZIP-архив, стандартный путь установки)
  и напиши об этом в отчёте.
