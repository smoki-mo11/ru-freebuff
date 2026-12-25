# ru-freebuff.ps1
# Локализация интерфейса Freebuff Desktop на русский язык (кодировка UTF-8).
#
# Скрипт находит локализуемые JS-файлы установленного Freebuff Desktop,
# заменяет английские строки интерфейса на русский перевод и не трогает
# имена переменных, ключи JSON и логику кода.
# Повторный запуск безопасен: уже переведённые строки не заменяются снова.

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

# --- Поиск установленного Freebuff Desktop ---
$resourcesCandidates = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\@codebufffreebuff-desktop\resources'),
    (Join-Path $env:LOCALAPPDATA 'Programs\freebuff-desktop\resources')
)
$resources = $null
foreach ($candidate in $resourcesCandidates) {
    if (Test-Path -LiteralPath (Join-Path $candidate 'orchestrator\orchestrator.js')) {
        $resources = $candidate
        break
    }
}
if (-not $resources) {
    Write-Host "Не найдена установка Freebuff Desktop." -ForegroundColor Red
    exit 1
}

$shippedUiDir          = Join-Path $resources 'orchestrator\ui\assets'
$shippedOrchestrator   = Join-Path $resources 'orchestrator\orchestrator.js'
$bundlesRoot           = Join-Path $env:APPDATA 'Freebuff\orchestrator-bundles'
$backupDir             = Join-Path $env:APPDATA 'Freebuff\ru-freebuff-backup'
$utf8NoBom             = New-Object System.Text.UTF8Encoding($false)

# --- Словарь: английская строка интерфейса ||| русский перевод ---
$dictText = @'
# --- Freebuff Desktop UI (resources/orchestrator/ui/assets/index-*.js) ---
Couldn’t open Freebuff ||| Не удалось открыть Freebuff
Sign in to Freebuff ||| Вход в Freebuff
Try again ||| Повторить
Open browser again ||| Открыть браузер снова
Continue in browser ||| Продолжить в браузере
Copy sign-in link ||| Копировать ссылку для входа
Copied ||| Скопировано
Could not copy the link. ||| Не удалось скопировать ссылку.
Could not start sign-in. ||| Не удалось начать вход.
Could not start sign-in — Freebuff’s local service is not responding. Restart the app. ||| Не удалось начать вход — локальная служба Freebuff не отвечает. Перезапустите приложение.
Freebuff couldn’t open your browser. Copy the sign-in link and paste it into your browser. ||| Freebuff не смог открыть браузер. Скопируйте ссылку для входа и вставьте её в браузер.
Freebuff took too long to load on this connection. ||| Freebuff слишком долго загружается при этом подключении.
Freebuff’s servers didn’t answer this computer in time. Check your connection, then try again. ||| Серверы Freebuff не ответили этому компьютеру вовремя. Проверьте подключение и повторите попытку.
This computer couldn’t look up Freebuff’s servers. Check your internet connection, VPN or DNS settings. ||| Компьютер не смог найти серверы Freebuff. Проверьте подключение к интернету, настройки VPN и DNS.
Something on this computer or network, such as a proxy or an antivirus web shield, is intercepting Freebuff’s secure connection. ||| Что-то на этом компьютере или в сети — например, прокси или веб-щит антивируса — перехватывает защищённое соединение Freebuff.
Your Desktop sign-in has expired. Sign out, then sign in again. ||| Срок входа в приложение истёк. Выйдите из аккаунта и войдите снова.
Loading Freebuff ||| Загрузка Freebuff
Sign out ||| Выйти
Get help ||| Получить помощь
Report the issue ||| Сообщить о проблеме
Join the Discord ||| Присоединиться к Discord
By continuing, you agree to the ||| Продолжая, вы соглашаетесь с
Terms ||| Условиями
 and |||  и
Privacy Policy ||| Политикой конфиденциальности
Native workspace unavailable ||| Локальное рабочее пространство недоступно
connection failed ||| не удалось подключиться
Opening your saved workspace took too long. ||| Открытие сохранённого рабочего пространства заняло слишком много времени.
Close window ||| Закрыть окно
Close ||| Закрыть
Minimize window ||| Свернуть окно
Minimize ||| Свернуть
Maximize window ||| Развернуть окно
Maximize ||| Развернуть
Restore window ||| Восстановить окно
Restore ||| Восстановить
Cancel ||| Отмена
Dark ||| Тёмная
Light ||| Светлая
After rain ||| После дождя
Alpine ||| Альпы
Aurora ||| Аврора
Blossom ||| Цветение
Carbon ||| Карбон
Daybreak ||| Рассвет
Dune ||| Дюна
Dusk ||| Сумерки
Ember ||| Уголёк
Frost ||| Мороз
Graphite ||| Графит
Kanagawa ||| Канагава
Lilac ||| Сирень
Midnight ||| Полночь
Mirage ||| Мираж
Nebula ||| Туманность
Orbit ||| Орбита
Paper ||| Бумага
Peach ||| Персик
Phosphor ||| Фосфор
Seafoam ||| Морская пена
Sherbet ||| Щербет
Tide ||| Прилив
Violet hour ||| Фиолетовый час
Blue Fire ||| Синий огонь
Blue Streak ||| Синяя молния
Gold Fire ||| Золотой огонь
Gold Streak ||| Золотая молния
Orange Fire ||| Оранжевый огонь
Plasma Fire ||| Плазменный огонь
Plasma Streak ||| Плазменная молния
Rainbow Fire ||| Радужный огонь
Rainbow Streak ||| Радужная молния
Streak Fire ||| Огненная серия
White Fire ||| Белый огонь
White Streak ||| Белая молния
Theme IDs must be unique. ||| Идентификаторы тем должны быть уникальными.
Custom theme IDs must start with custom-. ||| Идентификаторы пользовательских тем должны начинаться с custom-.
The selected custom theme is missing from your theme collection. ||| Выбранная пользовательская тема отсутствует в вашей коллекции тем.
Import wallpaper bytes into the local image library before saving this theme. ||| Импортируйте изображение обоев в локальную библиотеку изображений перед сохранением этой темы.
Use a six-digit hex color, such as #759e58. ||| Используйте шестизначный шестнадцатеричный цвет, например #759e58.
Use an imported PNG, JPEG or WebP image, a bundled wallpaper, or a gradient. ||| Используйте импортированное изображение PNG, JPEG или WebP, встроенные обои или градиент.
1M context ||| Контекст 1M
Deep reasoning ||| Глубокое рассуждение
Fast and light ||| Быстрая и лёгкая
Strong all-around ||| Сильная универсальная
Strong reasoning ||| Сильные рассуждения
Smart & Fast ||| Умная и быстрая
Fastest ||| Самая быстрая
Fast ||| Быстрая
Balanced ||| Сбалансированная
Queue ||| Очередь
Reasoning ||| Рассуждаю
Anthropic's most intelligent model ||| Самая умная модель Anthropic
Google flagship ||| Флагман Google
Upstage flagship ||| Флагман Upstage
Via CrofAI ||| Через CrofAI
Novita route — evaluation only ||| Маршрут Novita — только оценка
Stealth model. May change or be withdrawn without notice. ||| Скрытая модель. Может измениться или быть отключена без предупреждения.
Runs on DeepSeek’s own API. ||| Работает на собственном API DeepSeek.
Falls back when busy ||| Переключается при занятости
Anonymous provider retains prompts ||| Анонимный провайдер сохраняет запросы
May use data for AI training ||| Может использовать данные для обучения ИИ
Limited-time trial ||| Временный пробный доступ
Promotional ||| Акция
Temporary price. It goes up when the promotion ends. ||| Временная цена. Она вырастет после окончания акции.
1 per day ||| 1 в день
2 per day ||| 2 в день
A promotional price that goes up when the promotion ends. Open with a US connection or a paid plan. One session a day on every plan. ||| Рекламная цена, которая вырастет после окончания акции. Открывайте через подключение из США или с платным планом. Одна сессия в день на любом плане.
Included with a paid plan (Pro on limited access). Two sessions a day on every plan. ||| Входит в платный план (Pro при ограниченном доступе). Две сессии в день на любом плане.
If its provider is down, DeepSeek V4.1 Flash answers for the rest of the session. ||| Если провайдер недоступен, до конца сессии будет отвечать DeepSeek V4.1 Flash.
On Google flex capacity. If it is down, DeepSeek V4.1 Flash answers for the rest of the session. ||| На гибких мощностях Google. Если они недоступны, до конца сессии будет отвечать DeepSeek V4.1 Flash.
On OpenAI flex capacity, with a standard-tier backup when it’s busy. ||| На гибких мощностях OpenAI, с резервом стандартного уровня при высокой нагрузке.
When it's busy, DeepSeek V4.1 Flash answers instead. ||| При высокой нагрузке вместо неё отвечает DeepSeek V4.1 Flash.
Muse Spark 1.3 replaces Muse Spark 1.2 ||| Muse Spark 1.3 заменяет Muse Spark 1.2
Switch to Muse Spark 1.3 ||| Перейти на Muse Spark 1.3
OpenAI · 2 sessions a day ||| OpenAI · 2 сессии в день
OpenAI flagship · 1 session a day ||| Флагман OpenAI · 1 сессия в день
This model is leaving Freebuff soon. Pick another model to keep working without interruption. ||| Эта модель скоро покинет Freebuff. Выберите другую модель, чтобы работать без перерывов.
Thinking ||| Думаю
Aligning the stars ||| Выравниваю звёзды
Almost having a eureka moment ||| Почти открыл истину
Assembling brilliance ||| Собираю гениальную мысль
Bending spacetime ||| Сгибаю пространство-время
Brainstorming ||| Штурмую идеями
Brewing ideas ||| Завариваю идеи
Calibrating vibes ||| Настраиваю вайб
Channeling genius ||| Призываю гения
Chasing a hunch ||| Иду за догадкой
Climbing back out ||| Выбираюсь обратно
Cogitating ||| Раздумываю
Compiling thoughts ||| Компилирую мысли
Connecting the dots ||| Соединяю точки
Considering everything ||| Учитываю всё
Consulting the archives ||| Консультируюсь с архивом
Consulting the rubber duck ||| Советуюсь с резиновой уточкой
Contemplating the void ||| Созерцаю пустоту
Crossing the t's ||| Перечёркиваю t
Crunching numbers ||| Считаю цифры
Daydreaming productively ||| Продуктивно мечтаю
Debugging reality ||| Отлаживаю реальность
Defragmenting ||| Дефрагментирую
Deliberating ||| Взвешиваю
Discombobulating ||| Сбиваю с толку
Distilling ||| Дистиллирую
Doing brain push-ups ||| Разминаю мозг
Doing the math ||| Считаю
Doodling in the margins ||| Рисую на полях
Dotting the i's ||| Ставлю точки над i
Double-checking the math ||| Перепроверяю расчёты
Extrapolating ||| Экстраполирую
Feeding the hamsters ||| Кормлю хомячков
Finding the plot again ||| Снова ищу сюжет
Flexing neurons ||| Напрягаю нейроны
Following a hunch ||| Следую за догадкой
Gathering thoughts ||| Собираю мысли
Getting buff ||| Набираю форму
Going down a rabbit hole ||| Ныряю в кроличью нору
Hatching a plan ||| Вынашиваю план
Herding cats ||| Собираю котов в кучу
Herding thoughts ||| Собираю мысли в кучу
Hypothesizing ||| Строю гипотезы
Innovating ||| Изобретаю
Juggling ideas ||| Жонглирую идеями
Letting it cook ||| Даю мысли дозреть
Looking at it sideways ||| Смотрю сбоку
Losing the plot, briefly ||| Ненадолго теряю сюжет
Loudly confident ||| Громко уверен
Making it make sense ||| Придаю смысл
Mapping the maze ||| Чертю лабиринт
Marinating ||| Мариную
Measuring twice ||| Меряю дважды
Mulling it over ||| Обдумываю
Noodling ||| Мудрю
Optimizing the optimizer ||| Оптимизирую оптимизатор
Overthinking it a little ||| Слегка перемудриваю
Overthinking it a lot ||| Сильно перемудриваю
Pacing the room ||| Меряю комнату шагами
Percolating ||| Процеживаю
Philosophizing ||| Философствую
Polishing ideas ||| Шлифую идеи
Pondering ||| Размышляю
Putting on the thinking cap ||| Надеваю шапочку мыслителя
Quietly confident ||| Тихо уверен
Reading between the lines ||| Читаю между строк
Rearranging neurons ||| Перестраиваю нейроны
Reasoning an absurd amount ||| Рассуждаю до абсурда
Reconsidering everything ||| Пересматриваю всё
Refactoring the universe ||| Рефакторю вселенную
Rethinking the box ||| Переосмысливаю коробку
Ruminating ||| Раздумываю
Rummaging for ideas ||| Роюсь в поисках идей
Scheming, benignly ||| Строю безобидные планы
Sharpening pencils ||| Точу карандаши
Shifting paradigms ||| Меняю парадигмы
Spinning up the hamster wheel ||| Раскручиваю колесо хомячка
Squinting at the problem ||| Прищурившись, смотрю на задачу
Staring out the window ||| Смотрю в окно
Stroking an imaginary beard ||| Поглаживаю воображаемую бороду
Summoning wisdom ||| Призываю мудрость
Sweating the details ||| Вымеряю детали
Synthesizing ||| Синтезирую
Taking the scenic route ||| Иду живописным путём
Thinking deeply ||| Глубоко думаю
Thinking for two ||| Думаю за двоих
Thinking in four dimensions ||| Думаю в четырёх измерениях
Thinking inside the box ||| Думаю в коробке
Thinking outside the box ||| Думаю вне коробки
Thinking very hard ||| Очень усердно думаю
Tracing the threads ||| Распутываю нити
Turning it off and on again ||| Выключаю и снова включаю
Turning it over ||| Верчу мысль так и сяк
Unscrambling ||| Расшифровываю
Untangling the spaghetti ||| Распутываю спагетти
Untangling the yarn ||| Распутываю пряжу
Untying knots ||| Развязываю узлы
Warming up the synapses ||| Разогреваю синапсы
Weighing more options ||| Взвешиваю больше вариантов
Weighing options ||| Взвешиваю варианты
Wrangling tokens ||| Упорядочиваю токены
but why? ||| но почему?
what if? ||| а что если?
Unlock by referring friends ||| Разблокируйте, пригласив друзей
# --- Freebuff Desktop orchestrator (resources/orchestrator/orchestrator.js) ---
Restart Freebuff. ||| Перезапустите Freebuff.
Quit Freebuff. ||| Завершите работу Freebuff.
Could not reach Freebuff. ||| Не удалось связаться с Freebuff.
Can't reach Freebuff ||| Не удалось связаться с Freebuff
Freebuff could not answer. ||| Freebuff не смог ответить.
Freebuff could not remove this worktree. ||| Freebuff не смог удалить это рабочее дерево.
Another copy of Freebuff is running ||| Запущена другая копия Freebuff
Another copy of Freebuff had your profile open ||| Другая копия Freebuff использовала ваш профиль
Desktop cannot read its profile ||| Приложение не может прочитать свой профиль
Desktop's profile is damaged ||| Профиль приложения повреждён
Desktop's profile is healthy ||| Профиль приложения в порядке
Desktop reset a damaged profile ||| Приложение сбросило повреждённый профиль
Desktop state cannot be read ||| Не удалось прочитать состояние приложения
Desktop folder was disconnected ||| Папка приложения была отключена
Desktop is not connected ||| Приложение не подключено
Desktop session changed ||| Сессия приложения изменилась
Desktop tool failed ||| Инструмент приложения завершился с ошибкой
Open this local project in Desktop first ||| Сначала откройте этот локальный проект в приложении
Open the signed-in Desktop workspace first ||| Сначала откройте рабочее пространство после входа в приложение
Open the hosted workspace first ||| Сначала откройте размещённое рабочее пространство
Open the enrolled project first ||| Сначала откройте подключённый проект
Update Desktop to create a project ||| Обновите приложение, чтобы создать проект
Update Freebuff Desktop to fork shared chats. ||| Обновите Freebuff Desktop, чтобы создавать копии общих чатов.
Project changed while opening it. Try again. ||| Проект изменился во время открытия. Повторите попытку.
Project closed ||| Проект закрыт
Project failed to load ||| Не удалось загрузить проект
Project profile report failed ||| Не удалось построить отчёт о проекте
Workspace changed ||| Рабочее пространство изменилось
Chat is no longer available ||| Чат больше недоступен
Chat owner changed ||| Владелец чата изменился
Another chat transfer is in progress ||| Идёт перенос другого чата
Thread is not open on the desktop ||| Чат не открыт в приложении
This chat belongs to another project ||| Этот чат принадлежит другому проекту
This chat is moving. Fork it once the move finishes. ||| Этот чат перемещается. Создайте его копию после завершения переноса.
This chat was deleted ||| Этот чат удалён
This conversation is no longer available. Nothing was started. ||| Этот диалог больше недоступен. Ничего не запущено.
This local project changed. Restart Desktop to refresh local history. ||| Этот локальный проект изменился. Перезапустите приложение, чтобы обновить локальную историю.
This folder is disconnected. Choose Open local folder to reconnect it, then retry. ||| Эта папка отключена. Выберите «Открыть локальную папку», чтобы подключить её, и повторите попытку.
This folder is disconnected. Choose Open local folder to reconnect it. ||| Эта папка отключена. Выберите «Открыть локальную папку», чтобы подключить её.
This folder is disconnected. Reconnect it and retry. ||| Эта папка отключена. Подключите её снова и повторите попытку.
This folder is not connected ||| Эта папка не подключена
This folder already belongs to a project. Open that project instead. ||| Эта папка уже принадлежит проекту. Откройте этот проект.
The enrolled folder changed. Approve it again in Desktop. ||| Подключённая папка изменилась. Подтвердите её снова в приложении.
The device enrollment changed. Reconnect this folder. ||| Настройки подключения устройства изменились. Подключите эту папку снова.
The local folder changed. Choose it again to approve access. ||| Локальная папка изменилась. Выберите её снова, чтобы разрешить доступ.
The local folder connection changed ||| Подключение к локальной папке изменилось
This project has no profile yet. ||| У этого проекта ещё нет профиля.
This project folder has no saved approval to connect its chats ||| Для этой папки проекта нет сохранённого разрешения на подключение чатов
This sign-in has ended. Start a new sign-in to get another link. ||| Вход завершён. Начните новый вход, чтобы получить новую ссылку.
This sign-in has ended. Start again. ||| Вход завершён. Начните заново.
This sign-in link has expired. Start again from the app. ||| Срок ссылки для входа истёк. Начните снова из приложения.
This sign-in link is incomplete ||| Ссылка для входа неполная
Sign-in link expired ||| Срок ссылки для входа истёк
Sign-in was restarted. ||| Вход был перезапущен.
Sign in to Desktop first ||| Сначала войдите в приложение
Sign in first ||| Сначала войдите
Sign in to answer. ||| Войдите, чтобы ответить.
Sign in to send feedback. ||| Войдите, чтобы отправить отзыв.
Sign in to sync skills. ||| Войдите, чтобы синхронизировать навыки.
The ChatGPT sign-in code expired. Start again. ||| Код входа ChatGPT истёк. Начните заново.
This sign-in did not come from a request Freebuff made. Nothing was changed. ||| Этот вход не был запрошен Freebuff. Ничего не изменено.
Cloud requires a signed-in Freebuff session ||| Облако требует активного входа в Freebuff
Cloud chats use Freebuff models ||| В облачных чатах используются модели Freebuff
Cloud currently runs on hosted Freebuff sessions only ||| Облако сейчас работает только на размещённых сессиях Freebuff
A file was locked by another program ||| Файл заблокирован другой программой
Another program held a file Freebuff needed. Antivirus scanners and OneDrive sync are the usual cause on Windows. ||| Другая программа заняла файл, нужный Freebuff. Обычно на Windows это антивирус или синхронизация OneDrive.
Check your antivirus quarantine and restore any Freebuff files. ||| Проверьте карантин антивируса и восстановите файлы Freebuff.
Add an antivirus exclusion for Freebuff and your project folders. ||| Добавьте Freebuff и папки проектов в исключения антивируса.
The app window's settings files are damaged ||| Файлы настроек окна приложения повреждены
Some of Desktop's own files are missing ||| Некоторые файлы приложения отсутствуют
Two profiles claim the same project folder ||| Два профиля указывают на одну и ту же папку проекта
No profile saved yet ||| Профиль ещё не сохранён
No skills are installed, so there is nothing to load. ||| Навыки не установлены, загружать нечего.
No MCP servers are connected and approved. ||| Нет подключённых и одобренных серверов MCP.
No tools are available. ||| Нет доступных инструментов.
The new project did not connect ||| Новый проект не подключился
The new project folder changed ||| Папка нового проекта изменилась
Reconnect this folder in Desktop before switching branches. ||| Подключите эту папку в приложении снова, прежде чем переключать ветки.
Reconnect this local folder before opening its tools ||| Подключите эту локальную папку снова, прежде чем открывать её инструменты
Reconnecting this folder when the connection is available. ||| Папка подключится снова, когда появится соединение.
Re-link the chat to its own worktree. ||| Заново привяжите чат к его рабочему дереву.
Chat databases open ||| Базы данных чатов открыты
Open the hosts file as an administrator and delete those lines. ||| Откройте файл hosts от имени администратора и удалите эти строки.
Your hosts file redirects Freebuff ||| Ваш файл hosts перенаправляет Freebuff
A firewall, VPN or antivirus web shield may be interrupting it. Allow freebuff.com and codebuff.com. ||| Это может прерывать брандмауэр, VPN или веб-щит антивируса. Разрешите freebuff.com и codebuff.com.
A firewall, VPN or proxy is blocking it. Allow freebuff.com and codebuff.com. ||| Это блокирует брандмауэр, VPN или прокси. Разрешите freebuff.com и codebuff.com.
On a work network, ask IT to exempt freebuff.com and codebuff.com from TLS inspection. ||| В рабочей сети попросите ИТ-отдел исключить freebuff.com и codebuff.com из проверки TLS.
Choose a local project folder ||| Выберите локальную папку проекта
Choose a local project ||| Выберите локальный проект
Choose a local project and chat ||| Выберите локальный проект и чат
Choose a project from local history ||| Выберите проект из локальной истории
Choose a project from the workspace ||| Выберите проект из рабочего пространства
Choose a project in the native folder picker ||| Выберите проект в системном окне выбора папки
Choose a browser profile ||| Выберите профиль браузера
Choose a local directory ||| Выберите локальную папку
Enter a command or a URL. ||| Введите команду или URL.
Something went wrong (the page crashed) ||| Что-то пошло не так (страница аварийно завершилась)
This page failed to load ||| Не удалось загрузить эту страницу
This page needs a reload (a translator rewrote it) ||| Эту страницу нужно перезагрузить (её изменил переводчик)
Browser tab did not attach within 15 seconds. Open the Desktop browser panel and retry. ||| Вкладка браузера не подключилась за 15 секунд. Откройте панель браузера в приложении и повторите попытку.
Open a new tab to change its profile or private mode. ||| Откройте новую вкладку, чтобы изменить её профиль или режим инкогнито.
Unknown browser profile. ||| Неизвестный профиль браузера.
The screen driver stopped responding, so it was restarted. Try again. ||| Драйвер экрана перестал отвечать, поэтому его перезапустили. Повторите попытку.
The dev server process exited. ||| Процесс сервера разработки завершился.
The session ended before this response completed. Partial progress has been preserved. ||| Сессия завершилась до окончания ответа. Частичный прогресс сохранён.
The new message is too large. Send a smaller excerpt or attach a file instead. ||| Новое сообщение слишком большое. Отправьте меньший фрагмент или прикрепите файл.
The image is taking too long to generate. Try again later. ||| Изображение генерируется слишком долго. Повторите попытку позже.
The integration call failed. Try again. ||| Вызов интеграции завершился ошибкой. Повторите попытку.
The approval dialog was not answered in time. ||| Окно подтверждения не получило ответ вовремя.
The copied chat has no Git history. Try again. ||| У скопированного чата нет истории Git. Повторите попытку.
The copied chat was incomplete. Try again. ||| Скопированный чат неполный. Повторите попытку.
The review was cancelled. ||| Проверка отменена.
The project plan is ready for approval. ||| План проекта готов к утверждению.
The leftover lock is removed. Git works in this folder again. ||| Оставшаяся блокировка удалена. Git снова работает в этой папке.
A half-written profile file was left behind ||| Остался недописанный файл профиля
A ChatGPT provider has no key or endpoint to change. Sign in with ChatGPT again to replace its sign-in. ||| У провайдера ChatGPT нет ключа или адреса для изменения. Войдите в ChatGPT снова, чтобы заменить данные входа.
BYOK provider rate limit reached (HTTP 429). Wait, then retry the task. ||| Достигнут лимит запросов провайдера BYOK (HTTP 429). Подождите и повторите задачу.
BYOK provider rejected the API key (HTTP 401). Check or replace the key. ||| Провайдер BYOK отклонил API-ключ (HTTP 401). Проверьте или замените ключ.
BYOK provider stream failed ||| Поток провайдера BYOK прервался
BYOK credential reference belongs to a different connection ||| Ссылка на учётные данные BYOK относится к другому подключению
Reopen Model Providers to sign in with Google. ||| Откройте раздел «Провайдеры моделей» снова, чтобы войти через Google.
This wallpaper cannot be imported. ||| Эти обои невозможно импортировать.
Choose a valid static wallpaper image no larger than 2560 pixels. ||| Выберите подходящее статичное изображение обоев размером не более 2560 пикселей.
Choose a wallpaper referenced by a saved desktop theme. ||| Выберите обои, указанные в сохранённой теме приложения.
Settings file is not valid JSON ||| Файл настроек содержит некорректный JSON
Settings response too large ||| Ответ с настройками слишком большой
Invalid settings response ||| Некорректный ответ с настройками
Session balance read failed ||| Не удалось прочитать баланс сессии
Failed to fetch the chat response. ||| Не удалось получить ответ чата.
Failed to apply patch. ||| Не удалось применить патч.
The operation was aborted ||| Операция прервана
The operation was aborted. ||| Операция прервана.
Connection was closed while opening. ||| Соединение закрылось во время открытия.
Connection lost while action was in flight ||| Соединение потеряно во время выполнения действия
Connection cancelled. ||| Соединение отменено.
Not connected ||| Не подключено
Not a folder ||| Это не папка
This thread moved on while it was being compacted. Try again. ||| Этот чат изменился во время сжатия. Повторите попытку.
This variable no longer exists. Refresh the list. ||| Эта переменная больше не существует. Обновите список.
This file no longer exists ||| Этот файл больше не существует
This file is no longer in the changes list ||| Этот файл больше не в списке изменений
This folder cannot connect its chats from here ||| Эта папка не может подключить свои чаты отсюда
This session has no working directory. ||| У этой сессии нет рабочей папки.
This proposal is no longer on offer. ||| Это предложение больше недоступно.
This proposal is already being accepted. ||| Это предложение уже принимается.
'@

$pairs = New-Object System.Collections.Generic.List[object]
foreach ($line in ($dictText -split "\r?\n")) {
    if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith('#')) { continue }
    $idx = $line.IndexOf(' ||| ')
    if ($idx -lt 0) { continue }
    $en = $line.Substring(0, $idx)
    $ru = $line.Substring($idx + 5)
    if ($en.Length -gt 0 -and $ru.Length -gt 0) {
        $pairs.Add(@($en, $ru))
    }
}

function Update-JsStrings {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        Write-Host "  пропущено (нет файла): $Path" -ForegroundColor DarkGray
        return $false
    }

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $offset = if ($hasBom) { 3 } else { 0 }
    $text = $utf8NoBom.GetString($bytes, $offset, $bytes.Length - $offset)

    $changed = $false
    foreach ($pair in $pairs) {
        $from = '"' + $pair[0] + '"'
        if ($text.IndexOf($from, [System.StringComparison]::Ordinal) -ge 0) {
            $to = '"' + $pair[1] + '"'
            $updated = $text.Replace($from, $to)
            if ($updated -cne $text) {
                $text = $updated
                $changed = $true
            }
        }
    }

    if (-not $changed) {
        Write-Host "  без изменений: $Path" -ForegroundColor DarkGray
        return $false
    }

    if (-not (Test-Path -LiteralPath $backupDir)) {
        New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    }
    $backupPath = Join-Path $backupDir (([System.IO.Path]::GetFileName($Path)) + '.orig')
    Copy-Item -LiteralPath $Path -Destination $backupPath -Force

    [System.IO.File]::WriteAllText($Path, $text, $utf8NoBom)
    Write-Host "  переведён: $Path" -ForegroundColor Green
    return $true
}

# --- Локализация веб-интерфейса (hosted workspace, файл app.asar) ---
$webDictText = @'
# ru-freebuff: словарь веб-интерфейса Freebuff (EN ||| RU)
# --- Общие кнопки и элементы ---
New chat ||| Новый чат
Chats ||| Чаты
New project ||| Новый проект
New section ||| Новый раздел
New thread ||| Новый чат
New tab ||| Новая вкладка
New page ||| Новая страница
Search ||| Поиск
Search chats ||| Поиск по чатам
Search items ||| Поиск по элементам
Search settings ||| Поиск по настройкам
Search shortcuts ||| Поиск по горячим клавишам
Search integrations ||| Поиск интеграций
Search repositories ||| Поиск репозиториев
Find ||| Найти
Find in chat ||| Найти в чате
Find files ||| Найти файлы
Filter ||| Фильтр
Filter files ||| Фильтр файлов
Filter results ||| Фильтр результатов
Retry ||| Повторить
Try again ||| Попробовать снова
Cancel ||| Отмена
Close ||| Закрыть
Close page ||| Закрыть страницу
Close search ||| Закрыть поиск
Close find ||| Закрыть поиск
Close image ||| Закрыть изображение
Close editor ||| Закрыть редактор
Close sidebar ||| Закрыть боковую панель
Close session ||| Закрыть сессию
Close window ||| Закрыть окно
Close feedback ||| Закрыть отзыв
Close update dialog ||| Закрыть окно обновления
Close legacy projects ||| Закрыть старые проекты
Close new project ||| Закрыть новый проект
Close custom MCP ||| Закрыть свой MCP
Close custom snooze ||| Закрыть выбор отложенного времени
Close Lab preview ||| Закрыть предпросмотр лаборатории
Done ||| Готово
Copied ||| Скопировано
Copy ||| Копировать
Copy code ||| Копировать код
Copy link ||| Копировать ссылку
Copy link ||| Копировать ссылку
Copy message ||| Копировать сообщение
Copy picture ||| Копировать изображение
Copy email address ||| Копировать адрес почты
Copy invite link ||| Копировать ссылку-приглашение
Copy install command ||| Копировать команду установки
Copy as Markdown ||| Копировать как Markdown
Copy is not available here. ||| Копирование здесь недоступно.
Copy a legacy project ||| Копировать старый проект
Link copied ||| Ссылка скопирована
Command copied ||| Команда скопирована
Install command copied ||| Команда установки скопирована
Already copying… ||| Уже копируется…
Delete ||| Удалить
Delete forever ||| Удалить навсегда
Delete account ||| Удалить аккаунт
Delete section ||| Удалить раздел
Delete site ||| Удалить сайт
Remove ||| Убрать
Preview ||| Предпросмотр
Open ||| Открыть
Open link ||| Открыть ссылку
Open copy ||| Открыть копию
Open chats ||| Открытые чаты
Open tabs ||| Открытые вкладки
Open & sign in ||| Открыть и войти
Open as artifact ||| Открыть как артефакт
Open your walkthrough in Rill ||| Открыть обзор в Rill
Save ||| Сохранить
Saved ||| Сохранено
Rename ||| Переименовать
Edit ||| Изменить
Edit prompt ||| Изменить запрос
Add ||| Добавить
Add account ||| Добавить аккаунт
Add card ||| Добавить карточку
Add model ||| Добавить модель
Add project ||| Добавить проект
Add repository ||| Добавить репозиторий
Add to dictionary ||| Добавить в словарь
Add credits ||| Пополнить баланс
Add custom MCP ||| Добавить свой MCP
Add your own repository ||| Добавить свой репозиторий
Add a message to the queue… ||| Добавить сообщение в очередь…
Continue ||| Продолжить
Continue on web ||| Продолжить в браузере
Continue in Desktop ||| Продолжить в приложении
Back ||| Назад
Back to latest ||| К последнему
Back in my day ||| В моё время
Next ||| Далее
Previous ||| Назад
Next match ||| Следующее совпадение
Previous match ||| Предыдущее совпадение
More ||| Ещё
Show more ||| Показать больше
Show less ||| Показать меньше
Show all models ||| Показать все модели
Hide other models ||| Скрыть другие модели
Expand ||| Развернуть
Collapse ||| Свернуть
Expand sidebar ||| Развернуть боковую панель
Collapse sidebar ||| Свернуть боковую панель
Expand left sidebar ||| Развернуть левую панель
Collapse left sidebar ||| Свернуть левую панель
Expand checklist ||| Развернуть список
Collapse checklist ||| Свернуть список
Hide checklist ||| Скрыть список
Hide ||| Скрыть
Hide card ||| Скрыть карточку
Hide trace ||| Скрыть трассировку
Dismiss ||| Скрыть
Dismiss ad ||| Скрыть рекламу
Dismiss mission ||| Скрыть задание
Dismiss policy update ||| Скрыть обновление правил
Select ||| Выбрать
Selected ||| Выбрано
Clear all ||| Очистить всё
Clear search ||| Очистить поиск
Clear selection ||| Снять выделение
Collapsed ||| Свёрнуто
Share ||| Поделиться
Download ||| Скачать
Download file ||| Скачать файл
Download desktop ||| Скачать приложение
Download Desktop ||| Скачать приложение
Download the app ||| Скачать приложение
Download for ||| Скачать для
Download for mobile ||| Скачать для телефона
Download manually ||| Скачать вручную
Download Freebuff for mobile ||| Скачать Freebuff для телефона
Download started ||| Загрузка началась
Other downloads ||| Другие загрузки
Preparing download… ||| Подготовка загрузки…
Upload ||| Загрузить
Upload cancelled ||| Загрузка отменена
Uploading ||| Загрузка…
Upload failed. Try again. ||| Не удалось загрузить. Попробуйте снова.
Upload interrupted. Try again. ||| Загрузка прервана. Попробуйте снова.
Upload timed out. Try again. ||| Время загрузки истекло. Попробуйте снова.
Cancel upload ||| Отменить загрузку
Send ||| Отправить
Send now ||| Отправить сейчас
Send feedback ||| Отправить отзыв
Send to agent ||| Отправить агенту
Release to send ||| Отпустите, чтобы отправить
Submit ||| Отправить
Install ||| Установить
Install now ||| Установить
Install Freebuff ||| Установить Freebuff
Install when idle ||| Установить, когда не занято
Installation ||| Установка
Get the app ||| Скачать приложение
Get the mobile app ||| Скачать приложение для телефона
Get desktop ||| Скачать приложение
Get Freebuff ||| Скачать Freebuff
Get Freebuff for your phone ||| Скачать Freebuff для телефона
Get Freebuff on your phone ||| Скачать Freebuff на телефон
Get the iPhone app ||| Скачать приложение для iPhone
Update ||| Обновить
Update Freebuff Desktop to fork chats in their own worktree. ||| Обновите Freebuff Desktop, чтобы ответвлять чаты в отдельной рабочей копии.
Update Freebuff Desktop to fork shared chats. ||| Обновите Freebuff Desktop, чтобы ответвлять общие чаты.
Update Freebuff Desktop to download this file. ||| Обновите Freebuff Desktop, чтобы скачать этот файл.
Check for updates ||| Проверить обновления
Retry image ||| Повторить загрузку изображения
Reload preview ||| Обновить предпросмотр
Reload ||| Обновить
Undo ||| Отменить
Redo ||| Повторить
Replace ||| Заменить
Paste ||| Вставить
Pause ||| Пауза
Stop ||| Остановить
Stop response ||| Остановить ответ
Stop ||| Стоп
Resume queue ||| Возобновить очередь
Start ||| Запустить
Run ||| Запустить
Continue ||| Продолжить
Skip ||| Пропустить
Confirm ||| Подтвердить
Accept ||| Принять
Approve ||| Одобрить
Enable ||| Включить
Disable ||| Отключить
Turn on ||| Включить
Off ||| Выкл.
On ||| Вкл.
Default ||| По умолчанию
Custom ||| Свой
Customize ||| Настроить
Customized ||| Настроено
Custom presets ||| Свои наборы
Auto ||| Авто
Automatic ||| Автоматически
Automatic (remote default) ||| Автоматически (по умолчанию удалённо)
Full ||| Полный
None ||| Нет
All ||| Все
Other ||| Другое
More ||| Подробнее
Details ||| Подробности
Overview ||| Обзор
General ||| Общие
Advanced ||| Дополнительно
Continue ||| Далее
Got it. ||| Понятно.
Got it. We won't ask again. ||| Понятно. Больше не спросим.
Not now ||| Не сейчас
Don’t show again ||| Больше не показывать
Learn more ||| Подробнее
See plans ||| Посмотреть тарифы
Upgrade ||| Улучшить тариф
Explore more ||| Смотреть ещё
Explore Freebuff ||| Смотреть Freebuff
Show more ads ||| Показать больше рекламы
Load more ads ||| Загрузить ещё рекламу
Get started ||| Начало работы
Get started with Desktop ||| Начало работы с приложением
Get started with Freebuff Desktop ||| Начало работы с Freebuff Desktop
Start ||| Начало
Start building ||| Начать создавать
Start a project ||| Начать проект
Start from a template ||| Начать с шаблона
Start implementation ||| Начать реализацию
Start browsing ||| Начать просмотр
Start a new session and send ||| Начать новую сессию и отправить
Let’s get building. ||| Начнём создавать.
Let’s get it ||| Начнём
Let’s rock ||| Поехали
# --- Боковая панель и аккаунт ---
Daily hours ||| Часы за день
Session remaining ||| Осталось сессии
All caught up ||| Всё просмотрено
Working ||| Работает
Settled ||| Завершено
Settled section ||| Раздел «Завершено»
Active ||| Активные
Active chats ||| Активные чаты
Pinned ||| Закреплённые
Snoozed ||| Отложенные
Archived ||| Архив
Archive ||| В архив
Archive chat ||| Архивировать чат
Archive project ||| Архивировать проект
Archive project… ||| Архивировать проект…
Unarchive ||| Вернуть из архива
Snooze ||| Отложить
Unsnooze ||| Вернуть из отложенных
Restore ||| Восстановить
Move to active ||| Вернуть в активные
Move ||| Переместить
Create ||| Создать
Create project ||| Создать проект
Create a project ||| Создайте проект
Creating project… ||| Создание проекта…
Creating the new project… ||| Создание нового проекта…
Send your first message ||| Отправьте первое сообщение
Get the mobile app ||| Приложение для телефона
Unlock custom themes ||| Откройте свои темы
Account ||| Аккаунт
Account menu ||| Меню аккаунта
Account changed ||| Аккаунт изменён
Your account changed. Sign in again. ||| Аккаунт изменён. Войдите снова.
Your account changed. Reopen Freebuff Desktop and sign in again. ||| Аккаунт изменён. Откройте Freebuff Desktop заново и войдите.
Your account changed. Reopen Freebuff Desktop. ||| Аккаунт изменён. Откройте Freebuff Desktop заново.
Use the account you just signed in with. ||| Используйте аккаунт, в который только что вошли.
Sign in ||| Войти
Sign out ||| Выйти
Sign-in methods ||| Способы входа
Open & sign in ||| Открыть и войти
Add account ||| Добавить аккаунт
Account deletion is in progress ||| Удаление аккаунта выполняется
Delete account ||| Удалить аккаунт
Your account is suspended ||| Ваш аккаунт заблокирован
Email support ||| Поддержка по почте
Email ||| Почта
Name ||| Имя
Project name ||| Название проекта
Folder name ||| Название папки
File name ||| Имя файла
Title ||| Заголовок
Subtitle ||| Подзаголовок
Caption ||| Подпись
Description ||| Описание
Message ||| Сообщение
Messages ||| Сообщения
Your message ||| Ваше сообщение
Comment ||| Комментарий
Reply ||| Ответить
Quote ||| Цитировать
Forward ||| Переслать
Copy message ||| Копировать сообщение
Edit ||| Редактировать
More ||| Ещё
Settings ||| Настройки
Full settings ||| Все настройки
Interface size ||| Размер интерфейса
Appearance ||| Оформление
Theme ||| Тема
Color themes ||| Цветовые темы
Dark ||| Тёмная
Light ||| Светлая
System ||| Системная
Font ||| Шрифт
Zoom ||| Масштаб
Zoom out ||| Уменьшить
Zoom in ||| Увеличить
Notifications ||| Уведомления
Auto-archive chats ||| Автоархивация чатов
Auto-archive cloud chats after ||| Автоархивация облачных чатов через
Auto-archive settings unavailable ||| Настройки автоархивации недоступны
Keyboard shortcuts ||| Горячие клавиши
Navigation ||| Навигация
Custom MCP ||| Свой MCP
MCP name ||| Имя MCP
Import setup ||| Импортировать настройки
Import your setup ||| Импортировать ваши настройки
Import ||| Импорт
Import again ||| Импортировать снова
Import results ||| Результаты импорта
Imported ||| Импортировано
Already imported ||| Уже импортировано
Setup imported ||| Настройки импортированы
Import browser data ||| Импортировать данные браузера
Browser data ||| Данные браузера
Browser settings ||| Настройки браузера
Browser menu ||| Меню браузера
Browser ||| Браузер
Connected apps ||| Подключённые приложения
Connect ||| Подключить
Connect GitHub ||| Подключить GitHub
Connect to GitHub… ||| Подключить GitHub…
Connect your apps ||| Подключите приложения
Disconnect ||| Отключить
Reconnect ||| Переподключиться
Reconnect folder ||| Переподключить папку
Connect folder ||| Подключить папку
Disconnect local folder ||| Отключить локальную папку
Reconnect folder ||| Переподключить папку
Not connected ||| Не подключено
Connected ||| Подключено
Connected just now ||| Подключено только что
Connect it in Settings → Model Providers. ||| Подключите его в меню «Настройки → Поставщики моделей».
Your providers ||| Ваши поставщики
Your provider ||| Ваш поставщик
API key ||| API-ключ
API keys ||| API-ключи
Anthropic API key ||| API-ключ Anthropic
Secrets ||| Секреты
Sign-in methods ||| Способы входа
Authentication ||| Аутентификация
People with access ||| Доступ у пользователей
Owner ||| Владелец
Full access ||| Полный доступ
Can edit ||| Может редактировать
Only people invited ||| Только приглашённые
Invite ||| Пригласить
Invite a friend ||| Пригласить друга
Invite friends ||| Пригласить друзей
Invite friends, earn rewards ||| Приглашайте друзей и получайте награды
Friend’s email ||| Почта друга
Copy invite link ||| Копировать ссылку-приглашение
See your referrals ||| Ваши приглашения
Rewards ||| Награды
See all rewards ||| Все награды
Earn ||| Заработать
Earn, admin only ||| Заработок, только для админов
Advertise ||| Реклама
Advertise with Freebuff ||| Реклама на Freebuff
Ad options ||| Параметры рекламы
Advertiser ||| Рекламодатель
Ads ||| Реклама
Sponsored ||| Спонсор
Sponsored by ||| Спонсор
Sponsored skills ||| Спонсорские навыки
Sponsored proposal ||| Спонсорское предложение
Sponsored task ||| Спонсорское задание
Ads Lab ||| Лаборатория рекламы
Agentic Ads Lab ||| Лаборатория агентной рекламы
Agentic Ads Lab preview ||| Предпросмотр лаборатории агентной рекламы
Campaign ||| Кампания
Campaigns ||| Кампании
Change campaign ||| Сменить кампанию
Budget ||| Бюджет
Plans ||| Тарифы
Models and pricing ||| Модели и цены
See plans ||| Посмотреть тарифы
Upgrade ||| Улучшить
Wallet ||| Кошелёк
Add credits ||| Пополнить баланс
Payment cards ||| Платёжные карточки
Payment card ||| Платёжная карточка
Disconnect your cards ||| Отключить карточки
Confirm disconnecting your cards ||| Подтвердите отключение карточек
Couldn’t load your cards. ||| Не удалось загрузить карточки.
Auto top-up ||| Автопополнение
Automatic top-up ||| Автоматическое пополнение
Monthly ||| Ежемесячно
Daily ||| Ежедневно
Hours ||| Часы
Hours balances ||| Баланс часов
Billing interval ||| Период оплаты
Billing interval changes are not available yet ||| Смена периода оплаты пока недоступна
Daily limit reached ||| Дневной лимит исчерпан
Daily hours ||| Часы за день
Best price ||| Лучшая цена
Premium ||| Премиум
Ultra ||| Ультра
Free ||| Бесплатно
Free and unlimited. ||| Бесплатно и без ограничений.
Limited ||| Ограничено
Limits ||| Лимиты
Storage ||| Хранилище
Total ||| Итого
Order ||| Заказ
History ||| История
Receipts ||| Чеки
Support ||| Поддержка
Feedback ||| Отзыв
Send feedback ||| Отправить отзыв
Report issue or feature ||| Сообщить о проблеме или предложить идею
Docs ||| Документация
Blog ||| Блог
Community ||| Сообщество
Join our Discord ||| Вступить в Discord
Discord ||| Discord
Join the Discord ||| Вступить в Discord
Show in Discord status ||| Показывать в статусе Discord
About Show in Discord status ||| О показе в статусе Discord
Notion ||| Notion
Slack ||| Slack
Linear ||| Linear
Stripe ||| Stripe
Supabase ||| Supabase
Sentry ||| Sentry
Vercel ||| Vercel
Gmail ||| Gmail
Google Calendar ||| Google Календарь
Google Drive ||| Google Диск
Outlook ||| Outlook
Product Hunt ||| Product Hunt
Unsplash ||| Unsplash
Cloudflare ||| Cloudflare
GitHub ||| GitHub
Linux ||| Linux
Windows ||| Windows
Mac ||| Mac
Android ||| Android
iOS ||| iOS
Mobile ||| Телефон
Mobile app ||| Приложение для телефона
Desktop app ||| Приложение для компьютера
Freebuff CLI ||| Freebuff CLI
Freebuff Cloud ||| Freebuff Cloud
Freebuff Web ||| Freebuff Web
Freebuff Sites ||| Freebuff Sites
Freebuff on GitHub ||| Freebuff на GitHub
Freebuff home ||| Главная Freebuff
Freebuff address ||| Адрес Freebuff
Developer API ||| API для разработчиков
Developers ||| Разработчикам
Developer tools ||| Инструменты разработчика
Documentation ||| Документация
Terms ||| Условия
Privacy ||| Конфиденциальность
# --- Чат и ввод сообщений ---
Code ||| Код
Chat ||| Чат
Explore Code ||| Обзор кода
Explore Chat ||| Обзор чата
Powerful ||| Мощная
Balanced ||| Сбалансированная
Local ||| Локально
Cloud ||| Облако
Remote ||| Удалённо
This computer ||| Этот компьютер
Another computer ||| Другой компьютер
Model ||| Модель
Models ||| Модели
Model and reasoning ||| Модель и рассуждения
Choose model ||| Выбрать модель
Choose a model that supports images. ||| Выберите модель, которая поддерживает изображения.
Choose a model that supports images, then resume the queue. ||| Выберите модель, которая поддерживает изображения, затем возобновите очередь.
No models are available for this harness yet. ||| Для этого инструмента пока нет доступных моделей.
Harness ||| Среда запуска
Agent ||| Агент
Agent working ||| Агент работает
Ask agent ||| Спросить агента
Ask Freebuff ||| Спросить Freebuff
Ask Freebuff… ||| Спросить Freebuff…
Ask anything. ||| Спросите что угодно.
Ask your coworker… e.g. summarise my unread email ||| Спросите коллегу… например, кратко перескажи непрочитанную почту
What can I help build? ||| Что помочь создать?
How can I help? ||| Чем помочь?
Describe the app or website you want to build… ||| Опишите приложение или сайт, который хотите создать…
Type a message… ||| Введите сообщение…
Type a message — added to the queue ||| Введите сообщение — оно добавится в очередь
Add a message to the queue… ||| Добавить сообщение в очередь…
Write a message… ||| Напишите сообщение…
Message ||| Сообщение
Send ||| Отправить
Send now ||| Отправить сейчас
Stop response ||| Остановить ответ
Stop ||| Остановить
Stopping ||| Остановка
Composer disabled ||| Ввод сообщения недоступен
Release to send ||| Отпустите, чтобы отправить
Thinking ||| Думает
Running ||| Выполняется
Paused ||| На паузе
Stopped ||| Остановлено
Completed ||| Завершено
Failed ||| Ошибка
Delivered ||| Доставлено
Waiting ||| Ожидание
Waiting for your answer ||| Ждёт вашего ответа
Queued for cloud execution… ||| В очереди на выполнение в облаке…
Agent working ||| Агент работает
Buffy is typing ||| Buffy печатает
Unread response ||| Непрочитанный ответ
Conversation turn ||| Ход диалога
Compacted context ||| Контекст сжат
Compressed archive ||| Сжатый архив
You ||| Вы
Freebuff ||| Freebuff
Freebuff response ||| Ответ Freebuff
Side chat ||| Боковой чат
Open chats ||| Открытые чаты
Fork chat ||| Ответвить чат
Forked chat ||| Ответвлённый чат
Fork this chat once its turn finishes. ||| Ответвление станет доступно после завершения ответа.
This chat can’t be forked. ||| Этот чат нельзя ответвить.
Couldn’t fork this chat. ||| Не удалось ответвить чат.
Cloud chats can’t be forked yet. Only chats that run on this computer can. ||| Облачные чаты пока нельзя ответвлять. Это доступно только чатам на этом компьютере.
Compact context ||| Сжать контекст
Roll back to here ||| Откатить до этого места
Scroll to latest ||| Вниз к последнему
Wait for this chat to finish, then send your edit. ||| Дождитесь окончания ответа, затем отправьте изменение.
Finish or stop the chat before archiving ||| Завершите или остановите чат перед архивацией
Finish or stop the chat before ending its session. ||| Завершите или остановите чат перед окончанием сессии.
Couldn’t stop this response. ||| Не удалось остановить ответ.
Couldn’t send. ||| Не удалось отправить.
Couldn’t send. Your message is saved. ||| Не удалось отправить. Сообщение сохранено.
Could not send. Your message is saved. ||| Не удалось отправить. Сообщение сохранено.
Couldn’t send your message. ||| Не удалось отправить сообщение.
Couldn’t send the queued message. ||| Не удалось отправить сообщение из очереди.
Could not stop. ||| Не удалось остановить.
That did not go through. Try again. ||| Не получилось. Попробуйте снова.
Couldn’t connect. Try again. ||| Не удалось подключиться. Попробуйте снова.
Couldn’t send. Try again. ||| Не удалось отправить. Попробуйте снова.
Couldn’t reach Freebuff. Try again. ||| Не удалось связаться с Freebuff. Попробуйте снова.
Session limit reached ||| Лимит сессии исчерпан
Context used ||| Контекст использован
Runs per repository ||| Запусков на репозиторий
Attach ||| Прикрепить
Add files ||| Добавить файлы
Attach files ||| Прикрепить файлы
Attach up to 5 images. ||| Прикрепите до 5 изображений.
Attach up to eight images and five documents. ||| Прикрепите до восьми изображений и пяти документов.
Attach up to eight smaller images and five documents. ||| Прикрепите до восьми изображений меньшего размера и пяти документов.
Attach up to nine files at a time. ||| Прикрепляйте до девяти файлов за раз.
Attach up to nine files, including up to eight smaller image previews. ||| Прикрепляйте до девяти файлов, включая до восьми уменьшенных изображений.
Attached images ||| Прикреплённые изображения
Attach image ||| Прикрепить изображение
Attach a file ||| Прикрепить файл
Upload a file ||| Загрузить файл
Drop files here ||| Перетащите файлы сюда
Couldn’t attach this file. ||| Не удалось прикрепить файл.
Could not attach this file. ||| Не удалось прикрепить файл.
Images can’t be attached right now. ||| Сейчас нельзя прикреплять изображения.
An image didn’t upload. Try adding it again. ||| Изображение не загрузилось. Попробуйте добавить его снова.
Choose files ||| Выбрать файлы
Choose files totaling 100 MB or less. ||| Выберите файлы общим размером до 100 МБ.
Choose up to 4,000 files per project. ||| Выберите до 4000 файлов на проект.
Choose items ||| Выбрать элементы
Drag the row to reorder ||| Перетащите строку, чтобы изменить порядок
Move to New Window ||| Переместить в новое окно
Rename Tab ||| Переименовать вкладку
Export as Markdown… ||| Экспортировать как Markdown…
Close Tab ||| Закрыть вкладку
Mark as unread ||| Отметить как непрочитанное
Find in chat ||| Найти в чате
Next match ||| Следующее совпадение
Previous match ||| Предыдущее совпадение
No matches ||| Совпадений нет
Quote ||| Цитата
Reply ||| Ответ
Copy ||| Копировать
Good response ||| Хороший ответ
Bad response ||| Плохой ответ
Retry ||| Повторить
Feedback ||| Отзыв
Regenerate ||| Сгенерировать заново
Continue generating ||| Продолжить генерацию
Share chat ||| Поделиться чатом
Share link ||| Поделиться ссылкой
Public link ||| Публичная ссылка
Private ||| Приватный
People with access ||| Доступ у пользователей
Link ||| Ссылка
Copy link ||| Копировать ссылку
Link copied ||| Ссылка скопирована
Couldn’t copy the link. ||| Не удалось скопировать ссылку.
Delete chat ||| Удалить чат
Couldn’t delete this chat. ||| Не удалось удалить чат.
Couldn’t rename this chat. ||| Не удалось переименовать чат.
Couldn’t archive this chat. ||| Не удалось архивировать чат.
Couldn’t restore this chat. ||| Не удалось восстановить чат.
Couldn’t start that chat. Try again. ||| Не удалось начать этот чат. Попробуйте снова.
Archived chat ||| Архивный чат
Archived chats ||| Архивные чаты
Chats ||| Чаты
Chat options ||| Параметры чата
Chat pane ||| Панель чата
Chat layout ||| Макет чата
Chat sources ||| Источники чата
Choose a chat ||| Выберите чат
Open chat ||| Открыть чат
Could not open existing chats. Try again. ||| Не удалось открыть существующие чаты. Попробуйте снова.
Couldn’t load chats ||| Не удалось загрузить чаты
Couldn’t load your chats. Try again. ||| Не удалось загрузить ваши чаты. Попробуйте снова.
Couldn’t open a chat to put that in. Open a chat and try again. ||| Не удалось найти чат для этого. Откройте чат и попробуйте снова.
Couldn’t load everything you archived. ||| Не удалось загрузить весь архив.
Couldn’t discard this saved message. Try again. ||| Не удалось удалить сохранённое сообщение. Попробуйте снова.
Discard saved message ||| Удалить сохранённое сообщение
Could not save your message. Free up browser storage and try again. ||| Не удалось сохранить сообщение. Освободите место в браузере и попробуйте снова.
Could not save settings. Please try again. ||| Не удалось сохранить настройки. Попробуйте снова.
Could not save your answer. ||| Не удалось сохранить ответ.
That did not save. Try again. ||| Не удалось сохранить. Попробуйте снова.
Saved ||| Сохранено
No changes ||| Без изменений
Changes ||| Изменения
# --- Проекты, файлы, редактор, терминал и предпросмотр ---
Projects ||| Проекты
Project ||| Проект
Projects ||| Проекты
Project actions ||| Действия с проектом
Project name ||| Название проекта
New project ||| Новый проект
Add project ||| Добавить проект
Create project ||| Создать проект
Archive project ||| Архивировать проект
Archive project… ||| Архивировать проект…
Couldn’t archive this project. ||| Не удалось архивировать проект.
Couldn’t restore this project. ||| Не удалось восстановить проект.
Couldn’t delete this project. ||| Не удалось удалить проект.
Couldn’t rename this project. ||| Не удалось переименовать проект.
Couldn’t copy this project. Try again. ||| Не удалось скопировать проект. Попробуйте снова.
Couldn’t load projects. ||| Не удалось загрузить проекты.
Couldn’t load this project. ||| Не удалось загрузить проект.
Could not open the local project. ||| Не удалось открыть локальный проект.
Could not create the project on this computer. Try again. ||| Не удалось создать проект на этом компьютере. Попробуйте снова.
Couldn’t create the project. Try again. ||| Не удалось создать проект. Попробуйте снова.
Couldn’t create project. Try again. ||| Не удалось создать проект. Попробуйте снова.
Couldn’t start your project. Try again. ||| Не удалось запустить проект. Попробуйте снова.
Couldn’t finish setup. Try again. ||| Не удалось завершить настройку. Попробуйте снова.
Couldn’t load templates. ||| Не удалось загрузить шаблоны.
Couldn’t load local chats. ||| Не удалось загрузить локальные чаты.
Could not load local chats. ||| Не удалось загрузить локальные чаты.
Could not create the database ||| Не удалось создать базу данных
Could not create the storage bucket ||| Не удалось создать хранилище
Could not delete that item ||| Не удалось удалить элемент
Could not edit that item: item is not queued ||| Не удалось изменить элемент: его нет в очереди
Could not reorder the queue ||| Не удалось изменить порядок очереди
Could not prepare the Sites request ||| Не удалось подготовить запрос Sites
Could not send the site preparation program ||| Не удалось отправить программу подготовки сайта
Could not read the site files ||| Не удалось прочитать файлы сайта
Couldn’t load sites ||| Не удалось загрузить сайты
Could not load Sites. ||| Не удалось загрузить Sites.
Couldn’t reach Sites ||| Не удалось связаться с Sites
Couldn’t reach Sites. Check your connection and try again. ||| Не удалось связаться с Sites. Проверьте подключение и попробуйте снова.
Couldn’t publish to ||| Не удалось опубликовать в
Couldn’t reach Freebuff to publish. Check your connection and try again. ||| Не удалось связаться с Freebuff для публикации. Проверьте подключение и попробуйте снова.
Couldn’t reach Desktop to read local branches. ||| Не удалось связаться с приложением для чтения локальных веток.
Couldn’t reach the admin panel. Try again. ||| Не удалось связаться с панелью управления. Попробуйте снова.
Couldn’t load Lab settings ||| Не удалось загрузить настройки лаборатории
Couldn’t load Lab settings. ||| Не удалось загрузить настройки лаборатории.
Couldn’t load artifacts ||| Не удалось загрузить артефакты
Couldn’t load this file. ||| Не удалось загрузить этот файл.
Couldn’t attach this file ||| Не удалось прикрепить этот файл
Couldn’t open local folder. ||| Не удалось открыть локальную папку.
Couldn’t open local folder. Please try again. ||| Не удалось открыть локальную папку. Попробуйте снова.
Couldn’t open verification. Please try again. ||| Не удалось открыть проверку. Попробуйте снова.
Couldn’t pause this session. Try again. ||| Не удалось поставить сессию на паузу. Попробуйте снова.
Couldn’t push to GitHub. Try again. ||| Не удалось отправить в GitHub. Попробуйте снова.
Couldn’t switch branches. ||| Не удалось переключить ветки.
Couldn’t undo. ||| Не удалось отменить.
Couldn’t redo. ||| Не удалось повторить.
Couldn’t reload. Try again. ||| Не удалось перезагрузить. Попробуйте снова.
Couldn’t check for updates ||| Не удалось проверить обновления
Couldn’t check the Desktop connection. ||| Не удалось проверить связь с приложением.
Couldn’t check agents. Try again. ||| Не удалось проверить агентов. Попробуйте снова.
Couldn’t check where this chat runs. Try again. ||| Не удалось проверить, где работает этот чат. Попробуйте снова.
Couldn’t update Discord status. Try again. ||| Не удалось обновить статус Discord. Попробуйте снова.
Couldn’t update the queue ||| Не удалось обновить очередь
Couldn’t update this connection ||| Не удалось обновить подключение
Couldn’t end this chat’s session. Try again. ||| Не удалось завершить сессию этого чата. Попробуйте снова.
Couldn’t pause this session. Try again. ||| Не удалось поставить сессию на паузу. Попробуйте снова.
Couldn’t stop the mission. Your message is still queued. ||| Не удалось остановить задание. Ваше сообщение осталось в очереди.
Could not end an archived project’s chat session ||| Не удалось завершить сессию чата архивного проекта
Couldn’t send your feedback. Try again. ||| Не удалось отправить отзыв. Попробуйте снова.
Couldn’t send ad report ||| Не удалось отправить отчёт о рекламе
Couldn’t load ads. ||| Не удалось загрузить рекламу.
Couldn’t load the selected campaign ||| Не удалось загрузить выбранную кампанию
Couldn’t load Buffy’s suggestions. Reopen Buffy to retry or type a message. ||| Не удалось загрузить подсказки Buffy. Откройте Buffy заново или напишите сообщение.
Couldn’t open a side chat. ||| Не удалось открыть боковой чат.
Couldn’t open this PDF as an artifact. ||| Не удалось открыть этот PDF как артефакт.
Couldn’t copy. Select the command and copy it manually. ||| Не удалось скопировать. Выделите команду и скопируйте вручную.
Couldn’t load this media file. ||| Не удалось загрузить медиафайл.
Couldn’t reach Community. Check your connection and try again. ||| Не удалось связаться с сообществом. Проверьте подключение и попробуйте снова.
Could not reach Desktop. Reopen the hosted workspace and try again. ||| Не удалось связаться с приложением. Откройте рабочее пространство заново.
Could not load this data. ||| Не удалось загрузить данные.
Could not connect the local chat ||| Не удалось подключить локальный чат
Could not update your address. Try again. ||| Не удалось обновить адрес. Попробуйте снова.
Could not start publishing. ||| Не удалось начать публикацию.
Invalid publish request ||| Некорректный запрос публикации
Invalid Sites request ||| Некорректный запрос Sites
Invalid upload response. Try again. ||| Некорректный ответ сервера. Попробуйте снова.
Invalid deploy manifest ||| Некорректный манифест деплоя
Something went wrong ||| Что-то пошло не так
unknown error ||| неизвестная ошибка
Unknown country: ||| Неизвестная страна:
Files ||| Файлы
File ||| Файл
Files & design ||| Файлы и дизайн
Files to add ||| Файлы для добавления
Files on this computer aren’t touched. ||| Файлы на этом компьютере не изменяются.
All files ||| Все файлы
Open file ||| Открыть файл
Download file ||| Скачать файл
Binary file. ||| Бинарный файл.
Folder ||| Папка
Choose a folder ||| Выбрать папку
Choose a local project ||| Выбрать локальный проект
Loading… ||| Загрузка…
Loading project… ||| Загрузка проекта…
Loading projects… ||| Загрузка проектов…
Loading preview… ||| Загрузка предпросмотра…
Loading diff… ||| Загрузка изменений…
Loading image ||| Загрузка изображения
Loading PDF ||| Загрузка PDF
Preparing worktree… ||| Подготовка рабочей копии…
Preparing download… ||| Подготовка загрузки…
Worktree ||| Рабочая копия
Branch ||| Ветка
Branches ||| Ветки
Detached HEAD ||| Отделённый HEAD
Merged ||| Объединено
Conflict ||| Конфликт
Breadcrumb ||| Навигационная цепочка
Terminal ||| Терминал
Terminals ||| Терминалы
Command line ||| Командная строка
Toggle terminal ||| Показать терминал
Toggle files ||| Показать файлы
Toggle right panel ||| Показать правую панель
Toggle left sidebar ||| Показать левую панель
Panels ||| Панели
Shell ||| Оболочка
Reconnecting terminal… ||| Переподключение терминала…
Cloud terminal connection interrupted. Reconnect to try again. ||| Связь с облачным терминалом прервана. Переподключитесь.
Cloud terminal connection timed out. Reconnect to continue. ||| Время ожидания облачного терминала истекло. Переподключитесь, чтобы продолжить.
Cloud terminal disconnected. Reconnect to continue. ||| Облачный терминал отключён. Переподключитесь, чтобы продолжить.
Open terminal ||| Открыть терминал
New terminal ||| Новый терминал
Close terminal ||| Закрыть терминал
Cloud terminal ||| Облачный терминал
Terminal ||| Терминал
Browser ||| Браузер
Browser ||| Браузер
Refresh browser ||| Обновить браузер
Back ||| Назад
Forward ||| Вперёд
Reload ||| Обновить
Stop loading ||| Остановить загрузку
Address ||| Адрес
Address bar ||| Адресная строка
Link address ||| Адрес ссылки
Preview address ||| Адрес предпросмотра
Open in browser ||| Открыть в браузере
Open externally ||| Открыть снаружи
Cloud browser ||| Облачный браузер
The cloud browser ended. ||| Облачный браузер закрылся.
Incognito ||| Инкогнито
Allow pop-ups for Freebuff, then try again. ||| Разрешите всплывающие окна для Freebuff и попробуйте снова.
Allow browser storage to keep your message through sign in. ||| Разрешите хранилище браузера, чтобы сообщение сохранилось после входа.
App preview ||| Предпросмотр приложения
Preview ||| Предпросмотр
Reload preview ||| Обновить предпросмотр
Preview address ||| Адрес предпросмотра
Fit to window ||| По размеру окна
Your app preview will appear here. ||| Здесь появится предпросмотр приложения.
That page could not be opened. ||| Не удалось открыть страницу.
The browser tabs changed. Please try again. ||| Вкладки браузера изменились. Попробуйте снова.
Browser menu ||| Меню браузера
Browser settings ||| Настройки браузера
Browser data ||| Данные браузера
Start browsing ||| Начать просмотр
Canvas is unavailable. ||| Холст недоступен.
Image ||| Изображение
Images ||| Изображения
Video ||| Видео
Audio ||| Аудио
Document ||| Документ
Doc ||| Документ
Sheet ||| Таблица
Slides ||| Слайды
Slide ||| Слайд
Deck ||| Презентация
Artifacts ||| Артефакты
Artifact ||| Артефакт
Artifacts in this chat ||| Артефакты в этом чате
Artifact preview version is unavailable ||| Версия предпросмотра артефакта недоступна
Artifact preview does not match the card ||| Предпросмотр артефакта не совпадает с карточкой
New artifact ||| Новый артефакт
Open as artifact ||| Открыть как артефакт
Download artifact ||| Скачать артефакт
Delete artifact ||| Удалить артефакт
Freebuff Sites deployment manifest ||| Манифест развёртывания Freebuff Sites
Cannot ` ||| Не удаётся `
This file is unavailable. ||| Этот файл недоступен.
This file is on the computer this chat runs on. ||| Этот файл находится на компьютере, где работает чат.
Files over 512 KB can’t be copied ||| Файлы больше 512 КБ нельзя скопировать
Its files can’t be copied. Its data can move to your own Convex. ||| Его файлы нельзя скопировать. Данные можно перенести в ваш Convex.
Its files can’t be copied. Its data is in your own Convex ||| Его файлы нельзя скопировать. Данные находятся в вашем Convex.
Download exceeds the 256 MB limit. Download a smaller folder or file. ||| Загрузка превышает лимит 256 МБ. Выберите папку или файл меньше.
Could not download this file. Try again. ||| Не удалось скачать файл. Попробуйте снова.
No changed lines. ||| Изменённых строк нет.
No diff was saved for this file. ||| Изменения для этого файла не сохранены.
This diff was too large to save with the response. ||| Изменения слишком большие, чтобы сохранить их с ответом.
Plain-text diff ||| Текстовые изменения
Files & design ||| Файлы и дизайн
No files yet ||| Файлов пока нет
Could not load this data. ||| Не удалось загрузить данные.
Code and chat on your phone. ||| Код и чат на телефоне.
# --- Сайты, публикация и домены ---
Sites ||| Сайты
Sites is temporarily unavailable. ||| Сайты временно недоступны.
Site ||| Сайт
Site environment ||| Среда сайта
Manage site ||| Управлять сайтом
Visit site ||| Открыть сайт
Delete site ||| Удалить сайт
Publish ||| Опубликовать
Publishing ||| Публикация
Publishing is unavailable ||| Публикация недоступна
Deploying site ||| Публикация сайта
Deployment ||| Развёртывание
Deploy ||| Развернуть
Custom domain ||| Свой домен
Domains ||| Домены
Hosting ||| Хостинг
Hosting usage is being checked ||| Проверка использования хостинга
Choose where to publish ||| Выберите, куда опубликовать
Unpublished ||| Не опубликовано
Not deployed ||| Не развёрнуто
Published ||| Опубликовано
Production deploy key ||| Ключ развёртывания для продакшена
Lab preview ||| Предпросмотр лаборатории
Lab preview sidebar ||| Панель предпросмотра лаборатории
Website Builder ||| Конструктор сайтов
Build a website ||| Создать сайт
Landing pages ||| Лендинги
Portfolio ||| Портфолио
Blog ||| Блог
Store ||| Магазин
Dashboard ||| Панель
Web app ||| Веб-приложение
Website ||| Сайт
Build with AI. Sign-in, databases, and publishing built in. ||| Создавайте с ИИ. Вход, базы данных и публикация уже встроены.
Cloudflare could not start the built Worker ||| Cloudflare не смог запустить Worker
Cloudflare did not confirm the deployment. ||| Cloudflare не подтвердил развёртывание.
Cloudflare did not confirm the deployment. Publish again in 10 minutes ||| Cloudflare не подтвердил развёртывание. Опубликуйте снова через 10 минут
Cloudflare failed while taking the deployment ||| Cloudflare не смог принять развёртывание
Cloudflare is rate limiting deployments ||| Cloudflare ограничил частоту развёртываний
Cloudflare rejected the deployment. ||| Cloudflare отклонил развёртывание.
Cloudflare usage data was temporarily unavailable ||| Данные об использовании Cloudflare временно недоступны
Cloudflare Workers configuration ||| Настройки Cloudflare Workers
Freebuff could not find a supported website ||| Freebuff не нашёл поддерживаемый сайт
Freebuff was interrupted before it recorded the deployment ||| Freebuff прервался до завершения развёртывания
Freebuff Sites does not support the compatibility flags ||| Freebuff Sites не поддерживает флаги совместимости
A site may contain at most 20,000 files ||| В сайте может быть не более 20 000 файлов
Each site file may be at most ||| Каждый файл сайта может быть не больше
Each site environment includes one database ||| Каждая среда сайта включает одну базу данных
Invalid value ||| Некорректное значение
Invalid JSON body ||| Некорректное тело JSON
Invalid Sites request ||| Некорректный запрос Sites
Invalid upload response. Try again. ||| Некорректный ответ загрузки. Попробуйте снова.
Asset paths may be at most ||| Пути ресурсов могут быть не длиннее
Assets must contain only public build output ||| Ресурсы должны содержать только публичный результат сборки
Asset headers and redirects must be valid UTF-8 ||| Заголовки и перенаправления ресурсов должны быть в UTF-8
Asset headers and redirects must each be at most ||| Заголовки и перенаправления ресурсов могут быть не длиннее
Freebuff Sites deployment manifest ||| Манифест развёртывания Freebuff Sites
# --- Задания, режимы, лаборатория, прочее ---
Mission ||| Задание
Missions ||| Задания
Mission configuration ||| Настройки задания
End mission ||| Завершить задание
Dismiss mission ||| Скрыть задание
Quests ||| Задания
Tasks ||| Задачи
Task ||| Задача
Workflow ||| Рабочий процесс
Workflows ||| Рабочие процессы
Hooks ||| Хуки
Hook ||| Хук
Hooks and MCP servers, turned off ||| Хуки и MCP-серверы отключены
Skills ||| Навыки
Skill ||| Навык
Subagent ||| Субагент
Agents ||| Агенты
Agent instructions ||| Инструкции агента
Agent to-do list ||| Список дел агента
Integrations ||| Интеграции
Featured integrations ||| Популярные интеграции
Explore more integrations ||| Другие интеграции
All integrations ||| Все интеграции
Search integrations ||| Поиск интеграций
Extensions ||| Расширения
Connector ||| Коннектор
Connectors ||| Коннекторы
Model Providers ||| Поставщики моделей
Provider ||| Поставщик
Coding agent and model ||| Агент и модель
Coding agent ||| Агент для кода
CLI ||| CLI
Terminal ||| Терминал
IDE ||| IDE
Open tabs ||| Открытые вкладки
App navigation ||| Навигация по приложению
Developer tools ||| Инструменты разработчика
Debug ||| Отладка
Diagnostics ||| Диагностика
Logs ||| Журналы
Usage ||| Использование
Activity ||| Активность
Analytics ||| Аналитика
Requests ||| Запросы
API ||| API
APIs ||| API
Repositories ||| Репозитории
Repository ||| Репозиторий
Add repository ||| Добавить репозиторий
Search repositories ||| Поиск репозиториев
Runs per repository ||| Запусков на репозиторий
Branch checked out in this local folder ||| Ветка выбрана в этой локальной папке
Add repository first. ||| Сначала добавьте репозиторий.
Add a repository first. ||| Сначала добавьте репозиторий.
Add more sources to your project ||| Добавьте в проект больше источников
Set up ||| Настроить
Setup ||| Настройка
Configuration ||| Конфигурация
Environment ||| Среда
Environment variables ||| Переменные среды
Variables ||| Переменные
Secrets ||| Секреты
Encryption ||| Шифрование
Database ||| База данных
Databases ||| Базы данных
Data ||| Данные
Storage ||| Хранилище
Backups ||| Резервные копии
Restore ||| Восстановить
Backup ||| Резервная копия
Import ||| Импорт
Export ||| Экспорт
Upload ||| Загрузка
Download ||| Скачивание
Templates ||| Шаблоны
Template ||| Шаблон
Start from a template ||| Начать с шаблона
How should we customize the template? ||| Как изменить шаблон?
Design ||| Дизайн
Logo ||| Логотип
Brand ||| Бренд
Your brand ||| Ваш бренд
Colors ||| Цвета
Typography ||| Типографика
Gradients ||| Градиенты
Animation ||| Анимация
Wallpaper ||| Обои
Background ||| Фон
Upload this wallpaper before saving the theme. ||| Загрузите обои перед сохранением темы.
No models are available for this harness yet. ||| Для этой среды пока нет доступных моделей.
Choose a model that supports images. ||| Выберите модель с поддержкой изображений.
Show all models ||| Показать все модели
Hide other models ||| Скрыть остальные модели
Model and reasoning ||| Модель и рассуждения
Reasoning ||| Рассуждения
Effort ||| Усилие
Recommended ||| Рекомендуется
Free and low-cost models ||| Бесплатные и недорогие модели
Most capable for your hardest and longest-running tasks ||| Самый мощный для сложных и долгих задач
Best for everyday, complex tasks ||| Лучше всего для повседневных сложных задач
Efficient for routine tasks ||| Эффективен для рутинных задач
More speed, reasoning, & capabilities ||| Больше скорости, рассуждений и возможностей
Frontier models like GPT-6.1 Sol and more ||| Передовые модели, например GPT-6.1 Sol, и другое
Claude Code ||| Claude Code
Codex ||| Codex
Cursor ||| Cursor
Antigravity ||| Antigravity
OpenAI ||| OpenAI
Anthropic ||| Anthropic
Google ||| Google
Gemini ||| Gemini
GPT ||| GPT
Claude ||| Claude
DeepSeek ||| DeepSeek
Qwen ||| Qwen
Kimi ||| Kimi
Grok ||| Grok
Mistral ||| Mistral
Meta ||| Meta
Llama ||| Llama
Skill ||| Навык
Features ||| Возможности
Coming soon ||| Скоро
Beta ||| Бета
New ||| Новое
New! ||| Новинка!
Beta features ||| Бета-функции
Labs ||| Лаборатории
Lab settings ||| Настройки лаборатории
Experiments ||| Эксперименты
Feedback ||| Обратная связь
Send feedback ||| Отправить отзыв
What’s new ||| Что нового
Changelog ||| Список изменений
Release notes ||| Примечания к выпуску
# --- Дни недели и месяцы ---
Mon ||| Пн
Tue ||| Вт
Wed ||| Ср
Thu ||| Чт
Fri ||| Пт
Sat ||| Сб
Sun ||| Вс
Monday ||| Понедельник
Tuesday ||| Вторник
Wednesday ||| Среда
Thursday ||| Четверг
Friday ||| Пятница
Saturday ||| Суббота
Sunday ||| Воскресенье
January ||| Январь
February ||| Февраль
March ||| Март
April ||| Апрель
May ||| Май
June ||| Июнь
July ||| Июль
August ||| Август
September ||| Сентябрь
October ||| Октябрь
November ||| Ноябрь
December ||| Декабрь
Jan ||| Янв
Feb ||| Фев
Mar ||| Мар
Apr ||| Апр
Jun ||| Июн
Jul ||| Июл
Aug ||| Авг
Sep ||| Сен
Oct ||| Окт
Nov ||| Ноя
Dec ||| Дек
Just now ||| Только что
Today ||| Сегодня
Yesterday ||| Вчера
Last active ||| Последняя активность
Last completed ||| Последний завершённый
Last updated ||| Последнее обновление
Created ||| Создано
Updated ||| Обновлено
Expired ||| Истекло
Ending soon ||| Скоро закончится
# --- Аккаунт, планы, промо, письма ---
Sign in to Freebuff ||| Вход в Freebuff
Sign in to continue ||| Войдите, чтобы продолжить
Sign in with Google ||| Войти через Google
Sign in with GitHub ||| Войти через GitHub
Sign in with email ||| Войти по почте
Continue with Google ||| Продолжить через Google
Continue with GitHub ||| Продолжить через GitHub
Continue with email ||| Продолжить по почте
Email address ||| Адрес почты
Enter your email ||| Введите почту
Password ||| Пароль
Forgot password? ||| Забыли пароль?
Don’t have an account? ||| Нет аккаунта?
Already have an account? ||| Уже есть аккаунт?
Create account ||| Создать аккаунт
By continuing, you agree to the Terms and Privacy Policy. ||| Продолжая, вы соглашаетесь с Условиями и Политикой конфиденциальности.
Account settings ||| Настройки аккаунта
Profile ||| Профиль
Plan ||| Тариф
Plan and billing ||| Тариф и оплата
Your plan ||| Ваш тариф
Change plan ||| Сменить тариф
Cancel plan ||| Отменить тариф
Manage plan ||| Управлять тарифом
Current plan ||| Текущий тариф
Upgrade plan ||| Сменить тариф
Get Pro ||| Получить Pro
Try Pro ||| Попробовать Pro
Pro ||| Pro
Free plan ||| Бесплатный тариф
Free: uses none of your balance. ||| Бесплатно: баланс не расходуется.
Uses your balance ||| Расходует баланс
Balance ||| Баланс
Your balance ||| Ваш баланс
Session ||| Сессия
Sessions ||| Сессии
Auto-renew sessions ||| Автопродление сессий
About Auto-renew sessions ||| Об автопродлении сессий
Automatically start the next session ||| Автоматически начинать следующую сессию
A running session's hours count down as its hour runs. ||| Часы сессии расходуются, пока она идёт.
Bought hours and your plan bonus. Spent after your daily hours. ||| Купленные часы и бонус тарифа. Расходуются после дневных часов.
Each site environment includes one database ||| Каждая среда сайта включает одну базу данных
Referrals ||| Приглашения
Referral ||| Приглашение
Your referral link ||| Ваша ссылка для приглашений
Give your friends unlimited free coding ||| Дайте друзьям безлимитный бесплатный код
Earn rewards ||| Получайте награды
Rewards ||| Награды
Reward ||| Награда
XP ||| Опыт
Streak ||| Серия
Days streak ||| Дней подряд
Promo ||| Акция
Promotion ||| Акция
Offer ||| Предложение
Special offer ||| Специальное предложение
Limited time ||| Ограниченное время
Claim ||| Получить
Claim reward ||| Получить награду
Promo code ||| Промокод
Discount ||| Скидка
Subscribe ||| Подписаться
Subscriptions ||| Подписки
Trial ||| Пробный период
Early-user price ||| Цена для ранних пользователей
Exclusive early-user plan ||| Эксклюзивный тариф для ранних пользователей
Need help? ||| Нужна помощь?
Contact support ||| Связаться с поддержкой
Help ||| Помощь
FAQ ||| Частые вопросы
Documentation ||| Документация
Terms of Service ||| Условия использования
Privacy Policy ||| Политика конфиденциальности
Cookie policy ||| Политика cookie
Report abuse ||| Сообщить о нарушении
Your data ||| Ваши данные
Download your data ||| Скачать ваши данные
Sign out of all devices ||| Выйти на всех устройствах
Close account ||| Закрыть аккаунт
I understand my plan ends immediately ||| Я понимаю, что тариф заканчивается сразу
Delete account ||| Удалить аккаунт
Are you sure? ||| Вы уверены?
This cannot be undone. ||| Это нельзя отменить.
Type to confirm ||| Введите для подтверждения
Give feedback ||| Оставить отзыв
Rate Freebuff ||| Оценить Freebuff
Send ||| Отправить
Thanks! ||| Спасибо!
Thank you! ||| Спасибо!
Added to your wallet. Thanks! ||| Добавлено в кошелёк. Спасибо!
Perfect ||| Отлично
Great ||| Отлично
Nice ||| Хорошо
OK ||| ОК
Okay ||| Хорошо
Yes ||| Да
No ||| Нет
Maybe later ||| Может быть, позже
Remind me later ||| Напомнить позже
Skip for now ||| Пропустить пока
Go to settings ||| Перейти в настройки
Open settings ||| Открыть настройки
View all ||| Показать все
View details ||| Подробности
See more ||| Показать ещё
See less ||| Скрыть
Learn more ||| Узнать больше
Read more ||| Читать далее
Show more ||| Показать больше
Show less ||| Показать меньше
Show ||| Показать
Hide ||| Скрыть
Dismiss ||| Скрыть
Close ||| Закрыть
Next ||| Далее
Back ||| Назад
Skip ||| Пропустить
Finish ||| Завершить
Complete ||| Завершить
Done ||| Готово
Continue ||| Продолжить
Save changes ||| Сохранить изменения
Changes saved ||| Изменения сохранены
Changes could not be saved in this browser. ||| Не удалось сохранить изменения в этом браузере.
Appearance is still syncing. Please wait before editing. ||| Оформление ещё синхронизируется. Подождите перед изменением.
Your brand ||| Ваш бренд
Pick a color ||| Выберите цвет
Default theme ||| Тема по умолчанию
Custom theme ||| Своя тема
Create theme ||| Создать тему
Delete theme ||| Удалить тему
Theme name ||| Название темы
Premade themes ||| Готовые темы
Unlock custom themes ||| Откройте свои темы
Install Freebuff Desktop ||| Установить Freebuff Desktop
Download for Windows ||| Скачать для Windows
Download for macOS ||| Скачать для macOS
Download for Linux ||| Скачать для Linux
Windows 64-bit ||| Windows 64-бит
Windows Arm64 ||| Windows Arm64
Apple Silicon ||| Apple Silicon
Mac Intel ||| Mac Intel
Linux .deb ||| Linux .deb
Linux AppImage ||| Linux AppImage
Other platforms ||| Другие платформы
System requirements ||| Системные требования
What’s included ||| Что входит
Compare plans ||| Сравнить тарифы
Frequently asked questions ||| Частые вопросы
Is it free? ||| Это бесплатно?
How does it work? ||| Как это работает?
Get help ||| Получить помощь
Status ||| Статус
System status ||| Статус системы
All systems operational ||| Все системы работают
Service status ||| Статус сервисов
Incident ||| Инцидент
Maintenance ||| Обслуживание

# --- Настройки: аккаунт, API, биллинг, внешний вид, использование ---
Downgrades take effect at your next renewal. ||| Понижение тарифа вступит в силу при следующем продлении.
Freebuff can write both into a project’s .env when you create the key. ||| Freebuff может записать оба в .env проекта при создании ключа.
It opens the right store. ||| Он откроет нужный магазин.
Last known balance; refreshing. ||| Последний известный баланс; обновление.
You do not need to pay the failed renewal before changing plans. Unpaid time receives no credit. ||| Не нужно оплачивать неудавшееся продление перед сменой тарифа. За неоплаченное время кредит не начисляется.
A crash, error, or UI problem ||| Сбой, ошибка или проблема интерфейса
A hook needs a command ||| Для хука нужна команда
A paid plan unlocks the subscriber role and private channels. ||| Платный тариф открывает роль подписчика и приватные каналы.
A review can’t change your region. If you think this is a mistake, email support from the address you sign in with. ||| Проверка не может изменить ваш регион. Если вы считаете это ошибкой, напишите в поддержку с адреса, под которым входите.
A screenshot of the post showing your like, your repost and your comment, with your handle. ||| Скриншот поста с вашим лайком, репостом и комментарием и вашим ником.
A screenshot of the post showing your like. ||| Скриншот поста с вашим лайком.
A screenshot of the repost on your own profile. ||| Скриншот репоста в вашем профиле.
A screenshot of your comment under the post, with your handle. ||| Скриншот вашего комментария под постом с вашим ником.
A screenshot of your published post, with your handle. ||| Скриншот вашего опубликованного поста с вашим ником.
About account API limits ||| О лимитах API аккаунта
About adding a model ||| О добавлении модели
About API providers ||| О поставщиках API
About automatic top-up ||| Об автопополнении
About country verification ||| О подтверждении страны
About model limits ||| О лимитах модели
About pending API top-ups ||| Об ожидающих пополнениях API
About removing a provider ||| Об удалении поставщика
About replacing a key ||| О замене ключа
About reserved API credits ||| О зарезервированных кредитах API
About signing in to Claude ||| О входе в Claude
About signing in to Codex ||| О входе в Codex
About signing in with a code ||| О входе по коду
About the API key ||| О ключе API
About the base URL ||| О базовом URL
About the model ID ||| Об ID модели
About the sign-in code ||| О коде входа
About this connection ||| Об этом подключении
About this section ||| Об этом разделе
About your daily hours ||| О ваших дневных часах
About your skills ||| О ваших навыках
Accept and finish ||| Принять и завершить
Access view ||| Вид доступа
Account deletion isn’t available in this environment. ||| Удаление аккаунта недоступно в этой среде.
Account limits ||| Лимиты аккаунта
Account sections ||| Разделы аккаунта
Account standing ||| Статус аккаунта
Account storage is unavailable. Try again before deleting. ||| Хранилище аккаунта недоступно. Повторите попытку перед удалением.
Actions ||| Действия
Add a card to finish turning on auto top-up. ||| Добавьте карту, чтобы включить автопополнение.
Add a name ||| Добавить имя
Add a tester ||| Добавить тестировщика
Add another model ||| Добавить ещё модель
Add credits to put a key in the prompt. ||| Пополните кредиты, чтобы вставить ключ в подсказку.
Add hook ||| Добавить хук
Add image ||| Добавить изображение
Add it to your project ||| Добавить в ваш проект
Add provider ||| Добавить поставщика
Add real-time voice to your app ||| Добавьте голос в реальном времени в ваше приложение
Add sign-in to your app in minutes ||| Добавьте вход в приложение за минуты
Add these lines to your project’s .env. OpenAI SDKs read them automatically. ||| Добавьте эти строки в .env проекта. OpenAI SDK прочитают их автоматически.
Add to .env ||| Добавить в .env
Add to project .env ||| Добавить в .env проекта
Added this month ||| Добавлено в этом месяце
Adds Earn to the side rail in this browser. Only admin accounts can open Earn, whatever this is set to. ||| Добавляет «Заработок» в боковую панель в этом браузере. Открыть его могут только админы, независимо от настройки.
Admin ||| Админ
Admin dashboards ||| Панели администратора
Admin only ||| Только для админов
Advanced limits ||| Расширенные лимиты
Advanced settings ||| Расширенные настройки
Advertiser ads ||| Реклама рекламодателей
After ||| После
After your phone number. ||| После вашего номера телефона.
Agent prompt ||| Промпт агента
Agree to all ||| Согласиться со всем
Agree to the Freebuff usage rules, then we review your account history. Some suspensions can only be lifted with a paid plan. ||| Примите правила использования Freebuff, и мы проверим историю аккаунта. Некоторые блокировки снимаются только с платным тарифом.
All keys ||| Все ключи
All models ||| Все модели
All statuses ||| Все статусы
Allow popups to connect GitHub, then try again. ||| Разрешите всплывающие окна, чтобы подключить GitHub, и повторите.
Allowance ||| Лимит
Allowances are confirmed at checkout. ||| Лимиты подтверждаются при оплате.
Allowed models ||| Разрешённые модели
Amount ||| Сумма
Amount in USD ||| Сумма в USD
Amount is too large. ||| Сумма слишком большая.
An idea, question, or anything else ||| Идея, вопрос или что угодно ещё
Annual plan changes are not available yet ||| Смена годового тарифа пока недоступна
Annual plan changes open when the paid term ends. ||| Смена годового тарифа откроется после окончания оплаченного срока.
Answer saved. ||| Ответ сохранён.
Answers cleared. Sponsors are no longer matched to them. ||| Ответы удалены. Рекламодатели больше не подбираются по ним.
Any ||| Любой
Any OpenRouter or OpenAI-compatible key runs the Freebuff agent. Keys saved for Claude Code or Codex are listed here too. ||| Любой ключ OpenRouter или совместимый с OpenAI запускает агента Freebuff. Ключи для Claude Code или Codex тоже показаны здесь.
Any tool ||| Любой инструмент
Anyone it’s shared with loses access. This can’t be undone. ||| Все, с кем им поделились, потеряют доступ. Это нельзя отменить.
API credits expire one year after purchase. ||| Кредиты API сгорают через год после покупки.
API funding is unavailable for this account right now. ||| Пополнение API сейчас недоступно для этого аккаунта.
API providers ||| Поставщики API
API requests are not available yet. Pricing and account controls remain available. ||| Запросы к API пока недоступны. Цены и управление аккаунтом работают.
API usage ||| Использование API
App bug ||| Ошибка приложения
Appealable ban ||| Блокировка с возможностью обжалования
Apply ||| Применить
Approve in your browser… ||| Подтвердите в браузере…
Apps & downloads ||| Приложения и загрузки
Artifact search results ||| Результаты поиска артефактов
Artifact tools ||| Инструменты артефактов
Ask ||| Спросить
Ask agent about the selection ||| Спросить агента о выделенном
Ask your agent ||| Спросите агента
Ask your agent below, or point any OpenAI-compatible SDK at the base URL with your key. ||| Спросите агента ниже или укажите базовый URL с вашим ключом в любом OpenAI-совместимом SDK.
Asking your agent or copying the prompt creates an API key for it. ||| Запрос у агента или копирование промпта создаёт для этого ключ API.
Auth and user management, done ||| Авторизация и управление пользователями — готово
Automatic model phase ||| Автоматическая фаза модели
Automatic top-up saved. ||| Автопополнение сохранено.
Automatically move from Powerful to Balanced and Free as daily usage runs out. ||| Автоматически переходить с Powerful на Balanced и Free, когда дневной лимит заканчивается.
Available balance ||| Доступный баланс
Available once your first credits arrive. ||| Появится, когда поступят первые кредиты.
Bad result ||| Плохой результат
Balance could not be refreshed. ||| Не удалось обновить баланс.
Base URL ||| Базовый URL
Batch limit reached ||| Достигнут лимит пакета
Bayer 2 by 2 ||| Байер 2×2
Bayer 4 by 4 ||| Байер 4×4
Bayer 8 by 8 ||| Байер 8×8
Before ||| До
Below ($) ||| Ниже ($)
Billed in USD, separate from your hours and plan. ||| Оплачивается в USD отдельно от ваших часов и тарифа.
Both steps are done. ||| Оба шага выполнены.
Bought hours expire one year after purchase. ||| Купленные часы сгорают через год после покупки.
Browser access ||| Доступ браузера
Buffy pays with these. You approve each payment on your own device, and Freebuff never sees a card number. ||| Buffy платит ими. Вы подтверждаете каждый платёж на своём устройстве, а Freebuff никогда не видит номер карты.
Buy hours ||| Купить часы
Buying hours isn’t available in this environment. ||| Покупка часов недоступна в этой среде.
Cache read ||| Чтение из кэша
Cache write ||| Запись в кэш
Caches and logs ||| Кэши и журналы
Campaign assistant ||| Помощник кампаний
Can’t run ||| Не удаётся запустить
Cancel any subscriptions before deleting your account. ||| Отмените все подписки перед удалением аккаунта.
Cancel download ||| Отменить загрузку
Cancel plan now ||| Отменить тариф сейчас
Cancel replacement ||| Отменить замену
Cancelling takes effect immediately. ||| Отмена действует сразу.
Card ||| Карта
Card saved for your plan. ||| Карта сохранена для вашего тарифа.
Cards ||| Карты
Catch errors before your users do ||| Ловите ошибки раньше пользователей
Change card ||| Сменить карту
Change email ||| Сменить почту
Changed ||| Изменено
Changes are committed to each chat’s branch first, and opening a chat brings its worktree back. Worktrees used today stay. ||| Изменения сначала коммитятся в ветку каждого чата, а открытие чата возвращает его рабочую копию. Копии, использованные сегодня, остаются.
Charge ||| Списание
Check again ||| Проверить снова
Check connection ||| Проверить подключение
Check deployment activity before trying again. ||| Проверьте активность развёртывания перед повтором.
Check on your agents and reply from your phone. ||| Следите за агентами и отвечайте с телефона.
Checking account… ||| Проверка аккаунта…
Checking connection… ||| Проверка подключения…
Checking for updates ||| Проверка обновлений
Checking installation… ||| Проверка установки…
Checking linked accounts and devices ||| Проверка связанных аккаунтов и устройств
Checking request history ||| Проверка истории запросов
Checking sign-in… ||| Проверка входа…
Checking suspension records ||| Проверка записей о блокировках
Checking theme access… ||| Проверка доступа к теме…
Choose a PNG, JPEG, or WebP image. ||| Выберите изображение PNG, JPEG или WebP.
Choose a reason ||| Выберите причину
Choose a theme file smaller than 4 MB. ||| Выберите файл темы меньше 4 МБ.
Choose an image smaller than 20 MB. ||| Выберите изображение меньше 20 МБ.
Choose an image smaller than 40 megapixels. ||| Выберите изображение меньше 40 мегапикселей.
Choose between 1 and 100 models. ||| Выберите от 1 до 100 моделей.
Choose image ||| Выбрать изображение
Choose these under Claude Code in the model picker. ||| Выбирайте их в разделе Claude Code в выборе модели.
Choose these under Codex in the model picker. With a sign-in they also run the Freebuff agent. ||| Выбирайте их в разделе Codex в выборе модели. При входе они также запускают агента Freebuff.
Choose wallpaper image ||| Выбрать изображение обоев
Chose the wrong country? You can request a review of your region. ||| Ошиблись со страной? Вы можете запросить проверку вашего региона.
Claude Code and Codex ||| Claude Code и Codex
Claude Code, Codex, Cursor and Antigravity ||| Claude Code, Codex, Cursor и Antigravity
Clean up ||| Очистить
Clear ||| Очистить
Clear all answers ||| Очистить все ответы
Clear filters ||| Сбросить фильтры
Clearing your answers stops sponsors being matched to them. ||| Очистка ответов отключает подбор рекламодателей по ним.
Click a shortcut to change it. ||| Нажмите на сочетание клавиш, чтобы изменить его.
Code from Claude ||| Код от Claude
Code from Google ||| Код от Google
Code sent to ||| Код отправлен на
Codebase contributions ||| Вклад в кодовую базу
Codex model ID ||| ID модели Codex
Codex models ||| Модели Codex
Codex sign-in ||| Вход в Codex
Codex sign-in code ||| Код входа в Codex
Coding untested ||| Программирование не проверено
Color levels ||| Уровни цвета
Concurrent requests ||| Одновременные запросы
Configured context window ||| Настроенное контекстное окно
Configured maximum output tokens ||| Настроенный максимум выходных токенов
Confirm cancellation ||| Подтвердить отмену
Confirm change ||| Подтвердить изменение
Confirm country ||| Подтвердить страну
Confirm delete preset ||| Подтвердить удаление набора
Confirm each rule. These are the rules accounts are suspended for. ||| Подтвердите каждое правило. За нарушение этих правил блокируют аккаунты.
Confirm every rule to continue. ||| Подтвердите все правила, чтобы продолжить.
Confirm your email ||| Подтвердите вашу почту
Confirming your payment… ||| Подтверждение вашей оплаты…
Connect Claude Code ||| Подключить Claude Code
Connect Codex ||| Подключить Codex
Connect your GitHub account ||| Подключите аккаунт GitHub
Connected with Google ||| Подключено через Google
Connection name ||| Название подключения
Connection unconfirmed ||| Подключение не подтверждено
Consent to identity verification ||| Согласие на проверку личности
Context window tokens ||| Токены контекстного окна
Continue to verification ||| Перейти к проверке
Continue verification ||| Продолжить проверку
Copy .env lines ||| Копировать строки .env
Copy JSON ||| Копировать JSON
Copy key ||| Копировать ключ
Copy prompt ||| Копировать промпт
Copy the exact ID from your provider. ||| Скопируйте точный ID у вашего поставщика.
Copy the sign-in link and open it in your browser. ||| Скопируйте ссылку для входа и откройте её в браузере.
Could not accept the terms. ||| Не удалось принять условия.
Could not check your join reward. ||| Не удалось проверить награду за присоединение.
Could not confirm this purchase. Try again. ||| Не удалось подтвердить покупку. Повторите попытку.
Could not confirm your country. ||| Не удалось подтвердить вашу страну.
Could not confirm your new plan card. ||| Не удалось подтвердить новую карту тарифа.
Could not confirm your saved card. Auto top-up was not changed. ||| Не удалось подтвердить сохранённую карту. Автопополнение не изменено.
Could not copy the invite link. ||| Не удалось скопировать ссылку-приглашение.
Could not copy theme. Export it instead. ||| Не удалось скопировать тему. Экспортируйте её.
Could not copy. Select the prompt and copy it manually. ||| Не удалось скопировать. Выделите промпт и скопируйте вручную.
Could not copy. Select the text and copy it manually. ||| Не удалось скопировать. Выделите текст и скопируйте вручную.
Could not create key. ||| Не удалось создать ключ.
Could not create this key. Check your account status and try again. ||| Не удалось создать этот ключ. Проверьте статус аккаунта и повторите.
Could not download the wallpaper for export. ||| Не удалось скачать обои для экспорта.
Could not export theme. ||| Не удалось экспортировать тему.
Could not import image. ||| Не удалось импортировать изображение.
Could not import theme. ||| Не удалось импортировать тему.
Could not load auto-archive settings. ||| Не удалось загрузить настройки автоархивации.
Could not load GitHub. Try again. ||| Не удалось загрузить GitHub. Повторите попытку.
Could not load verification. ||| Не удалось загрузить проверку.
Could not open card setup. ||| Не удалось открыть настройку карты.
Could not save auto-archive settings. Try again. ||| Не удалось сохранить настройки автоархивации. Повторите попытку.
Could not save automatic top-up. ||| Не удалось сохранить автопополнение.
Could not save key. ||| Не удалось сохранить ключ.
Could not save this key. Check your account status and try again. ||| Не удалось сохранить этот ключ. Проверьте статус аккаунта и повторите.
Could not save this theme. ||| Не удалось сохранить эту тему.
Could not save your answers. ||| Не удалось сохранить ваши ответы.
Could not save your consent. ||| Не удалось сохранить согласие.
Could not start checkout. ||| Не удалось начать оплату.
Could not start verification. ||| Не удалось начать проверку.
Could not write .env in this project. ||| Не удалось записать .env в этом проекте.
Couldn’t change this hook. Try again ||| Не удалось изменить этот хук. Повторите попытку
Couldn’t confirm deletion. Try again. ||| Не удалось подтвердить удаление. Повторите попытку.
Couldn’t get a code. Try again. ||| Не удалось получить код. Повторите попытку.
Couldn’t get a line. Try again. ||| Не удалось получить строку. Повторите попытку.
Couldn’t import ||| Не удалось импортировать
Couldn’t load more matches. Try again. ||| Не удалось загрузить больше совпадений. Повторите попытку.
Couldn’t load the testers. ||| Не удалось загрузить тестировщиков.
Couldn’t load this. Reopen Settings to try again. ||| Не удалось загрузить. Откройте настройки заново и повторите.
Couldn’t load this. Try again. ||| Не удалось загрузить. Повторите попытку.
Couldn’t load your account standing. ||| Не удалось загрузить статус вашего аккаунта.
Couldn’t load your artifacts. ||| Не удалось загрузить ваши артефакты.
Couldn’t load your hooks ||| Не удалось загрузить ваши хуки
Couldn’t measure storage. ||| Не удалось измерить хранилище.
Couldn’t open it. ||| Не удалось открыть.
Couldn’t open the PDF. ||| Не удалось открыть PDF.
Couldn’t open your scratchpad. ||| Не удалось открыть ваш блокнот.
Couldn’t remove this worktree. ||| Не удалось удалить эту рабочую копию.
Couldn’t restore your account. Try again. ||| Не удалось восстановить аккаунт. Повторите попытку.
Couldn’t save shortcuts on this device. ||| Не удалось сохранить горячие клавиши на этом устройстве.
Couldn’t save shortcuts. Please try again. ||| Не удалось сохранить горячие клавиши. Повторите попытку.
Couldn’t save that change. Try again. ||| Не удалось сохранить это изменение. Повторите попытку.
Couldn’t save that. Try again. ||| Не удалось сохранить. Повторите попытку.
Couldn’t save. Try again. ||| Не удалось сохранить. Повторите попытку.
Couldn’t scan this computer ||| Не удалось просканировать этот компьютер
Couldn’t send it. Try again. ||| Не удалось отправить. Повторите попытку.
Couldn’t show this artifact. ||| Не удалось показать этот артефакт.
Couldn’t start checkout. Try again. ||| Не удалось начать оплату. Повторите попытку.
Couldn’t submit the appeal. Try again. ||| Не удалось отправить апелляцию. Повторите попытку.
Couldn’t unlink it. Try again. ||| Не удалось отвязать. Повторите попытку.
Counted beside your real ones, so one send can meet the limit on chats at a time. ||| Считаются вместе с реальными, чтобы один запуск мог достичь лимита на одновременные чаты.
Country ||| Страна
Country saved. ||| Страна сохранена.
Country verification isn’t available in this environment. ||| Подтверждение страны недоступно в этой среде.
Country verified. ||| Страна подтверждена.
Create a key ||| Создать ключ
Create API key ||| Создать ключ API
Create key ||| Создать ключ
Create projects, branch databases and run SQL from chat. ||| Создавайте проекты, ветвите базы данных и выполняйте SQL из чата.
Credit purchases awaiting completion. These funds have not been added to your available balance yet. ||| Покупки кредитов ожидают завершения. Эти средства ещё не добавлены в доступный баланс.
Credits ||| Кредиты
Credits appear after payment is verified. ||| Кредиты появятся после подтверждения оплаты.
Current selection ||| Текущий выбор
Current theme ||| Текущая тема
Custom ads ||| Своя реклама
Custom endpoint ||| Свой адрес API
Custom MCP servers ||| Свои серверы MCP
Custom OpenAI-compatible ||| Свой OpenAI-совместимый
Custom servers ||| Свои серверы
Cut ||| Вырезать
Daily hours balance unavailable ||| Баланс дневных часов недоступен
Daily spend ($) ||| Дневные траты ($)
Daily spend cap ||| Дневной лимит трат
Daily usage ||| Дневное использование
Data too long ||| Слишком длинные данные
Date ||| Дата
Deciding the appeal ||| Рассмотрение апелляции
Degree out of range ||| Значение вне диапазона
Delete my account ||| Удалить мой аккаунт
Delete preset ||| Удалить набор
Deleted. Settled chats are archived here. ||| Удалено. Завершённые чаты архивируются здесь.
Describe the issue or feature you’d like to see. ||| Опишите проблему или функцию, которую вы хотите видеть.
Desktop ||| Компьютер
Desktop notifications ||| Уведомления на компьютере
Desktop only ||| Только для компьютера
Developer API sections ||| Разделы API для разработчиков
Development builds don’t update themselves. ||| Сборки для разработки не обновляются сами.
Disable notifications when the app is focused ||| Отключать уведомления, когда окно приложения активно
Discard unsaved settings? ||| Отменить несохранённые настройки?
Discord account ||| Аккаунт Discord
Discord disconnected. ||| Discord отключён.
Discord isn’t available in this environment. ||| Discord недоступен в этой среде.
Discord linking is not available right now. ||| Привязка Discord сейчас недоступна.
Discover ||| Обзор
Display name ||| Отображаемое имя
Dithering ||| Дизеринг
Drag in a chat from this project ||| Перетащите чат из этого проекта
Drop-in auth, user profiles and organizations for React and Next.js. ||| Готовая авторизация, профили и организации для React и Next.js.
Duplicate ||| Дублировать
Each key lets an app make requests using your API credits. Paused keys count toward your key limit. ||| Каждый ключ позволяет приложению делать запросы за ваши кредиты API. Приостановленные ключи входят в лимит ключей.
Earlier ||| Раньше
Early-user plans ||| Тарифы для первых пользователей
Edit display name ||| Изменить отображаемое имя
Email sign-in ||| Вход по почте
Enable automatic top-up ||| Включить автопополнение
Enable notification permissions ||| Разрешите уведомления
Encrypted with your Freebuff account and never shown again. ||| Зашифрован вашим аккаунтом Freebuff и больше не показывается.
Errors, traces and replays for the app you are building, in one place. ||| Ошибки, трассировки и записи сессий вашего приложения в одном месте.
Every message you send from this browser gets a line, whichever side of the experiment your account is on. ||| Каждое сообщение из этого браузера получает строку, независимо от того, в какой группе эксперимента ваш аккаунт.
Everything else ||| Всё остальное
Exit preview ||| Выйти из предпросмотра
Export theme ||| Экспортировать тему
Fade position ||| Позиция затухания
Feedback sent. Thank you! ||| Отзыв отправлен. Спасибо!
File changes ||| Изменения файлов
File edits ||| Правки файлов
File reads ||| Чтения файлов
File writes ||| Записи файлов
Filter by API key ||| Фильтр по ключу API
Filter by model ||| Фильтр по модели
Filter by status ||| Фильтр по статусу
Filter themes ||| Фильтр тем
Filters ||| Фильтры
Final ban ||| Окончательная блокировка
Finish paying in your browser. Your balance updates here once the payment completes. ||| Завершите оплату в браузере. Баланс обновится здесь после завершения платежа.
Follow your remaining daily usage. ||| Следите за остатком дневного лимита.
For auto top-up only. Your plan’s card is changed under your plan. ||| Только для автопополнения. Карта тарифа меняется в разделе тарифа.
For crypto and more local payment options, choose Pay once. ||| Для крипты и других местных способов оплаты выберите «Разовый платёж».
For crypto and more local payment options, choose Yearly, then Pay once. ||| Для крипты и других местных способов оплаты выберите «Год», затем «Разовый платёж».
For example, Personal ||| Например, Personal
Freebuff couldn’t check your GitHub connection. ||| Freebuff не смог проверить подключение GitHub.
Freebuff Desktop runs the CLI installed on this computer for local chats. ||| Freebuff Desktop запускает CLI, установленный на этом компьютере, для локальных чатов.
Friend’s Freebuff email ||| Почта друга в Freebuff
From a template ||| Из шаблона
From Claude Code, Codex, Cursor or Antigravity ||| Из Claude Code, Codex, Cursor или Antigravity
Get a code ||| Получить код
Get an API key ||| Получить ключ API
Get verified ||| Пройти проверку
GitHub connected ||| GitHub подключён
GitHub connection ||| Подключение GitHub
GitHub connections aren’t available in this environment. ||| Подключения GitHub недоступны в этой среде.
Give every preview its own database branch, created in about a second. ||| Дайте каждому предпросмотру свою ветку базы данных, создаваемую примерно за секунду.
Good result ||| Хороший результат
Gradient ||| Градиент
Gradient direction ||| Направление градиента
Gradient style ||| Стиль градиента
Grant repository access on GitHub to get started. ||| Разрешите доступ к репозиториям на GitHub, чтобы начать.
Group ||| Группа
Group by ||| Группировать по
Grumpy grandpa, soft inside ||| Ворчливый дед, добрый внутри
Half ||| Наполовину
Has curly quotes or other special characters, so it can’t be turned on ||| Содержит фигурные кавычки или другие спецсимволы, поэтому не может включиться
Hide answers ||| Скрыть ответы
Hide API key ||| Скрыть ключ API
Hide the model picker. ||| Скрыть выбор модели.
Highlights ||| Света
His texts ||| Его тексты
Hook name ||| Название хука
Hours and plan ||| Часы и тариф
Hours aren’t available in this environment. ||| Часы недоступны в этой среде.
How Buffy reaches you when you are away. ||| Как Buffy связывается с вами, когда вас нет.
How much of the day’s limit is used, added to your real use. ||| Сколько дневного лимита использовано, плюс ваше реальное использование.
How much of the day’s limit is used. Your use adds to it. ||| Сколько дневного лимита использовано. Ваше использование прибавляется.
How to authenticate ||| Как авторизоваться
Hue ||| Оттенок
Hype guy, tries too hard ||| Хайповый парень, слишком старается
I accept that my plan benefits end immediately, with no refund ||| Я принимаю, что преимущества тарифа закончатся сразу, без возврата денег
I accept that my plan will not renew and the paid year is not refunded ||| Я принимаю, что тариф не продлится, а оплаченный год не возвращается
I can't turn it off ||| Я не могу это отключить
I consent to Freebuff and Didit processing my ID document and biometric data (facial geometry) as described above. ||| Я согласен на обработку Freebuff и Didit моего документа и биометрических данных (геометрии лица), как описано выше.
I did this myself, from my own account. I understand it will be checked, and that fake proof can get my account banned. ||| Я сделал это сам со своего аккаунта. Я понимаю, что это проверят, а за подделку аккаунт могут заблокировать.
Identity verification ||| Проверка личности
Identity verification is not available right now. Please try again later. ||| Проверка личности сейчас недоступна. Повторите позже.
Identity verified ||| Личность подтверждена
Identity-lock terms ||| Условия привязки личности
If you believe we made a mistake, contact support before creating another account. ||| Если вы считаете, что мы ошиблись, свяжитесь с поддержкой перед созданием другого аккаунта.
If your plan ends, any new plan comes with less monthly bonus, and this deal is never offered again. ||| Если тариф закончится, любой новый тариф будет с меньшим месячным бонусом, а это предложение больше не появится.
Image import is unavailable in this window. ||| Импорт изображений недоступен в этом окне.
Import and export ||| Импорт и экспорт
Import theme ||| Импортировать тему
Import theme file ||| Импортировать файл темы
Important context ||| Важный контекст
Important context for Buffy ||| Важный контекст для Buffy
In good standing ||| В хорошем статусе
In progress ||| В процессе
Include AGENTS.md ||| Включить AGENTS.md
Includes models added later. ||| Включает модели, добавленные позже.
Input ||| Ввод
Input tokens ||| Входные токены
Install Antigravity ||| Установить Antigravity
Installed on this computer ||| Установлено на этом компьютере
Instructions ||| Инструкции
Introductory first month, then the list price; ||| Первый месяц по вводной цене, затем обычная цена;
Invalid argument ||| Некорректный аргумент
Invert image ||| Инвертировать изображение
Join Discord ||| Вступить в Discord
Join the Freebuff Discord to receive your subscriber role. ||| Вступите в Discord Freebuff, чтобы получить роль подписчика.
Keep plan ||| Оставить тариф
Keep plan with ||| Оставить тариф с
Keep provider ||| Оставить поставщика
Key ||| Ключ
Key limits must fit within your account limits. ||| Лимиты ключа должны укладываться в лимиты аккаунта.
Key replaced. Choose this provider again in a Cloud chat to continue. ||| Ключ заменён. Выберите этого поставщика снова в облачном чате, чтобы продолжить.
Key replaced. Choose this provider again in the model picker to continue a task. ||| Ключ заменён. Выберите этого поставщика снова в выборе модели, чтобы продолжить задачу.
Key saved for ||| Ключ сохранён для
Key spending limits must fit within your account limits. ||| Лимиты трат ключа должны укладываться в лимиты аккаунта.
Key verified. ||| Ключ проверен.
Kind ||| Тип
Last used ||| Последнее использование
Leave a genuine comment in your own words. ||| Оставьте настоящий комментарий своими словами.
Leave blank to detect your model’s context window automatically. Enter a number to set your own limit. ||| Оставьте пустым, чтобы определить контекстное окно модели автоматически. Введите число, чтобы задать свой лимит.
Less than 16 minutes are left, so a pause would keep nothing. ||| Осталось меньше 16 минут, поэтому пауза ничего не сохранит.
Like the post, repost it, and leave a genuine comment in your own words. ||| Поставьте лайк, сделайте репост и оставьте настоящий комментарий своими словами.
Like the post. ||| Поставьте лайк посту.
Like the post. That’s all. ||| Поставьте лайк посту. Это всё.
Limited access ||| Ограниченный доступ
Limits cannot exceed your account limits. Leave a spending cap blank only when the account has no cap. ||| Лимиты не могут превышать лимиты аккаунта. Оставляйте лимит трат пустым, только если у аккаунта его нет.
Link another phone ||| Привязать другой телефон
Link copied. ||| Ссылка скопирована.
Link your Discord account. ||| Привяжите аккаунт Discord.
Link your phone ||| Привязать телефон
List my published sites ||| Показать мои опубликованные сайты
List on community page ||| Показать на странице сообщества
List price; ||| Обычная цена;
List the Tester page in your own Settings. ||| Показать страницу тестировщика в ваших настройках.
List view ||| Вид списком
Live in a full-access country? ||| Живёте в стране с полным доступом?
Load more projects ||| Загрузить ещё проекты
Load older chats ||| Загрузить старые чаты
Loading artifacts ||| Загрузка артефактов
Loading artifacts… ||| Загрузка артефактов…
Loading GitHub connection… ||| Загрузка подключения GitHub…
Loading models… ||| Загрузка моделей…
Loading older notifications ||| Загрузка старых уведомлений
Loading providers… ||| Загрузка поставщиков…
Loading your answers… ||| Загрузка ваших ответов…
Look up issues, stack traces and releases without leaving the chat. ||| Ищите ошибки, трассировки и релизы, не выходя из чата.
Low text contrast. ||| Низкий контраст текста.
Manage API ||| Управление API
Manage GitHub access ||| Управлять доступом GitHub
Manage in ||| Управлять в
Manage Redis databases and inspect keys from chat. ||| Управляйте базами Redis и смотрите ключи из чата.
Mask value out of range ||| Значение вне диапазона
Matching chats ||| Подходящие чаты
Max and Ultra need a plan. High closes at half, Efficient at all. Low runs two chats at a time. ||| Max и Ultra требуют тариф. High закрывается на половине, Efficient — в конце. Low запускает два чата одновременно.
Maximum API spending per day. This is a limit, not a charge. ||| Максимальные траты API в день. Это лимит, а не списание.
Maximum API spending per month. This is a limit, not a charge. ||| Максимальные траты API в месяц. Это лимит, а не списание.
Maximum number of API calls in one minute. ||| Максимальное число вызовов API в минуту.
Maximum number of API calls that can run at the same time. ||| Максимальное число одновременных вызовов API.
Maximum output tokens ||| Максимум выходных токенов
Maximum token usage in one minute. Tokens are the pieces of text a model reads and generates. ||| Максимальное использование токенов в минуту. Токены — это части текста, которые модель читает и создаёт.
MCP server ||| Сервер MCP
Mesh ||| Сетка
Middle ||| Средние тона
Midtones ||| Средние тона
Mise en place ||| Всё под рукой
Mobile number from ||| Номер телефона из
Model and plan ||| Модель и тариф
Model ID ||| ID модели
Model picker ||| Выбор модели
Model providers ||| Поставщики моделей
Monthly ceiling ($) ||| Месячный потолок ($)
Monthly limit ||| Месячный лимит
Monthly limit ($, optional) ||| Месячный лимит ($, необязательно)
Monthly spend ($) ||| Месячные траты ($)
Monthly spend cap ||| Месячный лимит трат
More matches ||| Ещё совпадения
Move Freebuff to Applications ||| Переместите Freebuff в «Программы»
My access ||| Мой доступ
My app ||| Моё приложение
Name (optional) ||| Имя (необязательно)
Name and email ||| Имя и почта
Name it after the app that uses it, and limit its spend if you like. ||| Назовите его по приложению, которое им пользуется, и при желании ограничьте траты.
Name the key. ||| Назовите ключ.
Navigation history ||| История навигации
Needs fixes ||| Нужно исправить
Nerdy know-it-all ||| Умник-зануда
Never ||| Никогда
New API key ||| Новый ключ API
New email ||| Новая почта
New plans get ||| Новые тарифы получают
Next.js with automatic OpenNext setup ||| Next.js с автоматической настройкой OpenNext
Nice theme! ||| Хорошая тема!
No answers yet. Freebuff asks a few quick questions while the agent works. ||| Ответов пока нет. Freebuff задаст несколько быстрых вопросов, пока агент работает.
No API keys yet. ||| Ключей API пока нет.
No API providers yet ||| Поставщиков API пока нет
No cap ||| Без лимита
No cards yet ||| Карт пока нет
No chats in this project yet ||| В этом проекте пока нет чатов
No country matches. ||| Страна не найдена.
No hooks ||| Нет хуков
No hours returned ||| Часы не возвращены
No limit ||| Без лимита
No line: the request to the model failed. ||| Нет строки: запрос к модели не удался.
No matches on this page. ||| На этой странице нет совпадений.
No matching branches ||| Подходящих веток нет
No matching chats ||| Подходящих чатов нет
No models are available yet. ||| Модели пока недоступны.
No models found. ||| Модели не найдены.
No new notifications ||| Нет новых уведомлений
No payments yet. ||| Платежей пока нет.
No plan ||| Без тарифа
No project ||| Без проекта
No providers found. Try “Custom”. ||| Поставщики не найдены. Попробуйте «Свой».
No requests match these filters. ||| Ни один запрос не подходит под фильтры.
No reselling or token misuse ||| Без перепродажи и злоупотребления токенами
No screenshot needed. We check with GitHub that your connected account starred it. ||| Скриншот не нужен. Мы проверим через GitHub, что ваш аккаунт поставил звезду.
No settings found ||| Настройки не найдены
No setup found ||| Настройки не найдены
No shortcuts found. ||| Горячие клавиши не найдены.
No worktrees ||| Нет рабочих копий
None added ||| Ничего не добавлено
None saved ||| Ничего не сохранено
None yet. ||| Пока ничего.
Not available in this environment. ||| Недоступно в этой среде.
Not installed ||| Не установлено
Not set ||| Не задано
Not verified. Your allowance follows your current connection. ||| Не подтверждено. Ваш лимит зависит от текущего подключения.
Note about the highlighted text ||| Заметка о выделенном тексте
Nothing archived in the loaded history. ||| В загруженной истории ничего не архивировано.
Nothing archived. Projects and chats you archive wait here until you restore or delete them. ||| Архив пуст. Проекты и чаты, которые вы архивируете, ждут здесь, пока вы их не восстановите или не удалите.
Nothing has run in this session yet. End it instead to get the hour back. ||| В этой сессии ещё ничего не запускалось. Завершите её, чтобы вернуть час.
Nothing matches these filters. ||| Ничего не подходит под фильтры.
Nothing shared with you yet. ||| С вами пока ничем не поделились.
Nothing to copy ||| Нечего копировать
Nothing to import ||| Нечего импортировать
Nothing to set for Buffy yet. ||| Для Buffy пока нечего настроить.
Notification sounds ||| Звуки уведомлений
Notify me about ||| Уведомлять о
On, needs a card ||| Вкл., нужна карта
On, needs attention ||| Вкл., требует внимания
One account per person ||| Один аккаунт на человека
One API key for models from Anthropic, OpenAI, Google and more. ||| Один ключ API для моделей Anthropic, OpenAI, Google и других.
One connection for your Freebuff account, used by Cloud chats and every Freebuff Desktop you sign in to. ||| Одно подключение для вашего аккаунта Freebuff: его используют облачные чаты и все Freebuff Desktop, где вы вошли.
One moment… ||| Минутку…
One sentence on what the agent is about to do, shown while a turn waits for its first output. ||| Одно предложение о том, что агент собирается делать, показывается, пока ход ждёт первого вывода.
One year, no renewal. More payment options, including crypto and mobile wallets. ||| Один год без продления. Больше способов оплаты, включая крипту и мобильные кошельки.
Only admin accounts can see this page while we test it. ||| Эту страницу во время теста видят только админы.
Only admin accounts see this page. You are signed in as ||| Эту страницу видят только админы. Вы вошли как
Only images can be attached. ||| Прикреплять можно только изображения.
Only in this browser. ||| Только в этом браузере.
Open a project folder in Freebuff to add the key to its .env. ||| Откройте папку проекта в Freebuff, чтобы добавить ключ в её .env.
Open Claude sign-in ||| Открыть вход в Claude
Open Discord ||| Открыть Discord
Open Freebuff Desktop to set up Antigravity on your computer. ||| Откройте Freebuff Desktop, чтобы настроить Antigravity на компьютере.
Open Messages ||| Открыть сообщения
Open sign-in page ||| Открыть страницу входа
Open this artifact from the library. ||| Откройте этот артефакт в библиотеке.
OpenAI API key ||| Ключ API OpenAI
Opening GitHub… ||| Открытие GitHub…
Opening PDF… ||| Открытие PDF…
OpenRouter, OpenAI-compatible ||| OpenRouter, совместимый с OpenAI
Opens it for you, without Skip. Records nothing. ||| Открывает его сам, без «Пропустить». Ничего не записывает.
Optional ||| Необязательно
Or open Google Play on this computer ||| Или откройте Google Play на этом компьютере
Or open the App Store on this computer ||| Или откройте App Store на этом компьютере
Orchestration and scripting ||| Оркестрация и скрипты
Original ||| Оригинал
Original colors ||| Исходные цвета
Other chats running ||| Другие запущенные чаты
Output ||| Вывод
Output tokens ||| Выходные токены
Overcommitted perfectionist ||| Перфекционист-трудоголик
Own ||| Свой
Paid upfront for one year ||| Оплата за год вперёд
Panel blur ||| Размытие панели
Panel transparency ||| Прозрачность панели
Parallel requests ||| Параллельные запросы
Paste the code ||| Вставьте код
Paste the code or redirect URL ||| Вставьте код или URL перенаправления
Paste the whole code Claude shows, with the part after the #. ||| Вставьте весь код, который показывает Claude, вместе с частью после #.
Paste your API key ||| Вставьте ваш ключ API
Pasted image ||| Вставленное изображение
Pattern ||| Узор
Pause session ||| Приостановить сессию
Pause session? ||| Приостановить сессию?
Pausing removes 15 mins due to cache. ||| Пауза отнимает 15 минут из-за кэша.
Pay now ||| Оплатить сейчас
Pay once ||| Разовый платёж
Pay once for a year ||| Разово за год
Pay once for the year, without auto-renewal ||| Разово за год, без автопродления
Pay to restore this plan, or choose a different monthly plan below. A plan change takes effect only after payment succeeds. ||| Оплатите восстановление тарифа или выберите другой месячный тариф ниже. Смена тарифа вступает в силу только после успешной оплаты.
Pay to restore this plan. Any card works. ||| Оплатите восстановление тарифа. Подойдёт любая карта.
Payment history ||| История платежей
Pending ||| Ожидает
People with the link ||| Все, у кого есть ссылка
Per 1M tokens. ||| За 1 млн токенов.
Per 1M tokens. Same price as the provider. ||| За 1 млн токенов. Та же цена, что у поставщика.
Pick a color from the screen ||| Выбрать цвет с экрана
Pick from screen ||| Выбрать с экрана
Pick one ||| Выберите один
Picker ||| Выбор
Pin ||| Закрепить
Pixel size ||| Размер пикселя
Plan cancelled. Paid perks have ended. ||| Тариф отменён. Платные привилегии закончились.
Plan cancelled. The failed renewal will not be charged. ||| Тариф отменён. Неудавшееся продление не будет списано.
Plan card ||| Карта тарифа
Plan change scheduled for your next renewal. ||| Смена тарифа запланирована на следующее продление.
Plan changes are not available yet ||| Смена тарифа пока недоступна
Plan, build and fix code from your terminal. ||| Планируйте, создавайте и исправляйте код из терминала.
Plans aren’t available in this environment. ||| Тарифы недоступны в этой среде.
Plans on sale ||| Тарифы в продаже
Point your phone’s camera at the code. ||| Наведите камеру телефона на код.
Popular models ||| Популярные модели
Postgres that branches like git ||| Postgres с ветками, как в git
Pre-sync projects to Cloud ||| Предсинхронизировать проекты с облаком
Prepaid credits ||| Предоплаченные кредиты
Preparing sign-in… ||| Подготовка входа…
Preset name ||| Название набора
Presets ||| Наборы
Press a key combination. Esc to cancel. ||| Нажмите сочетание клавиш. Esc — отмена.
Press keys… ||| Нажмите клавиши…
Preview the appeal flow ||| Предпросмотр подачи апелляции
Preview this phase without spending your daily allowance. Your chats run on that phase’s model. ||| Попробуйте эту фазу без траты дневного лимита. Ваши чаты работают на модели этой фазы.
Previous question ||| Предыдущий вопрос
Price ||| Цена
Price may change ||| Цена может измениться
Prices match each provider’s published rates. ||| Цены соответствуют опубликованным тарифам поставщиков.
Profile answers ||| Ответы профиля
Profile answers aren’t available in this environment. ||| Ответы профиля недоступны в этой среде.
Project chats ||| Чаты проекта
Project folder missing ||| Папка проекта не найдена
Project settings ||| Настройки проекта
Projects and chats ||| Проекты и чаты
Prompt copied. ||| Промпт скопирован.
Provider added. ||| Поставщик добавлен.
Provider API key ||| Ключ API поставщика
Provider base URL ||| Базовый URL поставщика
Provider connection name ||| Название подключения поставщика
Provider model ID ||| ID модели поставщика
Provider setup ||| Настройка поставщика
Providers ||| Поставщики
Proxy detected, verify country to unlock ||| Обнаружен прокси — подтвердите страну, чтобы открыть доступ
Publish to our community ||| Опубликовать в сообществе
Push to my phone ||| Отправить на телефон
QR code that opens Messages with your code ||| QR-код, открывающий сообщения с вашим кодом
QR code to get Freebuff on your phone ||| QR-код, чтобы установить Freebuff на телефон
Quick status line ||| Краткая строка статуса
Radial ||| Радиальный
Random ||| Случайно
Rate limits, caches and queues that scale to zero between requests. ||| Лимиты, кэши и очереди, которые обнуляются между запросами.
Read ||| Чтение
Read the docs yet? ||| Уже читали документацию?
Ready ||| Готово
Ready to confirm. ||| Готово к подтверждению.
Reason ||| Причина
Receipt ||| Квитанция
Recent chats ||| Недавние чаты
Recent requests ||| Недавние запросы
Recent rewards ||| Недавние награды
Recent signups ||| Недавние регистрации
Recent usage ||| Недавнее использование
Refill ($) ||| Пополнение ($)
Refresh ||| Обновить
Refresh connection ||| Обновить подключение
Refreshing repositories… ||| Обновление репозиториев…
Remote devices ||| Удалённые устройства
Remove provider ||| Удалить поставщика
Remove the blank lines from the command ||| Уберите пустые строки из команды
Remove the spaces at the end of each line ||| Уберите пробелы в конце каждой строки
Rename hook ||| Переименовать хук
Renew for another year ||| Продлить ещё на год
Renew or change plans from ||| Продлевайте или меняйте тариф из
Replace card ||| Заменить карту
Replace key ||| Заменить ключ
Replaces Sites on the side rail with Community in this browser. ||| Заменяет «Сайты» на боковой панели на «Сообщество» в этом браузере.
Repost it from your connected account. ||| Сделайте репост из подключённого аккаунта.
Request a review ||| Запросить проверку
Requests per minute ||| Запросов в минуту
Requests spend a prepaid USD balance. Start with $10 or more. ||| Запросы тратят предоплаченный баланс в USD. Начните с $10 или больше.
Requests stop once this key spends this much in a month. ||| Запросы остановятся, когда этот ключ потратит столько за месяц.
Reserved ||| Зарезервировано
Reset ||| Сбросить
Reset all ||| Сбросить всё
Resets ||| Сбросы
Resize left sidebar ||| Изменить ширину левой панели
Resize settings sidebar ||| Изменить ширину панели настроек
Restart the Freebuff CLI or Desktop to pick it back up. ||| Перезапустите Freebuff CLI или Desktop, чтобы продолжить.
Restore my account ||| Восстановить мой аккаунт
Results ||| Результаты
Resume ||| Продолжить
Rethink ||| Переосмыслить
Retry status check ||| Повторить проверку статуса
Review complete ||| Проверка завершена
Review MCP tools ||| Проверить инструменты MCP
Review outcome ||| Результат проверки
Reviewing your account ||| Проверка вашего аккаунта
Revoke ||| Отозвать
Revoke key ||| Отозвать ключ
Rewards are extra Freebuff usage, not cash. Please follow each site’s own rules. ||| Награды — это дополнительное использование Freebuff, а не деньги. Соблюдайте правила каждого сайта.
Role cards ||| Карты ролей
Rules and appeals ||| Правила и апелляции
Runs Claude Code in Cloud chats and in Freebuff Desktop, on your Claude subscription or an Anthropic API key. ||| Запускает Claude Code в облачных чатах и Freebuff Desktop по подписке Claude или ключу API Anthropic.
Runs Codex in Cloud chats and in Freebuff Desktop, on your OpenAI sign-in or an OpenAI API key. ||| Запускает Codex в облачных чатах и Freebuff Desktop по входу в OpenAI или ключу API OpenAI.
Runs the Antigravity CLI on this computer with your Google account. Choose it in the model picker for a local Code chat. ||| Запускает Antigravity CLI на этом компьютере с вашим аккаунтом Google. Выберите его в выборе модели для локального чата Code.
Said STOP: Buffy won’t text first until it texts him again. ||| Вы ответили STOP: Buffy не напишет первым, пока вы снова не напишете ей.
Saturation and brightness ||| Насыщенность и яркость
Save 22% ||| Экономия 22%
Save automatic top-up ||| Сохранить автопополнение
Save name ||| Сохранить имя
Save provider ||| Сохранить поставщика
Save replacement key ||| Сохранить новый ключ
Save your API key ||| Сохраните ваш ключ API
Saved in this browser. Some keys are reserved by your browser. ||| Сохранено в этом браузере. Некоторые клавиши заняты браузером.
Saved in your OS credential store, never in project files. ||| Сохраняется в хранилище учётных данных ОС, никогда — в файлах проекта.
Saved on this computer. ||| Сохранено на этом компьютере.
Saved on this device. ||| Сохранено на этом устройстве.
Saved to your account. ||| Сохранено в вашем аккаунте.
Saved to your Freebuff account. ||| Сохранено в вашем аккаунте Freebuff.
Saving a card charges nothing and leaves auto top-up off. ||| Сохранение карты ничего не списывает и не включает автопополнение.
Saving with automatic top-up enabled authorizes charges to your saved card, up to this monthly ceiling. ||| Сохранение с включённым автопополнением разрешает списания с сохранённой карты в пределах этого месячного потолка.
Scan again ||| Сканировать снова
Scan for app ||| Сканировать приложение
Scan the code with your Android phone ||| Отсканируйте код телефоном Android
Scan the code with your iPhone ||| Отсканируйте код iPhone
Scan this computer ||| Просканировать этот компьютер
Scan with your phone’s camera and send the text. Or text ||| Отсканируйте камерой телефона и отправьте текст. Или напишите
Search artifacts ||| Поиск артефактов
Search branches ||| Поиск веток
Search countries ||| Поиск стран
Search models ||| Поиск моделей
Search providers… ||| Поиск поставщиков…
Section ||| Раздел
See all models ||| Все модели
See the stack trace before your users report it ||| Увидьте трассировку раньше пользователей
Select a preset ||| Выберите набор
Select all ||| Выбрать всё
Select matching items ||| Выбрать подходящие элементы
Select your country ||| Выберите страну
Selected models ||| Выбранные модели
Selected target ||| Выбранная цель
Self-service appeal unavailable ||| Самостоятельная апелляция недоступна
Send codes ||| Отправить коды
Send highlighted text ||| Отправить выделенный текст
Send new codes ||| Отправить новые коды
Serve this account as ||| Обслуживать этот аккаунт как
Serverless Postgres that branches like git ||| Бессерверный Postgres с ветками, как в git
Serverless Redis with a free tier ||| Бессерверный Redis с бесплатным тарифом
Serverless Redis, pay per request ||| Бессерверный Redis, оплата за запросы
Session paused ||| Сессия приостановлена
Sessions by model ||| Сессии по моделям
Show Community ||| Показать сообщество
Show companion ||| Показать компаньона
Show it for me ||| Показать мне
Show it on my turns ||| Показывать в моих ходах
Show older ||| Показать старые
Show only the default model’s effort slider. ||| Показывать ползунок усилий только для модели по умолчанию.
Show sponsor ||| Показать спонсора
Show the Earn tab ||| Показать вкладку «Заработок»
Show the effort slider with Choose model. ||| Показывать ползунок усилий при выборе модели.
Show the line ||| Показать строку
Show the picker as ||| Показывать выбор как
Show the Tester page for me ||| Показать мне страницу тестировщика
Show the welcome ||| Показать приветствие
Sign and continue ||| Подписать и продолжить
Sign in again ||| Войти снова
Sign in to Claude, then paste the code Claude shows you here. ||| Войдите в Claude, затем вставьте сюда код, который он покажет.
Sign in to send feedback ||| Войдите, чтобы отправить отзыв
Sign in to view your sites. ||| Войдите, чтобы увидеть ваши сайты.
Sign in with a code instead ||| Войти по коду
Sign in with that provider using this account’s email before linking it. ||| Войдите к этому поставщику с почтой этого аккаунта, прежде чем привязать его.
Sign out of Codex? Its models are removed too. ||| Выйти из Codex? Его модели тоже будут удалены.
Sign-in link ||| Ссылка для входа
Sign-in methods aren’t available in this environment. ||| Способы входа недоступны в этой среде.
Signature recorded ||| Подпись записана
Signed ||| Подписано
Signed in. ||| Вы вошли.
Signing out… ||| Выход…
Signup status ||| Статус регистрации
Silence my phone while I’m at my computer ||| Не уведомлять телефон, пока я за компьютером
Sites usage limit reached. Try again later. ||| Достигнут лимит использования сайтов. Повторите позже.
Skills, commands and instructions ||| Навыки, команды и инструкции
Skip all these questions ||| Пропустить все вопросы
Skip this question ||| Пропустить вопрос
Skipped ||| Пропущено
Something worked especially well ||| Что-то работало особенно хорошо
Sort ||| Сортировка
Source changed ||| Источник изменён
Speech-to-text and text-to-speech APIs with streaming built in. ||| API распознавания и синтеза речи со встроенным потоковым режимом.
Spend ||| Траты
Spend by model ||| Траты по моделям
Spend, abuse, advertisers, models and the rest. ||| Траты, злоупотребления, рекламодатели, модели и прочее.
Sponsored posts landing page ||| Страница спонсорских постов
Star the repository. That’s all. ||| Поставьте звезду репозиторию. Это всё.
Start appeal ||| Начать апелляцию
Start free ||| Начать бесплатно
Start from ||| Начало
Startup script ||| Стартовый скрипт
Static website ||| Статический сайт
Still not working? You can request a review of your region. ||| Всё ещё не работает? Вы можете запросить проверку вашего региона.
Stop Buffy paying with these cards ||| Запретить Buffy платить этими картами
Stop or finish the running turn before pausing. ||| Остановите или завершите текущий ход перед паузой.
Storage by kind ||| Хранилище по типам
Streak reward ||| Награда за серию
Streak rewards ||| Награды за серию
Subscribe to ||| Подписаться на
Subscriber role active. ||| Роль подписчика активна.
Subscriptions are not available on this account. ||| Подписки недоступны для этого аккаунта.
Suggested ||| Предложено
Surface fade ||| Затухание поверхности
Suspended ||| Заблокирован
Switch at renewal ||| Сменить при продлении
Talk it through with the team and other testers. ||| Обсудите с командой и другими тестировщиками.
Tap one to continue ||| Нажмите на один, чтобы продолжить
Tasks keep the old key until you choose this provider again in the model picker. ||| Задачи используют старый ключ, пока вы снова не выберете этого поставщика в выборе модели.
Tasks using it stop before their next model request. Choose another model to continue the same conversation. ||| Задачи, использующие его, остановятся перед следующим запросом к модели. Выберите другую модель, чтобы продолжить тот же разговор.
Tell us a little more ||| Расскажите подробнее
Tell us more ||| Расскажите подробнее
Tell us what went wrong or what you’d like to see. ||| Расскажите, что пошло не так или что вы хотели бы видеть.
Templates only ||| Только шаблоны
Terminal commands ||| Команды терминала
Test A ||| Тест A
Test B ||| Тест B
Tester feedback ||| Отзыв тестировщика
Testers ||| Тестировщики
Text actions ||| Действия с текстом
Text Buffy ||| Написать Buffy
Thanks, we have it. ||| Спасибо, мы получили это.
Thanks, your verification is complete. ||| Спасибо, проверка завершена.
Thanks. We read every message. ||| Спасибо. Мы читаем каждое сообщение.
That did not open. Try again. ||| Не открылось. Повторите попытку.
That isn’t an Anthropic key (sk-ant-…). ||| Это не ключ Anthropic (sk-ant-…).
That isn’t an OpenAI API key (sk-…). ||| Это не ключ API OpenAI (sk-…).
That provider belongs to another Freebuff account. ||| Этот поставщик принадлежит другому аккаунту Freebuff.
The advertiser side of Earn. Open to everyone; what it sells is delivered by Earn, which is admin only. ||| Рекламная сторона «Заработка». Открыта всем; то, что она продаёт, выполняет «Заработок», доступный только админам.
The agent missed or broke something ||| Агент что-то упустил или сломал
The agreement you signed still applies: this was the account’s one appeal. ||| Подписанное соглашение всё ещё действует: это была единственная апелляция аккаунта.
The appeal flow as a suspended account sees it. Nothing is signed, sent or charged. ||| Подача апелляции глазами заблокированного аккаунта. Ничего не подписывается, не отправляется и не списывается.
The Developer API isn’t available in this environment. ||| API для разработчиков недоступен в этой среде.
The image could not be saved. ||| Не удалось сохранить изображение.
The image took too long to load. Try downloading it and choosing the file. ||| Изображение загружалось слишком долго. Скачайте его и выберите файл.
The import was interrupted ||| Импорт был прерван
The key was created, but its secret was not returned. Revoke it and create another. ||| Ключ создан, но его секрет не получен. Отзовите его и создайте новый.
The key was created, but its secret was not returned. Revoke it in API keys and try again. ||| Ключ создан, но его секрет не получен. Отзовите его в разделе ключей API и повторите.
The latest 50, newest first. ||| Последние 50, сначала новые.
The model list and Daily hours. ||| Список моделей и дневные часы.
The monthly ceiling must cover at least one refill. ||| Месячный потолок должен покрывать хотя бы одно пополнение.
The new sidebar… ||| Новая боковая панель…
The plans page and Billing show this plan as yours. Buying is off while it is set. ||| Страница тарифов и «Оплата» показывают этот тариф как ваш. Покупка отключена, пока он установлен.
The plans page and Billing show your own plan. ||| Страница тарифов и «Оплата» показывают ваш собственный тариф.
The preview went blank after I renamed a file ||| Предпросмотр стал пустым после переименования файла
The slider for everyone: no model list, no hours. ||| Ползунок для всех: без списка моделей и часов.
The slider, the plans page and Billing treat you as having no plan. ||| Ползунок, страница тарифов и «Оплата» считают, что у вас нет тарифа.
The theme couldn’t be shared. Try again. ||| Не удалось поделиться темой. Повторите попытку.
Theme colors ||| Цвета темы
There is nothing to verify on this account right now. ||| Сейчас для этого аккаунта нечего проверять.
These limits apply to the combined activity of all your API keys. Each key can have lower limits, but cannot exceed these. ||| Эти лимиты применяются к общей активности всех ваших ключей API. У каждого ключа могут быть меньшие лимиты, но не больше этих.
Third-party clients ||| Сторонние клиенты
This account has been suspended because the identity verified on it is already used on another Freebuff account. ||| Аккаунт заблокирован: подтверждённая личность уже используется в другом аккаунте Freebuff.
This account has used all of its verification attempts. Contact support if you need another. ||| Аккаунт исчерпал все попытки проверки. Свяжитесь с поддержкой, если нужна ещё.
This account is no longer an admin. ||| Этот аккаунт больше не админ.
This account isn’t suspended. Accounts that break the rules below are. ||| Этот аккаунт не заблокирован. Блокируют аккаунты, нарушающие правила ниже.
This account needs to verify its identity. ||| Этому аккаунту нужно подтвердить личность.
This account requires ID verification before it can start a free session. ||| Этому аккаунту нужна проверка документа, прежде чем начать бесплатную сессию.
This artifact was deleted, or you no longer have access to it. ||| Этот артефакт удалён или у вас больше нет к нему доступа.
This can’t be undone. Files on your computer aren’t touched. ||| Это нельзя отменить. Файлы на вашем компьютере не затрагиваются.
This chat has no running session to pause. ||| В этом чате нет активной сессии для паузы.
This closes your account and signs you out everywhere. Your data is kept, and support can restore the account if you ask. ||| Это закроет аккаунт и выйдет из него везде. Данные сохраняются, и поддержка может восстановить аккаунт по запросу.
This connection goes through a proxy. Turn it off, or verify your country from home internet or mobile data, to unlock full access. ||| Подключение идёт через прокси. Отключите его или подтвердите страну через домашний интернет или мобильные данные, чтобы открыть полный доступ.
This connection looks like a VPN or proxy, so a smaller allowance applies while you use it. ||| Подключение похоже на VPN или прокси, поэтому при нём действует меньший лимит.
This connection looks like a VPN. Turn it off, or verify your country from home internet or mobile data, to unlock full access. ||| Подключение похоже на VPN. Отключите его или подтвердите страну через домашний интернет или мобильные данные, чтобы открыть полный доступ.
This Discord account claimed its join reward on another Freebuff account. ||| Этот аккаунт Discord уже получил награду за присоединение в другом аккаунте Freebuff.
This feature is not available on the shared staging services. ||| Эта функция недоступна на общих тестовых сервисах.
This image could not be opened. Try a PNG, JPEG, or WebP file. ||| Не удалось открыть изображение. Попробуйте файл PNG, JPEG или WebP.
This image is too detailed to save. Try a smaller image. ||| Изображение слишком детальное для сохранения. Попробуйте изображение меньше.
This key is shown once. Keep it out of browser code and source control. ||| Этот ключ показывается один раз. Не храните его в коде браузера и системе контроля версий.
This network is listed as a proxy, often because of a bandwidth-sharing app on a device here. Verify your country to unlock full access. ||| Эта сеть указана как прокси, часто из-за приложения для обмена трафиком на устройстве здесь. Подтвердите страну, чтобы открыть полный доступ.
This permanently disables the key. ||| Это навсегда отключит ключ.
This reward was already paid to another Freebuff account on this device. ||| Эта награда уже выплачена другому аккаунту Freebuff на этом устройстве.
This sign-in link expired. Sign in again to get a fresh link. ||| Ссылка для входа истекла. Войдите снова, чтобы получить новую.
This site does not allow image imports. Download the image, then choose the file instead. ||| Этот сайт не разрешает импорт изображений. Скачайте изображение и выберите файл.
This site is unavailable. ||| Этот сайт недоступен.
This suspension can't be appealed here. If you believe it's a mistake, email support from the address you sign in with. ||| Эту блокировку нельзя обжаловать здесь. Если вы считаете это ошибкой, напишите в поддержку с адреса, под которым входите.
This wallpaper source is not supported. ||| Этот источник обоев не поддерживается.
This week ||| На этой неделе
Tier 1 ||| Уровень 1
Tier 2 ||| Уровень 2
Tier 3 ||| Уровень 3
Time ||| Время
Timeout in seconds ||| Тайм-аут в секундах
Timeout in seconds (optional) ||| Тайм-аут в секундах (необязательно)
Timeout is 1 to 60 seconds ||| Тайм-аут от 1 до 60 секунд
To ||| Кому
To do ||| Сделать
To-do list ||| Список дел
Today’s usage ||| Сегодняшнее использование
Toggle overview ||| Переключить обзор
Toggle scratchpad ||| Переключить блокнот
Tokens ||| Токены
Tokens per minute ||| Токенов в минуту
Too long to show for approval ||| Слишком длинно для показа на одобрение
Tool ||| Инструмент
Tool name ||| Название инструмента
Tools ||| Инструменты
Top-up amount ||| Сумма пополнения
Try a different typeface and lighter type on the workspace. Only you see it, in this browser. ||| Попробуйте другой шрифт и более лёгкое начертание в рабочей области. Это видите только вы, в этом браузере.
Try a message ||| Попробуйте сообщение
Try again, or download the latest installer. ||| Повторите попытку или скачайте новый установщик.
Try him out ||| Попробовать
Try Neon ||| Попробовать Neon
Try the new slider and the plans page in each state: a group, how much of today is used, other chats running, and a plan. ||| Попробуйте новый ползунок и страницу тарифов в разных состояниях: группа, сколько использовано сегодня, другие запущенные чаты и тариф.
Turn it on under Credits to refill automatically when your balance runs low. ||| Включите его в разделе «Кредиты», чтобы пополнять автоматически при низком балансе.
Turn off your VPN or proxy first ||| Сначала отключите VPN или прокси
Type your full legal name to sign ||| Введите ваше полное настоящее имя для подписи
Type your full name to sign. ||| Введите полное имя для подписи.
Ultra closes at 40% on Premium and 30% on Ultra, Max at half, High at all; then one chat at a time. Buying is off while a plan is set. ||| Ultra закрывается на 40% на Premium и 30% на Ultra, Max — на половине, High — в конце; затем по одному чату. Покупка отключена, пока установлен тариф.
Ultra needs a plan. Max closes at half, High at all; then Efficient and Instant run one chat at a time. ||| Ultra требует тариф. Max закрывается на половине, High — в конце; затем Efficient и Instant работают по одному чату.
Unassigned ||| Без назначения
Unavailable ||| Недоступно
Unified ||| Единый
Unlimited usage ||| Безлимитное использование
Unlink ||| Отвязать
Unlock API keys ||| Разблокировать ключи API
Unpin ||| Открепить
Unreachable ||| Недоступно
Update Antigravity ||| Обновить Antigravity
Update available ||| Доступно обновление
Update available for the Antigravity CLI. ||| Доступно обновление Antigravity CLI.
Update Desktop ||| Обновить Desktop
Update Freebuff Desktop to set up Antigravity. ||| Обновите Freebuff Desktop, чтобы настроить Antigravity.
Update Freebuff Desktop to sign in with Google. ||| Обновите Freebuff Desktop, чтобы войти через Google.
Updates are unavailable ||| Обновления недоступны
Updates aren’t available in development builds ||| Обновления недоступны в сборках для разработки
Upgrades start a new month. Stripe shows the credit for unused paid time and the total before you pay. ||| Повышение тарифа начинает новый месяц. Stripe покажет зачёт за неиспользованное оплаченное время и итог до оплаты.
Usage agreement ||| Соглашение об использовании
Usage rules ||| Правила использования
USD per 1M tokens, the price each request is charged at. ||| USD за 1 млн токенов — цена каждого запроса.
Use a hook name without special control characters ||| Используйте имя хука без специальных управляющих символов
Use a public HTTPS endpoint. ||| Используйте публичный HTTPS-адрес.
Use a public HTTPS image link without a password or custom port. ||| Используйте публичную HTTPS-ссылку на изображение без пароля и нестандартного порта.
Use at most 8 spaces in a row ||| Используйте не больше 8 пробелов подряд
Use Freebuff as a limited-access or a full-access account would. ||| Используйте Freebuff как аккаунт с ограниченным или полным доступом.
Use HTTPS, or HTTP for a server on this computer. ||| Используйте HTTPS или HTTP для сервера на этом компьютере.
Use it in a project ||| Использовать в проекте
Use limits your model supports. ||| Используйте лимиты, которые поддерживает ваша модель.
Use your GitHub repositories in cloud chats on web and desktop. ||| Используйте репозитории GitHub в облачных чатах в вебе и на компьютере.
Used today ||| Использовано сегодня
Used yesterday ||| Использовано вчера
Username ||| Имя пользователя
Value out of range ||| Значение вне диапазона
Verification is busy right now, so you can continue for now. We may ask again later. ||| Проверка сейчас загружена, поэтому пока можно продолжить. Позже мы можем спросить снова.
Verification required ||| Требуется проверка
Verified ||| Подтверждено
Verified country ||| Подтверждённая страна
Verify a mobile number from there to restore full access. It can take a few minutes to apply everywhere. ||| Подтвердите номер телефона оттуда, чтобы вернуть полный доступ. Это может занять несколько минут.
Verify my identity ||| Подтвердить личность
Verify your ID next. ||| Далее подтвердите документ.
Verify your identity with a photo of your ID and a short selfie to get a verified badge. ||| Подтвердите личность фото документа и коротким селфи, чтобы получить значок проверки.
Verify your phone ||| Подтвердить телефон
Version ||| Версия
View community listing ||| Посмотреть в сообществе
View receipt ||| Посмотреть квитанцию
We could not verify this account: Freebuff allows one free account per person. If you think this is a mistake, contact support. ||| Мы не смогли проверить этот аккаунт: Freebuff разрешает один бесплатный аккаунт на человека. Если это ошибка, свяжитесь с поддержкой.
We couldn’t confirm your region yet. Keep using Freebuff from your usual home or mobile connection and try again later. ||| Мы пока не смогли подтвердить ваш регион. Пользуйтесь Freebuff через обычный домашний или мобильный интернет и повторите позже.
Web ||| Веб
Welcome ||| Добро пожаловать
What Buffy pays with when he shops for you. ||| Чем Buffy платит, когда покупает для вас.
What I’m working on ||| Над чем я работаю
What kind of feedback is this? ||| Что это за отзыв?
What works, what doesn’t, what you’d change. It goes straight to the team. ||| Что работает, что нет, что бы вы изменили. Это попадёт прямо к команде.
When ||| Когда
When a running chat outlasts its hour, buy the next hour so it keeps going. ||| Когда запущенный чат превышает час, купите следующий час, чтобы он продолжил работу.
When on, a site you publish to Production is listed on the community page. One already listed stays until you remove it from its page. ||| Если включено, сайт, опубликованный в Production, попадает на страницу сообщества. Уже добавленный остаётся, пока вы не уберёте его со страницы сайта.
Where a new advertiser starts. Public. ||| С чего начинает новый рекламодатель. Публично.
Which country are you in? ||| В какой вы стране?
Why hours, not Freebucks ||| Почему часы, а не Freebucks
Work with your local files, run commands and build apps. ||| Работайте с локальными файлами, запускайте команды и создавайте приложения.
Working on ||| В работе
Workspace design ||| Дизайн рабочей области
Worktrees ||| Рабочие копии
Write ||| Запись
Write anything for Buffy to see, or type / for blocks ||| Напишите что-нибудь для Buffy или введите / для блоков
Write your own post in the community the campaign names. ||| Напишите свой пост в сообществе, указанном в кампании.
Wrong region? You can request a review. ||| Не тот регион? Вы можете запросить проверку.
Yearly ||| Год
Yearly payment ||| Годовая оплата
You can keep your plan with ||| Вы можете сохранить тариф с
You earned every streak theme. They’re yours to keep. ||| Вы заработали все темы за серию. Они остаются вашими.
You have 50 hooks, the most there can be ||| У вас 50 хуков — это максимум
You joined before the new-member reward began. ||| Вы присоединились до начала награды для новых участников.
You just unlocked ||| Вы только что открыли
You see this page because you test the new design. Switch to it at the foot of Appearance. Your feedback is kept with your account. ||| Вы видите эту страницу, потому что тестируете новый дизайн. Переключиться на него можно внизу раздела «Внешний вид». Ваш отзыв сохраняется в аккаунте.
You will lose your special rate for good. ||| Вы навсегда потеряете свою особую цену.
You’re on the latest version ||| У вас последняя версия
You’re up to date ||| Обновления не требуются
Your account ||| Ваш аккаунт
Your account already has different instructions ||| В вашем аккаунте уже есть другие инструкции
Your account cannot access Sites. ||| Ваш аккаунт не имеет доступа к «Сайтам».
Your account has limited access. If you think this is wrong, you can request a review of your region. ||| У вашего аккаунта ограниченный доступ. Если это ошибка, запросите проверку региона.
Your account is reinstated ||| Ваш аккаунт восстановлен
Your account’s API providers ||| Поставщики API вашего аккаунта
Your API providers ||| Ваши поставщики API
Your coding companion. It watches Freebuff work while you get on with other things. ||| Ваш компаньон для кода. Он следит за работой Freebuff, пока вы занимаетесь другим.
Your companion ||| Ваш компаньон
Your connection ||| Ваше подключение
Your Discord account was less than 7 days old when you joined. This reward is not available. ||| Вашему аккаунту Discord было меньше 7 дней на момент вступления. Эта награда недоступна.
Your draft will stay here while you finish signing in. ||| Ваш черновик останется здесь, пока вы завершаете вход.
Your early-user plan ||| Ваш тариф для первых пользователей
Your existing setup was kept ||| Ваша текущая настройка сохранена
Your ID couldn't be used for this account. ||| Ваш документ нельзя использовать для этого аккаунта.
Your identity is verified and locked to this account. ||| Ваша личность подтверждена и привязана к этому аккаунту.
Your identity verification. ||| Ваша проверка личности.
Your invite ||| Ваше приглашение
Your last verification was not finished in time. You can start a new one. ||| Прошлая проверка не была завершена вовремя. Вы можете начать новую.
Your name ||| Ваше имя
Your number isn’t verified yet. Enter the code we sent. ||| Ваш номер ещё не подтверждён. Введите код, который мы отправили.
Your own access, as decided by your connection and country. ||| Ваш доступ, определённый подключением и страной.
Your own account’s group, else limited’s. ||| Группа вашего аккаунта, иначе — ограниченная.
Your own account’s picker. ||| Выбор модели вашего аккаунта.
Your own AI providers aren’t available in this environment. ||| Ваши собственные поставщики ИИ недоступны в этой среде.
Your plan renews on this card. Auto top-up has its own. ||| Ваш тариф продлевается на эту карту. У автопополнения своя.
Your plan stays active ||| Ваш тариф остаётся активным
Your question for the agent ||| Ваш вопрос агенту
Your region is confirmed; full access is back. It can take up to an hour to apply everywhere. ||| Ваш регион подтверждён, полный доступ вернулся. На применение везде может уйти до часа.
Your region is confirmed. It can take up to an hour to apply everywhere. ||| Ваш регион подтверждён. На применение везде может уйти до часа.
Your renewal payment didn’t go through ||| Платёж за продление не прошёл
Your repositories are available in cloud chats on web and desktop. ||| Ваши репозитории доступны в облачных чатах в вебе и на компьютере.
Your skills ||| Ваши навыки
Your verification could not be completed. ||| Не удалось завершить проверку.
Your verification is being reviewed. This page will update when it is done. ||| Ваша проверка рассматривается. Страница обновится, когда она завершится.
Your verification is waiting for you to finish it. ||| Ваша проверка ждёт, пока вы её завершите.
Your wallet hours balance is not available yet. ||| Баланс часов кошелька пока недоступен.
Yours ||| Ваше
Zero tolerance ||| Нулевая терпимость

# --- Настройки: ревизия 2 (вкладки настроек, подсказки, динамические строки) ---
Companions ||| Компаньоны
Billing ||| Оплата
on this Mac ||| на этом Mac
on this PC ||| на этом ПК
on this computer ||| на этом компьютере
About Worktrees ||| О рабочих копиях
Removing a worktree commits its changes to its chat’s branch, and opening the chat brings it back. Freebuff removes one on its own after its chat sits idle for two weeks. Sizes count dependencies shared with other copies in full, so removing one can free less. ||| Удаление рабочей копии сохраняет её изменения в ветку чата, а открытие чата возвращает её. Freebuff сам удаляет копию после двух недель простоя чата. Размеры считают общие зависимости целиком, поэтому удаление может освободить меньше места.
1 day ||| 1 день
3 days ||| 3 дня
7 days ||| 7 дней
1 week ||| 1 неделя
2 weeks ||| 2 недели
Chats that finish ||| Завершённые чаты
Questions from Freebuff ||| Вопросы от Freebuff
Buffy reminders ||| Напоминания Buffy
Buffy could not run ||| (Buffy не смогла запуститься)
Streak reminders ||| Напоминания о серии
This is the country I'm in, and I'm not using a VPN, proxy or iCloud Private Relay. If my connection is in a different country, my account may be set to that country's access. ||| Я нахожусь в этой стране и не использую VPN, прокси или iCloud Private Relay. Если моё подключение из другой страны, доступ к аккаунту может быть установлен по этой стране.
Country calling code ||| Код страны
Mobile number ||| Номер телефона
Send code ||| Отправить код
These choose which sponsors you see in Freebuff. They stay with Freebuff and are never sent to ad networks. Change or clear any of them; your reward hours are kept. ||| Они определяют, каких спонсоров вы видите в Freebuff. Данные хранятся в Freebuff и никогда не передаются в рекламные сети. Измените или очистите их — награды в часах сохранятся.
Your answers to Freebuff's quick questions. They choose which sponsors you see in Freebuff, stay with Freebuff and are never sent to ad networks. ||| Ваши ответы на быстрые вопросы Freebuff. Они определяют, каких спонсоров вы видите в Freebuff, хранятся в Freebuff и никогда не передаются в рекламные сети.
About Profile answers ||| Об ответах профиля
Russia ||| Россия
Show answers ||| Показать ответы
Verify country ||| Подтвердить страну
Refer friends to unlock themes ||| Приглашайте друзей, чтобы открыть темы
Reach a 7-day streak to unlock ||| Достигните серии 7 дней, чтобы открыть
Streak Fire preset ||| Тема «Огненная серия»
Dark preset ||| Тёмная тема
Light preset ||| Светлая тема
OG Shine preset ||| Тема OG Shine
Alpine preset ||| Тема «Альпы»
Dune preset ||| Тема «Дюна»
Tide preset ||| Тема «Прилив»
Blossom preset ||| Тема «Цветение»
Orbit preset ||| Тема «Орбита»
After rain preset ||| Тема «После дождя»
Ember preset ||| Тема «Уголёк»
Kanagawa preset ||| Тема «Канагава»
Aurora preset ||| Тема «Аврора»
Violet hour preset ||| Тема «Фиолетовый час»
Phosphor preset ||| Тема «Фосфор»
Mirage preset ||| Тема «Мираж»
Nebula preset ||| Тема «Туманность»
Frost preset ||| Тема «Мороз»
Paper preset ||| Тема «Бумага»
Carbon preset ||| Тема «Карбон»
Peach preset ||| Тема «Персик»
Midnight preset ||| Тема «Полночь»
Lilac preset ||| Тема «Сирень»
Dusk preset ||| Тема «Сумерки»
Seafoam preset ||| Тема «Морская пена»
Graphite preset ||| Тема «Графит»
Daybreak preset ||| Тема «Рассвет»
Sherbet preset ||| Тема «Щербет»
About Hours ||| О часах
About Activity ||| Об активности
About Last 7 days ||| О последних 7 днях
About lifetime tokens ||| О токенах за всё время
About the saving ||| Об экономии
About cached tokens ||| О токенах из кэша
Input and output tokens on Freebuff models, since your first message. ||| Входные и выходные токены на моделях Freebuff с вашего первого сообщения.
What these tokens would have cost using Claude Code, at API prices. ||| Сколько эти токены стоили бы в Claude Code по ценам API.
Included in input tokens. ||| Учитываются во входных токенах.
Lifetime tokens ||| Токенов за всё время
Peak day ||| Пиковый день
Current streak ||| Текущая серия
Longest streak ||| Самая длинная серия
Active days ||| Активные дни
Total tokens ||| Всего токенов
Read from cache ||| Прочитано из кэша
Last 7 days ||| Последние 7 дней
Last 30 days ||| Последние 30 дней
left of ||| из
months ||| мес.
wallet bonus each month ||| бонуса в кошелёк каждый месяц
Share your year ||| Поделиться итогами года
Sharing is unavailable right now ||| Сейчас поделиться нельзя
Drawing your card… ||| Рисуем карточку…
The card could not be drawn ||| Не удалось нарисовать карточку
Recent totals are taking too long to load. ||| Итоги загружаются слишком долго.
Lifetime tokens are taking too long to load. ||| Токены за всё время загружаются слишком долго.
Freebuff models only. ||| Только модели Freebuff.
Free sessions are used first. ||| Сначала расходуются бесплатные сессии.
Free sessions today ||| Бесплатные сессии сегодня
Plan sessions today ||| Сессии тарифа сегодня
Premium sessions today ||| Премиум-сессии сегодня
This billing period ||| Этот расчётный период
This billing period ends ||| Расчётный период заканчивается
Freebuff is unlimited, as long as you don't run too many agents at the same time. ||| Freebuff безлимитный, если не запускать слишком много агентов одновременно.
Wallet hours ||| Часы кошелька
Starter plan ||| Тариф Starter
Plus plan ||| Тариф Plus
Pro plan ||| Тариф Pro
You are on a special rate: your plan keeps its larger monthly bonus for as long as you stay subscribed. New plans come with less, and if yours ends this rate is gone for good. ||| У вас особая цена: тариф сохраняет увеличенный месячный бонус, пока вы подписаны. У новых тарифов бонус меньше, а если ваш тариф закончится, эта цена пропадёт навсегда.
You are on a special rate: your plan keeps today's monthly bonus for as long as you stay subscribed. New subscribers get less, and if your plan ends this rate is gone for good. ||| У вас особая цена: тариф сохраняет сегодняшний месячный бонус, пока вы подписаны. У новых подписчиков бонус меньше, а если ваш тариф закончится, эта цена пропадёт навсегда.
We could not check your discount. Reload Billing to try again. ||| Не удалось проверить скидку. Перезагрузите раздел «Оплата» и повторите.
About Cards ||| О картах
About Claude Code ||| О Claude Code
About authentication ||| Об аутентификации
Claude Code signs you in with your Claude subscription (`claude setup-token`), on this computer or in a short-lived Cloud VM. Freebuff stores the long-lived token encrypted. Your own Claude Code login is left as it is. ||| Claude Code входит через вашу подписку Claude (`claude setup-token`) на этом компьютере или в кратковременной облачной виртуальной машине. Freebuff хранит долгосрочный токен в зашифрованном виде. Ваш собственный вход в Claude Code не меняется.
Sign in with your OpenAI account. Your plan runs Codex, and its models run the Freebuff agent too. Requests use your plan’s limits, not your Freebuff hours. While an API key is saved, Codex uses the key. ||| Войдите через аккаунт OpenAI. Ваш тариф запускает Codex, а его модели работают и в агенте Freebuff. Запросы используют лимиты тарифа, а не часы Freebuff. Если сохранён ключ API, Codex использует его.
An Anthropic API key runs Claude Code, and its models also run the Freebuff agent under API providers. Saving one replaces a subscription sign-in. ||| Ключ Anthropic API запускает Claude Code, а его модели также работают в агенте Freebuff среди поставщиков API. Сохранение ключа заменяет вход по подписке.
An OpenAI API key runs Codex, and its models also run the Freebuff agent under API providers. While one is saved, Codex uses it instead of your sign-in. ||| Ключ OpenAI API запускает Codex, а его модели также работают в агенте Freebuff среди поставщиков API. Пока ключ сохранён, Codex использует его вместо входа по аккаунту.
Saved on this computer and shared by Desktop and the CLI. Requests go straight to your provider, which bills you; tasks on your own key are ad-free. Auto-run and hosted research tools are unavailable on your own key. ||| Сохраняется на этом компьютере и используется в приложении и CLI. Запросы идут напрямую вашему поставщику, и он выставляет счёт; задачи на своём ключе без рекламы. Автозапуск и встроенные инструменты исследования недоступны на своём ключе.
Saved with your Freebuff account for Cloud chats. Your provider bills you and no Freebuff hours are used. Keys never enter the Cloud VM, transcripts or traces. ||| Сохраняется в аккаунте Freebuff для облачных чатов. Счёт выставляет ваш поставщик, а часы Freebuff не расходуются. Ключи никогда не попадают в облачную ВМ, расшифровки и журналы.
Spent · last 7 days ||| Потрачено · за 7 дней
Spent · last 30 days ||| Потрачено · за 30 дней
Spent · 30d ||| Потрачено · 30 дн.
Set up with your agent ||| Настройка с помощью агента
Enter a valid dollar amount. ||| Введите сумму в долларах.
Enter a monthly limit above $0. ||| Введите месячный лимит больше $0.
Refill when API credits fall below your threshold. Saving with automatic top-up enabled authorizes charges to your saved card, up to this monthly ceiling. ||| Пополнение, когда кредиты API опускаются ниже порога. Сохранение с включённым автопополнением разрешает списания с вашей карты до этого месячного предела.
Set up Developer API credits on web. ||| Пополните кредиты API на сайте.
Shared across all API keys ||| Общее для всех ключей API
No requests in the last ||| Нет запросов за последние
days. ||| дн.
Funds held for requests in progress, already excluded from your available balance. Unused funds return when the request settles. ||| Средства, удержанные для выполняющихся запросов; они уже не входят в доступный баланс. Неиспользованные средства вернутся после завершения запроса.
Enter this code on the sign-in page. Freebuff saves the sign-in when you approve it. ||| Введите этот код на странице входа. Freebuff сохранит вход после вашего подтверждения.
New requests are blocked. ||| Новые запросы заблокированы.
About the startup script ||| О стартовом скрипте
Run once in each new Cloud chat workspace before the agent starts. Existing workspaces are unchanged. Failed scripts are retried; use an idempotent command. ||| Запускается один раз в новом облачном рабочем пространстве чата до старта агента. Существующие пространства не меняются. Неудачные скрипты повторяются; используйте идемпотентную команду.
Secret name ||| Имя секрета
Secret value ||| Значение секрета
Value ||| Значение
NAME ||| ИМЯ
No secrets yet. ||| Секретов пока нет.
Loading secrets… ||| Загрузка секретов…
Project secrets ||| Секреты проекта
Cloud project settings ||| Настройки облачного проекта
About project secrets ||| О секретах проекта
Environment variables for every chat in this project: its commands, terminals and dev server, and the app’s .env.local when Git ignores it. Freebuff keeps them sealed and never shows a value again. Chats get a change on their next turn. ||| Переменные окружения для каждого чата в проекте: его команд, терминалов и сервера разработки, а также .env.local приложения, если Git его игнорирует. Freebuff хранит их в тайне и больше не показывает значения. Чаты получат изменения со следующего хода.
Search skills ||| Поиск навыков
Account skills ||| Навыки аккаунта
Installed skills ||| Установленные навыки
Upload a SKILL.md, or a .zip with its supporting files ||| Загрузите SKILL.md или .zip с нужными файлами
Synced across web and Desktop. Available in every project. Create skills or paste instructions from a SKILL.md. Save changes to apply them on the next turn. Disabled skills stay in your library. ||| Синхронизируется между сайтом и приложением. Доступно в каждом проекте. Создавайте навыки или вставляйте инструкции из SKILL.md. Сохраните изменения, чтобы применить их со следующего хода. Отключённые навыки остаются в библиотеке.
Toggle changes ||| Показать изменения
Toggle browser ||| Показать браузер
Open project ||| Открыть проект
Show keyboard shortcuts ||| Показать горячие клавиши
Next chat needing attention ||| Следующий чат, требующий внимания
Go to last tab ||| Перейти к последней вкладке
Close tab ||| Закрыть вкладку
Settle thread ||| Завершить чат
Next tab ||| Следующая вкладка
Previous tab ||| Предыдущая вкладка
Reopen closed tab ||| Открыть закрытую вкладку
Stop agent ||| Остановить агента
Find next ||| Найти следующее
Find previous ||| Найти предыдущее
Close other tabs ||| Закрыть другие вкладки
Open side chat ||| Открыть боковой чат
Pin or unpin chat ||| Закрепить или открепить чат
Mark chat unread ||| Отметить чат непрочитанным
Copy chat link ||| Копировать ссылку на чат
Reserved by your browser. Try adding another modifier. ||| Занято браузером. Добавьте другой модификатор.
Reserved for editing or system navigation. ||| Занято для редактирования или системной навигации.
Include Command or Control with a key. ||| Добавьте Command или Control к клавише.
These settings could not be saved. ||| Не удалось сохранить эти настройки.
Then run ||| Затем выполните
in your project ||| в вашем проекте
Afghanistan ||| Афганистан
Åland Islands ||| Аландские о-ва
Albania ||| Албания
Algeria ||| Алжир
American Samoa ||| Американское Самоа
Andorra ||| Андорра
Angola ||| Ангола
Anguilla ||| Ангилья
Antigua & Barbuda ||| Антигуа и Барбуда
Argentina ||| Аргентина
Armenia ||| Армения
Aruba ||| Аруба
Ascension Island ||| о-в Вознесения
Australia ||| Австралия
Austria ||| Австрия
Azerbaijan ||| Азербайджан
Bahamas ||| Багамы
Bahrain ||| Бахрейн
Bangladesh ||| Бангладеш
Barbados ||| Барбадос
Belarus ||| Беларусь
Belgium ||| Бельгия
Belize ||| Белиз
Benin ||| Бенин
Bermuda ||| Бермудские о-ва
Bhutan ||| Бутан
Bolivia ||| Боливия
Bosnia & Herzegovina ||| Босния и Герцеговина
Botswana ||| Ботсвана
Brazil ||| Бразилия
British Indian Ocean Territory ||| Британская территория в Индийском океане
British Virgin Islands ||| Виргинские о-ва (Великобритания)
Brunei ||| Бруней
Bulgaria ||| Болгария
Burkina Faso ||| Буркина-Фасо
Burundi ||| Бурунди
Cambodia ||| Камбоджа
Cameroon ||| Камерун
Canada ||| Канада
Cape Verde ||| Кабо-Верде
Caribbean Netherlands ||| Бонэйр, Синт-Эстатиус и Саба
Cayman Islands ||| о-ва Кайман
Central African Republic ||| Центрально-Африканская Республика
Chad ||| Чад
Chile ||| Чили
China ||| Китай
Christmas Island ||| о-в Рождества
Cocos (Keeling) Islands ||| Кокосовые о-ва
Colombia ||| Колумбия
Comoros ||| Коморы
Congo - Brazzaville ||| Конго - Браззавиль
Congo - Kinshasa ||| Конго - Киншаса
Cook Islands ||| о-ва Кука
Costa Rica ||| Коста-Рика
Côte d’Ivoire ||| Кот-д’Ивуар
Croatia ||| Хорватия
Cuba ||| Куба
Curaçao ||| Кюрасао
Cyprus ||| Кипр
Czechia ||| Чехия
Denmark ||| Дания
Djibouti ||| Джибути
Dominica ||| Доминика
Dominican Republic ||| Доминиканская Республика
Ecuador ||| Эквадор
Egypt ||| Египет
El Salvador ||| Сальвадор
Equatorial Guinea ||| Экваториальная Гвинея
Eritrea ||| Эритрея
Estonia ||| Эстония
Eswatini ||| Эсватини
Ethiopia ||| Эфиопия
Falkland Islands ||| Фолклендские о-ва
Faroe Islands ||| Фарерские о-ва
Fiji ||| Фиджи
Finland ||| Финляндия
France ||| Франция
French Guiana ||| Французская Гвиана
French Polynesia ||| Французская Полинезия
Gabon ||| Габон
Gambia ||| Гамбия
Georgia ||| Грузия
Germany ||| Германия
Ghana ||| Гана
Gibraltar ||| Гибралтар
Greece ||| Греция
Greenland ||| Гренландия
Grenada ||| Гренада
Guadeloupe ||| Гваделупа
Guam ||| Гуам
Guatemala ||| Гватемала
Guernsey ||| Гернси
Guinea ||| Гвинея
Guinea-Bissau ||| Гвинея-Бисау
Guyana ||| Гайана
Haiti ||| Гаити
Honduras ||| Гондурас
Hong Kong SAR China ||| Гонконг (САР)
Hungary ||| Венгрия
Iceland ||| Исландия
India ||| Индия
Indonesia ||| Индонезия
Iran ||| Иран
Iraq ||| Ирак
Ireland ||| Ирландия
Isle of Man ||| о-в Мэн
Israel ||| Израиль
Italy ||| Италия
Jamaica ||| Ямайка
Japan ||| Япония
Jersey ||| Джерси
Jordan ||| Иордания
Kazakhstan ||| Казахстан
Kenya ||| Кения
Kiribati ||| Кирибати
Kosovo ||| Косово
Kuwait ||| Кувейт
Kyrgyzstan ||| Киргизия
Laos ||| Лаос
Latvia ||| Латвия
Lebanon ||| Ливан
Lesotho ||| Лесото
Liberia ||| Либерия
Libya ||| Ливия
Liechtenstein ||| Лихтенштейн
Lithuania ||| Литва
Luxembourg ||| Люксембург
Macao SAR China ||| Макао (САР)
Madagascar ||| Мадагаскар
Malawi ||| Малави
Malaysia ||| Малайзия
Maldives ||| Мальдивы
Mali ||| Мали
Malta ||| Мальта
Marshall Islands ||| Маршалловы о-ва
Martinique ||| Мартиника
Mauritania ||| Мавритания
Mauritius ||| Маврикий
Mayotte ||| Майотта
Mexico ||| Мексика
Micronesia ||| Микронезия
Moldova ||| Молдова
Monaco ||| Монако
Mongolia ||| Монголия
Montenegro ||| Черногория
Montserrat ||| Монтсеррат
Morocco ||| Марокко
Mozambique ||| Мозамбик
Myanmar (Burma) ||| Мьянма (Бирма)
Namibia ||| Намибия
Nauru ||| Науру
Nepal ||| Непал
Netherlands ||| Нидерланды
New Caledonia ||| Новая Каледония
New Zealand ||| Новая Зеландия
Nicaragua ||| Никарагуа
Niger ||| Нигер
Nigeria ||| Нигерия
Niue ||| Ниуэ
Norfolk Island ||| о-в Норфолк
North Korea ||| Северная Корея
North Macedonia ||| Северная Македония
Northern Mariana Islands ||| Северные Марианские о-ва
Norway ||| Норвегия
Oman ||| Оман
Pakistan ||| Пакистан
Palau ||| Палау
Palestinian Territories ||| Палестинские территории
Panama ||| Панама
Papua New Guinea ||| Папуа — Новая Гвинея
Paraguay ||| Парагвай
Peru ||| Перу
Philippines ||| Филиппины
Poland ||| Польша
Portugal ||| Португалия
Puerto Rico ||| Пуэрто-Рико
Qatar ||| Катар
Réunion ||| Реюньон
Romania ||| Румыния
Rwanda ||| Руанда
Samoa ||| Самоа
San Marino ||| Сан-Марино
São Tomé & Príncipe ||| Сан-Томе и Принсипи
Saudi Arabia ||| Саудовская Аравия
Senegal ||| Сенегал
Serbia ||| Сербия
Seychelles ||| Сейшельские о-ва
Sierra Leone ||| Сьерра-Леоне
Singapore ||| Сингапур
Sint Maarten ||| Синт-Мартен
Slovakia ||| Словакия
Slovenia ||| Словения
Solomon Islands ||| Соломоновы о-ва
Somalia ||| Сомали
South Africa ||| Южно-Африканская Республика
South Korea ||| Южная Корея
South Sudan ||| Южный Судан
Spain ||| Испания
Sri Lanka ||| Шри-Ланка
St. Barthélemy ||| Сен-Бартелеми
St. Helena ||| о-в Св. Елены
St. Kitts & Nevis ||| Сент-Китс и Невис
St. Lucia ||| Сент-Люсия
St. Martin ||| Сен-Мартен
St. Pierre & Miquelon ||| Сен-Пьер и Микелон
St. Vincent & Grenadines ||| Сент-Винсент и Гренадины
Sudan ||| Судан
Suriname ||| Суринам
Svalbard & Jan Mayen ||| Шпицберген и Ян-Майен
Sweden ||| Швеция
Switzerland ||| Швейцария
Syria ||| Сирия
Taiwan ||| Тайвань
Tajikistan ||| Таджикистан
Tanzania ||| Танзания
Thailand ||| Таиланд
Timor-Leste ||| Восточный Тимор
Togo ||| Того
Tokelau ||| Токелау
Tonga ||| Тонга
Trinidad & Tobago ||| Тринидад и Тобаго
Tristan da Cunha ||| Тристан-да-Кунья
Tunisia ||| Тунис
Türkiye ||| Турция
Turkmenistan ||| Туркменистан
Turks & Caicos Islands ||| Тёркс и Кайкос
Tuvalu ||| Тувалу
U.S. Virgin Islands ||| Виргинские о-ва (США)
Uganda ||| Уганда
Ukraine ||| Украина
United Arab Emirates ||| ОАЭ
United Kingdom ||| Великобритания
United States ||| США
Uruguay ||| Уругвай
Uzbekistan ||| Узбекистан
Vanuatu ||| Вануату
Vatican City ||| Ватикан
Venezuela ||| Венесуэла
Vietnam ||| Вьетнам
Wallis & Futuna ||| Уоллис и Футуна
Western Sahara ||| Западная Сахара
Yemen ||| Йемен
Zambia ||| Замбия
Zimbabwe ||| Зимбабве

# --- Строки из основного словаря (веб) ---
Couldn’t open Freebuff ||| Не удалось открыть Freebuff
Open browser again ||| Открыть браузер снова
Continue in browser ||| Продолжить в браузере
Copy sign-in link ||| Копировать ссылку для входа
Could not copy the link. ||| Не удалось скопировать ссылку.
Could not start sign-in. ||| Не удалось начать вход.
Could not start sign-in — Freebuff’s local service is not responding. Restart the app. ||| Не удалось начать вход — локальная служба Freebuff не отвечает. Перезапустите приложение.
Freebuff couldn’t open your browser. Copy the sign-in link and paste it into your browser. ||| Freebuff не смог открыть браузер. Скопируйте ссылку для входа и вставьте её в браузер.
Freebuff took too long to load on this connection. ||| Freebuff слишком долго загружается при этом подключении.
Freebuff’s servers didn’t answer this computer in time. Check your connection, then try again. ||| Серверы Freebuff не ответили этому компьютеру вовремя. Проверьте подключение и повторите попытку.
This computer couldn’t look up Freebuff’s servers. Check your internet connection, VPN or DNS settings. ||| Компьютер не смог найти серверы Freebuff. Проверьте подключение к интернету, настройки VPN и DNS.
Something on this computer or network, such as a proxy or an antivirus web shield, is intercepting Freebuff’s secure connection. ||| Что-то на этом компьютере или в сети — например, прокси или веб-щит антивируса — перехватывает защищённое соединение Freebuff.
Your Desktop sign-in has expired. Sign out, then sign in again. ||| Срок входа в приложение истёк. Выйдите из аккаунта и войдите снова.
Loading Freebuff ||| Загрузка Freebuff
Report the issue ||| Сообщить о проблеме
By continuing, you agree to the ||| Продолжая, вы соглашаетесь с
and ||| и
Native workspace unavailable ||| Локальное рабочее пространство недоступно
connection failed ||| не удалось подключиться
Opening your saved workspace took too long. ||| Открытие сохранённого рабочего пространства заняло слишком много времени.
Minimize window ||| Свернуть окно
Minimize ||| Свернуть
Maximize window ||| Развернуть окно
Maximize ||| Развернуть
Restore window ||| Восстановить окно
After rain ||| После дождя
Alpine ||| Альпы
Aurora ||| Аврора
Blossom ||| Цветение
Carbon ||| Карбон
Daybreak ||| Рассвет
Dune ||| Дюна
Dusk ||| Сумерки
Ember ||| Уголёк
Frost ||| Мороз
Graphite ||| Графит
Kanagawa ||| Канагава
Lilac ||| Сирень
Midnight ||| Полночь
Mirage ||| Мираж
Nebula ||| Туманность
Orbit ||| Орбита
Paper ||| Бумага
Peach ||| Персик
Phosphor ||| Фосфор
Seafoam ||| Морская пена
Sherbet ||| Щербет
Tide ||| Прилив
Violet hour ||| Фиолетовый час
Blue Fire ||| Синий огонь
Blue Streak ||| Синяя молния
Gold Fire ||| Золотой огонь
Gold Streak ||| Золотая молния
Orange Fire ||| Оранжевый огонь
Plasma Fire ||| Плазменный огонь
Plasma Streak ||| Плазменная молния
Rainbow Fire ||| Радужный огонь
Rainbow Streak ||| Радужная молния
Streak Fire ||| Огненная серия
White Fire ||| Белый огонь
White Streak ||| Белая молния
Theme IDs must be unique. ||| Идентификаторы тем должны быть уникальными.
Custom theme IDs must start with custom-. ||| Идентификаторы пользовательских тем должны начинаться с custom-.
The selected custom theme is missing from your theme collection. ||| Выбранная пользовательская тема отсутствует в вашей коллекции тем.
Import wallpaper bytes into the local image library before saving this theme. ||| Импортируйте изображение обоев в локальную библиотеку изображений перед сохранением этой темы.
Use a six-digit hex color, such as #759e58. ||| Используйте шестизначный шестнадцатеричный цвет, например #759e58.
Use an imported PNG, JPEG or WebP image, a bundled wallpaper, or a gradient. ||| Используйте импортированное изображение PNG, JPEG или WebP, встроенные обои или градиент.
1M context ||| Контекст 1M
Deep reasoning ||| Глубокое рассуждение
Fast and light ||| Быстрая и лёгкая
Strong all-around ||| Сильная универсальная
Strong reasoning ||| Сильные рассуждения
Smart & Fast ||| Умная и быстрая
Fastest ||| Самая быстрая
Fast ||| Быстрая
Queue ||| Очередь
Anthropic's most intelligent model ||| Самая умная модель Anthropic
Google flagship ||| Флагман Google
Upstage flagship ||| Флагман Upstage
Via CrofAI ||| Через CrofAI
Novita route — evaluation only ||| Маршрут Novita — только оценка
Stealth model. May change or be withdrawn without notice. ||| Скрытая модель. Может измениться или быть отключена без предупреждения.
Runs on DeepSeek’s own API. ||| Работает на собственном API DeepSeek.
Falls back when busy ||| Переключается при занятости
Anonymous provider retains prompts ||| Анонимный провайдер сохраняет запросы
May use data for AI training ||| Может использовать данные для обучения ИИ
Limited-time trial ||| Временный пробный доступ
Promotional ||| Акция
Temporary price. It goes up when the promotion ends. ||| Временная цена. Она вырастет после окончания акции.
1 per day ||| 1 в день
2 per day ||| 2 в день
A promotional price that goes up when the promotion ends. Open with a US connection or a paid plan. One session a day on every plan. ||| Рекламная цена, которая вырастет после окончания акции. Открывайте через подключение из США или с платным планом. Одна сессия в день на любом плане.
Included with a paid plan (Pro on limited access). Two sessions a day on every plan. ||| Входит в платный план (Pro при ограниченном доступе). Две сессии в день на любом плане.
If its provider is down, DeepSeek V4.1 Flash answers for the rest of the session. ||| Если провайдер недоступен, до конца сессии будет отвечать DeepSeek V4.1 Flash.
On Google flex capacity. If it is down, DeepSeek V4.1 Flash answers for the rest of the session. ||| На гибких мощностях Google. Если они недоступны, до конца сессии будет отвечать DeepSeek V4.1 Flash.
On OpenAI flex capacity, with a standard-tier backup when it’s busy. ||| На гибких мощностях OpenAI, с резервом стандартного уровня при высокой нагрузке.
When it's busy, DeepSeek V4.1 Flash answers instead. ||| При высокой нагрузке вместо неё отвечает DeepSeek V4.1 Flash.
Muse Spark 1.3 replaces Muse Spark 1.2 ||| Muse Spark 1.3 заменяет Muse Spark 1.2
Switch to Muse Spark 1.3 ||| Перейти на Muse Spark 1.3
OpenAI · 2 sessions a day ||| OpenAI · 2 сессии в день
OpenAI flagship · 1 session a day ||| Флагман OpenAI · 1 сессия в день
This model is leaving Freebuff soon. Pick another model to keep working without interruption. ||| Эта модель скоро покинет Freebuff. Выберите другую модель, чтобы работать без перерывов.
Aligning the stars ||| Выравниваю звёзды
Almost having a eureka moment ||| Почти открыл истину
Assembling brilliance ||| Собираю гениальную мысль
Bending spacetime ||| Сгибаю пространство-время
Brainstorming ||| Штурмую идеями
Brewing ideas ||| Завариваю идеи
Calibrating vibes ||| Настраиваю вайб
Channeling genius ||| Призываю гения
Chasing a hunch ||| Иду за догадкой
Climbing back out ||| Выбираюсь обратно
Cogitating ||| Раздумываю
Compiling thoughts ||| Компилирую мысли
Connecting the dots ||| Соединяю точки
Considering everything ||| Учитываю всё
Consulting the archives ||| Консультируюсь с архивом
Consulting the rubber duck ||| Советуюсь с резиновой уточкой
Contemplating the void ||| Созерцаю пустоту
Crossing the t's ||| Перечёркиваю t
Crunching numbers ||| Считаю цифры
Daydreaming productively ||| Продуктивно мечтаю
Debugging reality ||| Отлаживаю реальность
Defragmenting ||| Дефрагментирую
Deliberating ||| Взвешиваю
Discombobulating ||| Сбиваю с толку
Distilling ||| Дистиллирую
Doing brain push-ups ||| Разминаю мозг
Doing the math ||| Считаю
Doodling in the margins ||| Рисую на полях
Dotting the i's ||| Ставлю точки над i
Double-checking the math ||| Перепроверяю расчёты
Extrapolating ||| Экстраполирую
Feeding the hamsters ||| Кормлю хомячков
Finding the plot again ||| Снова ищу сюжет
Flexing neurons ||| Напрягаю нейроны
Following a hunch ||| Следую за догадкой
Gathering thoughts ||| Собираю мысли
Getting buff ||| Набираю форму
Going down a rabbit hole ||| Ныряю в кроличью нору
Hatching a plan ||| Вынашиваю план
Herding cats ||| Собираю котов в кучу
Herding thoughts ||| Собираю мысли в кучу
Hypothesizing ||| Строю гипотезы
Innovating ||| Изобретаю
Juggling ideas ||| Жонглирую идеями
Letting it cook ||| Даю мысли дозреть
Looking at it sideways ||| Смотрю сбоку
Losing the plot, briefly ||| Ненадолго теряю сюжет
Loudly confident ||| Громко уверен
Making it make sense ||| Придаю смысл
Mapping the maze ||| Чертю лабиринт
Marinating ||| Мариную
Measuring twice ||| Меряю дважды
Mulling it over ||| Обдумываю
Noodling ||| Мудрю
Optimizing the optimizer ||| Оптимизирую оптимизатор
Overthinking it a little ||| Слегка перемудриваю
Overthinking it a lot ||| Сильно перемудриваю
Pacing the room ||| Меряю комнату шагами
Percolating ||| Процеживаю
Philosophizing ||| Философствую
Polishing ideas ||| Шлифую идеи
Pondering ||| Размышляю
Putting on the thinking cap ||| Надеваю шапочку мыслителя
Quietly confident ||| Тихо уверен
Reading between the lines ||| Читаю между строк
Rearranging neurons ||| Перестраиваю нейроны
Reasoning an absurd amount ||| Рассуждаю до абсурда
Reconsidering everything ||| Пересматриваю всё
Refactoring the universe ||| Рефакторю вселенную
Rethinking the box ||| Переосмысливаю коробку
Ruminating ||| Раздумываю
Rummaging for ideas ||| Роюсь в поисках идей
Scheming, benignly ||| Строю безобидные планы
Sharpening pencils ||| Точу карандаши
Shifting paradigms ||| Меняю парадигмы
Spinning up the hamster wheel ||| Раскручиваю колесо хомячка
Squinting at the problem ||| Прищурившись, смотрю на задачу
Staring out the window ||| Смотрю в окно
Stroking an imaginary beard ||| Поглаживаю воображаемую бороду
Summoning wisdom ||| Призываю мудрость
Sweating the details ||| Вымеряю детали
Synthesizing ||| Синтезирую
Taking the scenic route ||| Иду живописным путём
Thinking deeply ||| Глубоко думаю
Thinking for two ||| Думаю за двоих
Thinking in four dimensions ||| Думаю в четырёх измерениях
Thinking inside the box ||| Думаю в коробке
Thinking outside the box ||| Думаю вне коробки
Thinking very hard ||| Очень усердно думаю
Tracing the threads ||| Распутываю нити
Turning it off and on again ||| Выключаю и снова включаю
Turning it over ||| Верчу мысль так и сяк
Unscrambling ||| Расшифровываю
Untangling the spaghetti ||| Распутываю спагетти
Untangling the yarn ||| Распутываю пряжу
Untying knots ||| Развязываю узлы
Warming up the synapses ||| Разогреваю синапсы
Weighing more options ||| Взвешиваю больше вариантов
Weighing options ||| Взвешиваю варианты
Wrangling tokens ||| Упорядочиваю токены
but why? ||| но почему?
what if? ||| а что если?
Unlock by referring friends ||| Разблокируйте, пригласив друзей
Restart Freebuff. ||| Перезапустите Freebuff.
Quit Freebuff. ||| Завершите работу Freebuff.
Could not reach Freebuff. ||| Не удалось связаться с Freebuff.
Can't reach Freebuff ||| Не удалось связаться с Freebuff
Freebuff could not answer. ||| Freebuff не смог ответить.
Freebuff could not remove this worktree. ||| Freebuff не смог удалить это рабочее дерево.
Another copy of Freebuff is running ||| Запущена другая копия Freebuff
Another copy of Freebuff had your profile open ||| Другая копия Freebuff использовала ваш профиль
Desktop cannot read its profile ||| Приложение не может прочитать свой профиль
Desktop's profile is damaged ||| Профиль приложения повреждён
Desktop's profile is healthy ||| Профиль приложения в порядке
Desktop reset a damaged profile ||| Приложение сбросило повреждённый профиль
Desktop state cannot be read ||| Не удалось прочитать состояние приложения
Desktop folder was disconnected ||| Папка приложения была отключена
Desktop is not connected ||| Приложение не подключено
Desktop session changed ||| Сессия приложения изменилась
Desktop tool failed ||| Инструмент приложения завершился с ошибкой
Open this local project in Desktop first ||| Сначала откройте этот локальный проект в приложении
Open the signed-in Desktop workspace first ||| Сначала откройте рабочее пространство после входа в приложение
Open the hosted workspace first ||| Сначала откройте размещённое рабочее пространство
Open the enrolled project first ||| Сначала откройте подключённый проект
Update Desktop to create a project ||| Обновите приложение, чтобы создать проект
Project changed while opening it. Try again. ||| Проект изменился во время открытия. Повторите попытку.
Project closed ||| Проект закрыт
Project failed to load ||| Не удалось загрузить проект
Project profile report failed ||| Не удалось построить отчёт о проекте
Workspace changed ||| Рабочее пространство изменилось
Chat is no longer available ||| Чат больше недоступен
Chat owner changed ||| Владелец чата изменился
Another chat transfer is in progress ||| Идёт перенос другого чата
Thread is not open on the desktop ||| Чат не открыт в приложении
This chat belongs to another project ||| Этот чат принадлежит другому проекту
This chat is moving. Fork it once the move finishes. ||| Этот чат перемещается. Создайте его копию после завершения переноса.
This chat was deleted ||| Этот чат удалён
This conversation is no longer available. Nothing was started. ||| Этот диалог больше недоступен. Ничего не запущено.
This local project changed. Restart Desktop to refresh local history. ||| Этот локальный проект изменился. Перезапустите приложение, чтобы обновить локальную историю.
This folder is disconnected. Choose Open local folder to reconnect it, then retry. ||| Эта папка отключена. Выберите «Открыть локальную папку», чтобы подключить её, и повторите попытку.
This folder is disconnected. Choose Open local folder to reconnect it. ||| Эта папка отключена. Выберите «Открыть локальную папку», чтобы подключить её.
This folder is disconnected. Reconnect it and retry. ||| Эта папка отключена. Подключите её снова и повторите попытку.
This folder is not connected ||| Эта папка не подключена
This folder already belongs to a project. Open that project instead. ||| Эта папка уже принадлежит проекту. Откройте этот проект.
The enrolled folder changed. Approve it again in Desktop. ||| Подключённая папка изменилась. Подтвердите её снова в приложении.
The device enrollment changed. Reconnect this folder. ||| Настройки подключения устройства изменились. Подключите эту папку снова.
The local folder changed. Choose it again to approve access. ||| Локальная папка изменилась. Выберите её снова, чтобы разрешить доступ.
The local folder connection changed ||| Подключение к локальной папке изменилось
This project has no profile yet. ||| У этого проекта ещё нет профиля.
This project folder has no saved approval to connect its chats ||| Для этой папки проекта нет сохранённого разрешения на подключение чатов
This sign-in has ended. Start a new sign-in to get another link. ||| Вход завершён. Начните новый вход, чтобы получить новую ссылку.
This sign-in has ended. Start again. ||| Вход завершён. Начните заново.
This sign-in link has expired. Start again from the app. ||| Срок ссылки для входа истёк. Начните снова из приложения.
This sign-in link is incomplete ||| Ссылка для входа неполная
Sign-in link expired ||| Срок ссылки для входа истёк
Sign-in was restarted. ||| Вход был перезапущен.
Sign in to Desktop first ||| Сначала войдите в приложение
Sign in first ||| Сначала войдите
Sign in to answer. ||| Войдите, чтобы ответить.
Sign in to send feedback. ||| Войдите, чтобы отправить отзыв.
Sign in to sync skills. ||| Войдите, чтобы синхронизировать навыки.
The ChatGPT sign-in code expired. Start again. ||| Код входа ChatGPT истёк. Начните заново.
This sign-in did not come from a request Freebuff made. Nothing was changed. ||| Этот вход не был запрошен Freebuff. Ничего не изменено.
Cloud requires a signed-in Freebuff session ||| Облако требует активного входа в Freebuff
Cloud chats use Freebuff models ||| В облачных чатах используются модели Freebuff
Cloud currently runs on hosted Freebuff sessions only ||| Облако сейчас работает только на размещённых сессиях Freebuff
A file was locked by another program ||| Файл заблокирован другой программой
Another program held a file Freebuff needed. Antivirus scanners and OneDrive sync are the usual cause on Windows. ||| Другая программа заняла файл, нужный Freebuff. Обычно на Windows это антивирус или синхронизация OneDrive.
Check your antivirus quarantine and restore any Freebuff files. ||| Проверьте карантин антивируса и восстановите файлы Freebuff.
Add an antivirus exclusion for Freebuff and your project folders. ||| Добавьте Freebuff и папки проектов в исключения антивируса.
The app window's settings files are damaged ||| Файлы настроек окна приложения повреждены
Some of Desktop's own files are missing ||| Некоторые файлы приложения отсутствуют
Two profiles claim the same project folder ||| Два профиля указывают на одну и ту же папку проекта
No profile saved yet ||| Профиль ещё не сохранён
No skills are installed, so there is nothing to load. ||| Навыки не установлены, загружать нечего.
No MCP servers are connected and approved. ||| Нет подключённых и одобренных серверов MCP.
No tools are available. ||| Нет доступных инструментов.
The new project did not connect ||| Новый проект не подключился
The new project folder changed ||| Папка нового проекта изменилась
Reconnect this folder in Desktop before switching branches. ||| Подключите эту папку в приложении снова, прежде чем переключать ветки.
Reconnect this local folder before opening its tools ||| Подключите эту локальную папку снова, прежде чем открывать её инструменты
Reconnecting this folder when the connection is available. ||| Папка подключится снова, когда появится соединение.
Re-link the chat to its own worktree. ||| Заново привяжите чат к его рабочему дереву.
Chat databases open ||| Базы данных чатов открыты
Open the hosts file as an administrator and delete those lines. ||| Откройте файл hosts от имени администратора и удалите эти строки.
Your hosts file redirects Freebuff ||| Ваш файл hosts перенаправляет Freebuff
A firewall, VPN or antivirus web shield may be interrupting it. Allow freebuff.com and codebuff.com. ||| Это может прерывать брандмауэр, VPN или веб-щит антивируса. Разрешите freebuff.com и codebuff.com.
A firewall, VPN or proxy is blocking it. Allow freebuff.com and codebuff.com. ||| Это блокирует брандмауэр, VPN или прокси. Разрешите freebuff.com и codebuff.com.
On a work network, ask IT to exempt freebuff.com and codebuff.com from TLS inspection. ||| В рабочей сети попросите ИТ-отдел исключить freebuff.com и codebuff.com из проверки TLS.
Choose a local project folder ||| Выберите локальную папку проекта
Choose a local project and chat ||| Выберите локальный проект и чат
Choose a project from local history ||| Выберите проект из локальной истории
Choose a project from the workspace ||| Выберите проект из рабочего пространства
Choose a project in the native folder picker ||| Выберите проект в системном окне выбора папки
Choose a browser profile ||| Выберите профиль браузера
Choose a local directory ||| Выберите локальную папку
Enter a command or a URL. ||| Введите команду или URL.
Something went wrong (the page crashed) ||| Что-то пошло не так (страница аварийно завершилась)
This page failed to load ||| Не удалось загрузить эту страницу
This page needs a reload (a translator rewrote it) ||| Эту страницу нужно перезагрузить (её изменил переводчик)
Browser tab did not attach within 15 seconds. Open the Desktop browser panel and retry. ||| Вкладка браузера не подключилась за 15 секунд. Откройте панель браузера в приложении и повторите попытку.
Open a new tab to change its profile or private mode. ||| Откройте новую вкладку, чтобы изменить её профиль или режим инкогнито.
Unknown browser profile. ||| Неизвестный профиль браузера.
The screen driver stopped responding, so it was restarted. Try again. ||| Драйвер экрана перестал отвечать, поэтому его перезапустили. Повторите попытку.
The dev server process exited. ||| Процесс сервера разработки завершился.
The session ended before this response completed. Partial progress has been preserved. ||| Сессия завершилась до окончания ответа. Частичный прогресс сохранён.
The new message is too large. Send a smaller excerpt or attach a file instead. ||| Новое сообщение слишком большое. Отправьте меньший фрагмент или прикрепите файл.
The image is taking too long to generate. Try again later. ||| Изображение генерируется слишком долго. Повторите попытку позже.
The integration call failed. Try again. ||| Вызов интеграции завершился ошибкой. Повторите попытку.
The approval dialog was not answered in time. ||| Окно подтверждения не получило ответ вовремя.
The copied chat has no Git history. Try again. ||| У скопированного чата нет истории Git. Повторите попытку.
The copied chat was incomplete. Try again. ||| Скопированный чат неполный. Повторите попытку.
The review was cancelled. ||| Проверка отменена.
The project plan is ready for approval. ||| План проекта готов к утверждению.
The leftover lock is removed. Git works in this folder again. ||| Оставшаяся блокировка удалена. Git снова работает в этой папке.
A half-written profile file was left behind ||| Остался недописанный файл профиля
A ChatGPT provider has no key or endpoint to change. Sign in with ChatGPT again to replace its sign-in. ||| У провайдера ChatGPT нет ключа или адреса для изменения. Войдите в ChatGPT снова, чтобы заменить данные входа.
BYOK provider rate limit reached (HTTP 429). Wait, then retry the task. ||| Достигнут лимит запросов провайдера BYOK (HTTP 429). Подождите и повторите задачу.
BYOK provider rejected the API key (HTTP 401). Check or replace the key. ||| Провайдер BYOK отклонил API-ключ (HTTP 401). Проверьте или замените ключ.
BYOK provider stream failed ||| Поток провайдера BYOK прервался
BYOK credential reference belongs to a different connection ||| Ссылка на учётные данные BYOK относится к другому подключению
Reopen Model Providers to sign in with Google. ||| Откройте раздел «Провайдеры моделей» снова, чтобы войти через Google.
This wallpaper cannot be imported. ||| Эти обои невозможно импортировать.
Choose a valid static wallpaper image no larger than 2560 pixels. ||| Выберите подходящее статичное изображение обоев размером не более 2560 пикселей.
Choose a wallpaper referenced by a saved desktop theme. ||| Выберите обои, указанные в сохранённой теме приложения.
Settings file is not valid JSON ||| Файл настроек содержит некорректный JSON
Settings response too large ||| Ответ с настройками слишком большой
Invalid settings response ||| Некорректный ответ с настройками
Session balance read failed ||| Не удалось прочитать баланс сессии
Failed to fetch the chat response. ||| Не удалось получить ответ чата.
Failed to apply patch. ||| Не удалось применить патч.
The operation was aborted ||| Операция прервана
The operation was aborted. ||| Операция прервана.
Connection was closed while opening. ||| Соединение закрылось во время открытия.
Connection lost while action was in flight ||| Соединение потеряно во время выполнения действия
Connection cancelled. ||| Соединение отменено.
Not a folder ||| Это не папка
This thread moved on while it was being compacted. Try again. ||| Этот чат изменился во время сжатия. Повторите попытку.
This variable no longer exists. Refresh the list. ||| Эта переменная больше не существует. Обновите список.
This file no longer exists ||| Этот файл больше не существует
This file is no longer in the changes list ||| Этот файл больше не в списке изменений
This folder cannot connect its chats from here ||| Эта папка не может подключить свои чаты отсюда
This session has no working directory. ||| У этой сессии нет рабочей папки.
This proposal is no longer on offer. ||| Это предложение больше недоступно.
This proposal is already being accepted. ||| Это предложение уже принимается.

# --- Настройки: ревизия 3 ---
Start dictation ||| Начать диктовку
Stop dictation ||| Остановить диктовку
Dictate ||| Диктовка
Listening ||| Слушаю
Listening… ||| Слушаю…
Transcribing… ||| Распознаю…
Transcribing, then sending ||| Распознаю и отправляю
Transcribing ||| Распознаю
Waiting for microphone permission ||| Жду разрешения на микрофон
Cancel transcription ||| Отменить распознавание
Cancel microphone request ||| Отменить запрос микрофона
Click into the text you want to dictate into, then choose Dictate again. ||| Нажмите в текст, куда нужно вставить диктовку, и снова выберите «Диктовку».
Listening… speak, then stop to insert the text. ||| Слушаю… говорите, потом остановите, чтобы вставить текст.
Microphone access was denied. Allow microphone access in your browser or system settings, then try again. ||| Доступ к микрофону запрещён. Разрешите микрофон в браузере или параметрах системы и попробуйте снова.
No microphone was found. Connect a microphone and try again. ||| Микрофон не найден. Подключите микрофон и попробуйте снова.
The microphone is unavailable. Check whether another app is using it. ||| Микрофон недоступен. Проверьте, не использует ли его другое приложение.
Dictation needs microphone access in a supported browser or the desktop app. ||| Для диктовки нужен доступ к микрофону в поддерживаемом браузере или приложении.
No audio was recorded. Please try again. ||| Звук не записан. Попробуйте снова.
The microphone stopped working. Please try dictating again. ||| Микрофон перестал работать. Попробуйте начать диктовку снова.
Dictation failed. Please try again. ||| Не удалось распознать речь. Попробуйте снова.
Buffy reminders Buffy could not run ||| Напоминания Buffy (Buffy не смогла запуститься)
month ||| мес.
Buy ||| Купить

# --- Настройки: тултипы и подписи (ревизия 4) ---
About the Freebuff URL ||| О ссылке Freebuff
About the primary domain ||| О главном домене
Your Freebuff URL redirects to your primary domain. It becomes the default again if you remove that domain. ||| Ссылка Freebuff перенаправляет на главный домен. Она снова станет основной, если удалить этот домен.
Production deployments keep this address. HTTPS renews automatically. Hosting limits and publication settings still apply. ||| Рабочие сайты сохраняют этот адрес. HTTPS продлевается автоматически. Лимиты хостинга и настройки публикации по-прежнему действуют.

# --- Настройки: подсказки часов, активности и оплаты (ревизия 5) ---
Balances now read in hours instead of Freebucks: 1 hour = 5 Freebucks, an hour on DeepSeek V4.1 Flash Efficient. Nothing was taken from your balance, and a 3x model uses 3 hours per session hour. ||| Теперь баланс считается в часах, а не в Freebucks: 1 час = 5 Freebucks, час на DeepSeek V4.1 Flash Efficient. С баланса ничего не списали; модель с множителем 3 расходует 3 часа за час сессии.

# --- Лимиты, сессии и ошибки запуска (ревизия 6) ---
Use Free ||| Использовать бесплатную
Use my wallet hours ||| Использовать часы из кошелька
End session ||| Завершить сессию
Not enough hours ||| Недостаточно часов
Not enough hours to start ||| Недостаточно часов для запуска
Message limit reached ||| Достигнут лимит сообщений
Daily limit resets at midnight ||| Дневной лимит сбросится в полночь
Resets at midnight ||| Сброс в полночь
Today's usage has run out ||| Сегодняшний запас использования закончился
That’s the limit for today. Try again tomorrow. ||| Это лимит на сегодня. Повторите завтра.
Daily hours refill each day and don't carry over. ||| Дневные часы пополняются каждый день и не переносятся.
You’ve reached this model’s limit. Try another model. ||| Вы достигли лимита этой модели. Выберите другую модель.
You’ve reached your usage limit. ||| Вы достигли лимита использования.
You've reached your daily limit. ||| Вы достигли дневного лимита.
Your free session ended ||| Бесплатная сессия завершена
Your daily hours balance is not available yet. ||| Баланс дневных часов пока недоступен.
Balanced model ||| Сбалансированная модель
Powerful model with maximum reasoning ||| Мощная модель с максимальным рассуждением
Low model with endless usage ||| Простая модель с безлимитным использованием
Higher limits ||| Больше лимитов
Premium usage, Max & Ultra mode ||| Премиум-использование, режимы Max и Ultra
Paid plan ||| Платный тариф
Performs like Opus 5 ||| Работает на уровне Opus 5
Earn more Freebuff usage ||| Получить больше доступа к Freebuff
Usage unavailable ||| Использование недоступно
Session ended. Any refund will show in your balance shortly. ||| Сессия завершена. Возврат скоро появится на вашем балансе.
Paused for today — daily cap reached, resumes at midnight PT ||| Приостановлено на сегодня — дневной лимит достигнут, возобновление в полночь по PT
Background updates paused ||| Фоновые обновления приостановлены
Resumes at midnight, or message Buffy ||| Возобновится в полночь или напишите Buffy
Buffy couldn’t check in ||| Buffy не смогла связаться
Try again shortly ||| Повторите чуть позже
Could not start a Freebuff session. Please try again. ||| Не удалось запустить сессию Freebuff. Повторите попытку.
This model is no longer offered. ||| Эта модель больше не предлагается.
This session needs hours from your wallet. ||| Этой сессии нужны часы из вашего кошелька.
Choose another model or upgrade your plan. ||| Выберите другую модель или улучшите тариф.
This model is unavailable. Choose another. ||| Эта модель недоступна. Выберите другую.
This model isn’t available in your region. ||| Эта модель недоступна в вашем регионе.
Another session is using this model. ||| Эта модель уже используется в другой сессии.
Another chat or device is using this model’s session. If it’s one of your chats, choose End session from its menu in the sidebar. Otherwise, wait for it to end. ||| Другой чат или устройство использует сессию этой модели. Если это один из ваших чатов, выберите «Завершить сессию» в его меню на боковой панели. Иначе дождитесь её завершения.
Your other session is still running. Wait for it to end before starting this one. ||| Ваша другая сессия ещё выполняется. Дождитесь её завершения, прежде чем начинать эту.
Couldn’t start this session. Try again or choose another model. ||| Не удалось запустить сессию. Повторите попытку или выберите другую модель.
You are banned from Freebuff. Contact the team via email (support@freebuff.com) or Discord. ||| Вы заблокированы в Freebuff. Свяжитесь с командой по почте (support@freebuff.com) или в Discord.
That Freebuff session has ended. Start a new one to send. ||| Эта сессия Freebuff завершена. Начните новую, чтобы отправить сообщение.
Freebuff is busy right now and could not start your session. It usually clears within a minute — try again shortly. ||| Freebuff сейчас занят и не смог запустить вашу сессию. Обычно это проходит за минуту — повторите чуть позже.
Freebuff could not be reached just now. Please try again in a moment. ||| Не удалось связаться с Freebuff. Повторите попытку через минуту.
Couldn’t connect. Try again. ||| Не удалось подключиться. Повторите попытку.
A network firewall blocked this request before it reached Freebuff. Try again, and tell us if it keeps happening. ||| Сетевой брандмауэр заблокировал запрос до того, как он дошёл до Freebuff. Повторите попытку и сообщите нам, если это повторяется.
Session changed while loading. Please try again. ||| Сессия изменилась во время загрузки. Повторите попытку.
Cloud stopped this chat at a resource limit, so it can’t run in Cloud again and sending here won’t start it. Its files and conversation are saved with this chat. To keep working on them, open this chat in the Freebuff Desktop app and choose Local. A new chat starts from your project, not from these files, and deleting this chat deletes them. ||| Облако остановило этот чат из-за лимита ресурсов, поэтому он больше не может работать в Облаке и отправка здесь его не запустит. Его файлы и переписка сохранены вместе с чатом. Чтобы продолжить работу, откройте этот чат в приложении Freebuff Desktop и выберите «Локально». Новый чат начинается из вашего проекта, а не из этих файлов; удаление чата удалит и их.
This chat reached Cloud’s resource limit, so Cloud can’t run it again. Choose Local in the run location menu to continue it on this computer with its saved files. Deleting this chat deletes them. ||| Этот чат достиг лимита ресурсов Облака, поэтому Облако больше не может его запускать. Выберите «Локально» в меню места запуска, чтобы продолжить его на этом компьютере с сохранёнными файлами. Удаление чата удалит и их.
Cloud stopped this turn at a resource limit and saved this chat’s files. Send a message to continue it in Cloud from those files; whatever was running (dev servers, watchers) is not started again. ||| Облако остановило этот шаг из-за лимита ресурсов и сохранило файлы этого чата. Отправьте сообщение, чтобы продолжить его в Облаке с этими файлами; всё, что работало (серверы разработки, наблюдатели), снова не запускается.
Cloud is still saving this chat’s files after its resource limit. Send again in a few minutes to continue it in Cloud. ||| Облако всё ещё сохраняет файлы этого чата после лимита ресурсов. Отправьте сообщение снова через несколько минут, чтобы продолжить его в Облаке.
Give your friends unlimited free coding too ||| Дайте друзьям безлимитное бесплатное программирование
You just unlocked unlimited free coding ||| Вы только что открыли безлимитное бесплатное программирование
'@

$webTranslatorText = @'
/* ru-freebuff: перевод веб-интерфейса Freebuff (hosted workspace).
   Код выполняется в preload-скрипте окна. Он не меняет структуру страницы,
   а переводит текстовые узлы и атрибуты по словарю. */
(function () {
  'use strict';
  try {
  var DICT = /*__DICT__*/{};
  function tr(x) { return has(DICT, x) ? DICT[x] : x; }
  function ruPlural(n, one, few, many) {
    n = Math.abs(Number(n));
    var m10 = n % 10, m100 = n % 100;
    if (m10 === 1 && m100 !== 11) return one;
    if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
    return many;
  }
  function ruHoursValue(n) {
    var v = Number(String(n).replace(/,/g, ''));
    return String(n) + ' ' + ruPlural(Math.floor(v), '\u0447\u0430\u0441', '\u0447\u0430\u0441\u0430', '\u0447\u0430\u0441\u043E\u0432');
  }
  function ruDuration(s) {
    s = String(s).trim();
    var m;
    if ((m = s.match(/^(\d+)\s+minutes?$/))) return m[1] + ' \u043C\u0438\u043D.';
    if ((m = s.match(/^(\d+)\s+hours?$/))) return m[1] + ' \u0447.';
    if ((m = s.match(/^(\d+)\s*h(?:\s+(\d+)\s*m)?$/))) return m[1] + ' \u0447.' + (m[2] ? ' ' + m[2] + ' \u043C\u0438\u043D.' : '');
    return s;
  }
  function ruTime(s) {
    s = String(s).trim();
    var mh = s.match(/^(\d{1,2})\s*(AM|PM)$/i);
    if (mh) { var hh = Number(mh[1]) % 12; if (/PM/i.test(mh[2])) hh += 12; return (hh < 10 ? '0' : '') + hh + ':00'; }
    if (s === 'midnight') return '\u043F\u043E\u043B\u043D\u043E\u0447\u044C';
    var m = s.match(/^(\d{1,2}):(\d{2})\s*(AM|PM)$/i);
    if (m) {
      var h = Number(m[1]) % 12;
      if (/PM/i.test(m[3])) h += 12;
      return (h < 10 ? '0' : '') + h + ':' + m[2];
    }
    return s;
  }
  function ruLeft(o) {
    var m = String(o).match(/^(\d[\d.,]*)\s+(?:hour|hours) left$/);
    if (m) return ruHoursValue(m[1]) + ' \u043E\u0441\u0442\u0430\u043B\u043E\u0441\u044C';
    if (/^less than an hour left$/.test(o)) return '\u043C\u0435\u043D\u044C\u0448\u0435 \u0447\u0430\u0441\u0430 \u043E\u0441\u0442\u0430\u043B\u043E\u0441\u044C';
    return o;
  }
  function limTail(s) {
    if (!s) return '';
    return String(s)
      .replace(/^ Pick another model to keep going\./, ' \u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0434\u0440\u0443\u0433\u0443\u044E \u043C\u043E\u0434\u0435\u043B\u044C, \u0447\u0442\u043E\u0431\u044B \u043F\u0440\u043E\u0434\u043E\u043B\u0436\u0438\u0442\u044C.')
      .replace(/^ Pick a model with a lower multiplier to keep going\./, ' \u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u043C\u043E\u0434\u0435\u043B\u044C \u0441 \u043C\u0435\u043D\u044C\u0448\u0438\u043C \u043C\u043D\u043E\u0436\u0438\u0442\u0435\u043B\u0435\u043C, \u0447\u0442\u043E\u0431\u044B \u043F\u0440\u043E\u0434\u043E\u043B\u0436\u0438\u0442\u044C.')
      .replace(/ Your daily usage resets at (.+?)\. Standard models still work\.$/, function (m, t) { return ' \u0421\u0435\u0433\u043E\u0434\u043D\u044F\u0448\u043D\u0438\u0439 \u043B\u0438\u043C\u0438\u0442 \u043E\u0431\u043D\u043E\u0432\u0438\u0442\u0441\u044F \u0432 ' + ruTime(t) + '. \u041E\u0431\u044B\u0447\u043D\u044B\u0435 \u043C\u043E\u0434\u0435\u043B\u0438 \u0432\u0441\u0451 \u0435\u0449\u0451 \u0440\u0430\u0431\u043E\u0442\u0430\u044E\u0442.'; })
      .replace(/ Your daily hours refill at (.+?)\. Models marked free in the picker still work\.$/, function (m, t) { return ' \u0414\u043D\u0435\u0432\u043D\u044B\u0435 \u0447\u0430\u0441\u044B \u043F\u043E\u043F\u043E\u043B\u043D\u044F\u0442\u0441\u044F \u0432 ' + ruTime(t) + '. \u041C\u043E\u0434\u0435\u043B\u0438, \u043E\u0442\u043C\u0435\u0447\u0435\u043D\u043D\u044B\u0435 \u043A\u0430\u043A \u0431\u0435\u0441\u043F\u043B\u0430\u0442\u043D\u044B\u0435 \u0432 \u0432\u044B\u0431\u043E\u0440\u0435 \u043C\u043E\u0434\u0435\u043B\u0438, \u0432\u0441\u0451 \u0435\u0449\u0451 \u0440\u0430\u0431\u043E\u0442\u0430\u044E\u0442.'; })
      .replace(/ Your daily usage resets at (.+?)\.$/, function (m, t) { return ' \u0421\u0435\u0433\u043E\u0434\u043D\u044F\u0448\u043D\u0438\u0439 \u043B\u0438\u043C\u0438\u0442 \u043E\u0431\u043D\u043E\u0432\u0438\u0442\u0441\u044F \u0432 ' + ruTime(t) + '.'; })
      .replace(/ Your daily hours refill at (.+?)\.$/, function (m, t) { return ' \u0414\u043D\u0435\u0432\u043D\u044B\u0435 \u0447\u0430\u0441\u044B \u043F\u043E\u043F\u043E\u043B\u043D\u044F\u0442\u0441\u044F \u0432 ' + ruTime(t) + '.'; });
  }
  var LIM_TAIL = '(?: Pick another model to keep going\\.| Pick a model with a lower multiplier to keep going\\.| Your daily usage resets at .+?\\.(?: Standard models still work\\.)?| Your daily hours refill at .+?\\.(?: Models marked free in the picker still work\\.)?|)*';
  var RX = [
    [new RegExp("^The accounts on this device share one daily allowance, and what's left today doesn't cover (a session|an hour) of (.+?)\\.(" + LIM_TAIL + ")$"), function (m, unit, model, tail) {
      return '\u0410\u043A\u043A\u0430\u0443\u043D\u0442\u044B \u043D\u0430 \u044D\u0442\u043E\u043C \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u0435 \u0434\u0435\u043B\u044F\u0442 \u043E\u0434\u043D\u0443 \u0434\u043D\u0435\u0432\u043D\u0443\u044E \u043D\u043E\u0440\u043C\u0443, \u0438 \u043E\u0441\u0442\u0430\u0442\u043A\u0430 \u043D\u0430 \u0441\u0435\u0433\u043E\u0434\u043D\u044F \u043D\u0435 \u0445\u0432\u0430\u0442\u0430\u0435\u0442 \u043D\u0430 ' + (unit === 'a session' ? '\u0441\u0435\u0441\u0441\u0438\u044E' : '\u0447\u0430\u0441') + ' \u0441 ' + model + '.' + limTail(tail);
    }],
    [new RegExp("^Today's usage doesn't cover a session of (.+?)\\.(" + LIM_TAIL + ")$"), function (m, model, tail) {
      return '\u0421\u0435\u0433\u043E\u0434\u043D\u044F\u0448\u043D\u0435\u0433\u043E \u043E\u0441\u0442\u0430\u0442\u043A\u0430 \u043D\u0435 \u0445\u0432\u0430\u0442\u0430\u0435\u0442 \u043D\u0430 \u0441\u0435\u0441\u0441\u0438\u044E \u0441 ' + model + '.' + limTail(tail);
    }],
    [new RegExp("^An hour of (.+?) uses (\\d[\\d.,]*) hours?, and you have (.+?)\\.(" + LIM_TAIL + ")$"), function (m, model, price, have, tail) {
      return '\u0427\u0430\u0441 \u0441 ' + model + ' \u0441\u0442\u043E\u0438\u0442 ' + ruHoursValue(price) + ', \u0430 \u0443 \u0432\u0430\u0441 ' + ruLeft(have) + '.' + limTail(tail);
    }],
    [/^You have used today's Powerful and Balanced usage, so this chat is on (.+), which is free\. It comes back tomorrow\.$/, '\u0412\u044B \u0438\u0437\u0440\u0430\u0441\u0445\u043E\u0434\u043E\u0432\u0430\u043B\u0438 \u0441\u0435\u0433\u043E\u0434\u043D\u044F\u0448\u043D\u0438\u0439 \u043B\u0438\u043C\u0438\u0442 Powerful \u0438 Balanced, \u043F\u043E\u044D\u0442\u043E\u043C\u0443 \u044D\u0442\u043E\u0442 \u0447\u0430\u0442 \u0440\u0430\u0431\u043E\u0442\u0430\u0435\u0442 \u043D\u0430 $1 \u2014 \u044D\u0442\u043E \u0431\u0435\u0441\u043F\u043B\u0430\u0442\u043D\u043E. \u041E\u043D \u0432\u0435\u0440\u043D\u0451\u0442\u0441\u044F \u0437\u0430\u0432\u0442\u0440\u0430.'],
    [/^(.+?) isn't included in your free sessions right now\.(.*)$/, '$1 \u0441\u0435\u0439\u0447\u0430\u0441 \u043D\u0435 \u0432\u0445\u043E\u0434\u0438\u0442 \u0432 \u0431\u0435\u0441\u043F\u043B\u0430\u0442\u043D\u044B\u0435 \u0441\u0435\u0441\u0441\u0438\u0438.$2'],
    [/^You've used all (\d+) Freebuff sessions? for this period\. Sessions reset at (.+?)\.(.*)$/, function (m, n, at, rest) {
      return '\u0412\u044B \u0438\u0441\u043F\u043E\u043B\u044C\u0437\u043E\u0432\u0430\u043B\u0438 \u0432\u0441\u0435 \u0441\u0435\u0441\u0441\u0438\u0438 Freebuff \u0437\u0430 \u044D\u0442\u043E\u0442 \u043F\u0435\u0440\u0438\u043E\u0434 (\u043B\u0438\u043C\u0438\u0442: ' + n + '). \u0421\u0435\u0441\u0441\u0438\u0438 \u043E\u0431\u043D\u043E\u0432\u044F\u0442\u0441\u044F ' + at + '.' + rest;
    }],
    [/^(.*?) It resets in (\d+ minutes?|\d+ hours?|\d+h \d+m)\.(.*)$/, function (m, pre, dur, rest) {
      var p = translateCore(pre) || pre;
      return p + ' \u0421\u0431\u0440\u043E\u0441 \u0447\u0435\u0440\u0435\u0437 ' + String(ruDuration(dur)).replace(/\.$/, '') + '.' + rest;
    }],
    [/^(\d+) other people are already using Freebuff from your network, which is the most we allow at once\. Try again in (\d+ minutes?|\d+ hours?|\d+h \d+m)(?:;| \u2014) a slot opens as soon as one of them finishes\.$/, function (m, n, dur) {
      return '\u0415\u0449\u0451 ' + n + ' \u0447\u0435\u043B. \u0438\u0437 \u0432\u0430\u0448\u0435\u0439 \u0441\u0435\u0442\u0438 \u0443\u0436\u0435 \u043F\u043E\u043B\u044C\u0437\u0443\u044E\u0442\u0441\u044F Freebuff \u2014 \u044D\u0442\u043E \u043C\u0430\u043A\u0441\u0438\u043C\u0443\u043C, \u043A\u043E\u0442\u043E\u0440\u044B\u0439 \u043C\u044B \u0440\u0430\u0437\u0440\u0435\u0448\u0430\u0435\u043C \u043E\u0434\u043D\u043E\u0432\u0440\u0435\u043C\u0435\u043D\u043D\u043E. \u041F\u043E\u0432\u0442\u043E\u0440\u0438\u0442\u0435 \u0447\u0435\u0440\u0435\u0437 ' + ruDuration(dur) + ' \u2014 \u043C\u0435\u0441\u0442\u043E \u043E\u0441\u0432\u043E\u0431\u043E\u0434\u0438\u0442\u0441\u044F, \u043A\u0430\u043A \u0442\u043E\u043B\u044C\u043A\u043E \u043A\u0442\u043E-\u0442\u043E \u0437\u0430\u043A\u043E\u043D\u0447\u0438\u0442.';
    }],
    [/^Your active session is using (.+?)\. End it before switching to (.+?)\.$/, '\u0412\u0430\u0448\u0430 \u0430\u043A\u0442\u0438\u0432\u043D\u0430\u044F \u0441\u0435\u0441\u0441\u0438\u044F \u0438\u0441\u043F\u043E\u043B\u044C\u0437\u0443\u0435\u0442 $1. \u0417\u0430\u0432\u0435\u0440\u0448\u0438\u0442\u0435 \u0435\u0451, \u043F\u0440\u0435\u0436\u0434\u0435 \u0447\u0435\u043C \u043F\u0435\u0440\u0435\u043A\u043B\u044E\u0447\u0438\u0442\u044C\u0441\u044F \u043D\u0430 $2.'],
    [/^All (\d+) of your sessions are in use\. Wait for one to end before starting another\.$/, function (m, n) {
      return '\u0412\u0441\u0435 \u0432\u0430\u0448\u0438 \u0441\u0435\u0441\u0441\u0438\u0438 (' + n + ') \u0441\u0435\u0439\u0447\u0430\u0441 \u0437\u0430\u043D\u044F\u0442\u044B. \u0414\u043E\u0436\u0434\u0438\u0442\u0435\u0441\u044C \u0437\u0430\u0432\u0435\u0440\u0448\u0435\u043D\u0438\u044F \u043E\u0434\u043D\u043E\u0439, \u043F\u0440\u0435\u0436\u0434\u0435 \u0447\u0435\u043C \u043D\u0430\u0447\u0438\u043D\u0430\u0442\u044C \u0434\u0440\u0443\u0433\u0443\u044E.';
    }],
    [/^(.+?)\. Choose another model, or upgrade your plan\.(.*)$/, function (m, pre, rest) {
      return (translateCore(pre) || pre) + '. \u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0434\u0440\u0443\u0433\u0443\u044E \u043C\u043E\u0434\u0435\u043B\u044C \u0438\u043B\u0438 \u0443\u043B\u0443\u0447\u0448\u0438\u0442\u0435 \u0442\u0430\u0440\u0438\u0444.' + rest;
    }],
    [/^This model is closed right now \((.+?)\)\. Choose another\.$/, function (m, until) { return '\u042D\u0442\u0430 \u043C\u043E\u0434\u0435\u043B\u044C \u0441\u0435\u0439\u0447\u0430\u0441 \u0437\u0430\u043A\u0440\u044B\u0442\u0430 (' + String(until).replace(/^Until (.+)$/, function (x, t) { return '\u0434\u043E ' + ruTime(t); }) + '). \u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0434\u0440\u0443\u0433\u0443\u044E.'; }],
    [/^(.+?) is available (.+)\.$/, '$1 \u0431\u0443\u0434\u0435\u0442 \u0434\u043E\u0441\u0442\u0443\u043F\u043D\u0430 $2.'],
    [/^(.+?) Choose another model\.$/, function (m, pre) { return (translateCore(pre) || pre) + ' \u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0434\u0440\u0443\u0433\u0443\u044E \u043C\u043E\u0434\u0435\u043B\u044C.'; }],
    [/^You\u2019ve used today\u2019s (\d+) Cloud hours\. Run this chat on your computer instead(, or push its work to GitHub)?\.$/, function (m, n, gh) {
      return '\u0412\u044B \u0438\u0437\u0440\u0430\u0441\u0445\u043E\u0434\u043E\u0432\u0430\u043B\u0438 \u0441\u0435\u0433\u043E\u0434\u043D\u044F\u0448\u043D\u0438\u0435 \u043E\u0431\u043B\u0430\u0447\u043D\u044B\u0435 \u0447\u0430\u0441\u044B (' + n + '). \u0417\u0430\u043F\u0443\u0441\u0442\u0438\u0442\u0435 \u044D\u0442\u043E\u0442 \u0447\u0430\u0442 \u043D\u0430 \u043A\u043E\u043C\u043F\u044C\u044E\u0442\u0435\u0440\u0435' + (gh ? ' \u0438\u043B\u0438 \u043E\u0442\u043F\u0440\u0430\u0432\u044C\u0442\u0435 \u0435\u0433\u043E \u0440\u0430\u0431\u043E\u0442\u0443 \u0432 GitHub' : '') + '.';
    }],
    [/^(\d[\d.,]*) hours?$/, function (m, n) { return ruHoursValue(n); }],
    [/^(\d[\d.,]*) (?:hour|hours) left$/, function (m, n) { return ruHoursValue(n) + ' \u043E\u0441\u0442\u0430\u043B\u043E\u0441\u044C'; }],
    [/^less than an hour left$/, '\u043C\u0435\u043D\u044C\u0448\u0435 \u0447\u0430\u0441\u0430 \u043E\u0441\u0442\u0430\u043B\u043E\u0441\u044C'],
    [/^(\d+) one-hour sessions? left$/, function (m, n) { return '\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C ' + n + ' ' + ruPlural(n, '\u0441\u0435\u0430\u043D\u0441', '\u0441\u0435\u0430\u043D\u0441\u0430', '\u0441\u0435\u0430\u043D\u0441\u043E\u0432') + ' \u043D\u0430 \u043E\u0434\u0438\u043D \u0447\u0430\u0441'; }],
    [/^(\d+) of (\d+) remaining( \(last known\))?$/, function (m, a, b, last) { return '\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C ' + a + ' \u0438\u0437 ' + b + (last ? ' (\u043F\u043E\u0441\u043B\u0435\u0434\u043D\u0438\u0435 \u0434\u0430\u043D\u043D\u044B\u0435)' : ''); }],
    [/^Daily hours: (.+)$/, function (m, rest) { return '\u0427\u0430\u0441\u044B \u0437\u0430 \u0434\u0435\u043D\u044C: ' + (translateCore(rest) || rest); }],
    [/^(.+?) left of today's (.+?)(?:\.(.*))?$/, function (m, left, lim, rest) {
      var l = translateCore(left) || left;
      if (rest === undefined) return '\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C ' + l + ' \u0438\u0437 ' + lim + ' \u043D\u0430 \u0441\u0435\u0433\u043E\u0434\u043D\u044F';
      var r = String(rest)
        .replace(/ Includes today's \+?([\d.,]+) streak bonus: the streak adds to the daily pool, never the wallet\./, ' \u0412\u043A\u043B\u044E\u0447\u0430\u0435\u0442 \u0431\u043E\u043D\u0443\u0441 \u0441\u0435\u0440\u0438\u0438 +$1: \u0441\u0435\u0440\u0438\u044F \u0434\u043E\u0431\u0430\u0432\u043B\u044F\u0435\u0442 \u0447\u0430\u0441\u044B \u0432 \u0434\u043D\u0435\u0432\u043D\u043E\u0439 \u0437\u0430\u043F\u0430\u0441, \u043D\u043E \u043D\u0435 \u0432 \u043A\u043E\u0448\u0435\u043B\u0451\u043A.')
        .replace(/^ Daily hours refill each day and don't carry over\./, ' \u0414\u043D\u0435\u0432\u043D\u044B\u0435 \u0447\u0430\u0441\u044B \u043F\u043E\u043F\u043E\u043B\u043D\u044F\u044E\u0442\u0441\u044F \u043A\u0430\u0436\u0434\u044B\u0439 \u0434\u0435\u043D\u044C \u0438 \u043D\u0435 \u043F\u0435\u0440\u0435\u043D\u043E\u0441\u044F\u0442\u0441\u044F.');
      return '\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C ' + l + ' \u0438\u0437 ' + lim + ' \u043D\u0430 \u0441\u0435\u0433\u043E\u0434\u043D\u044F.' + r;
    }],
    [/^Try again shortly$/, '\u041F\u043E\u0432\u0442\u043E\u0440\u0438\u0442\u0435 \u0447\u0443\u0442\u044C \u043F\u043E\u0437\u0436\u0435'],
    [/^Try again (at|in) (.+)$/, function (m, prep, t) { return '\u041F\u043E\u0432\u0442\u043E\u0440\u0438\u0442\u0435 ' + (prep === 'at' ? '\u0432 ' + ruTime(t) : '\u0447\u0435\u0440\u0435\u0437 ' + ruDuration(t)); }],
    /* rx6: \u043A\u043E\u043D\u0435\u0446 \u043F\u0440\u0430\u0432\u0438\u043B \u043B\u0438\u043C\u0438\u0442\u043E\u0432 */

    [/^Get (\d+)x usage for \$([\d.]+)$/, 'Получить в $1 раз больше за $$$2'],
    [/^Upgrade for (\d+)x more usage$/, 'Больше использования в $1 раз'],
    [/^Upgrade to (.+)$/, 'Перейти на $1'],
    [/^(\d+)x more premium usage$/, 'В $1 раз больше премиум-использования'],
    [/^Daily hours: (.+)$/, 'Часы за день: $1'],
    [/^Daily hours balance$/, 'Баланс часов за день'],
    [/^(\d+) of (\d+) remaining$/, 'Осталось $1 из $2'],
    [/^(\d+) left of today's (\d+)$/, 'Осталось $1 из $2 на сегодня'],
    [/^(\d+) days? to go$/, 'Осталось $1 дн.'],
    [/^(\d+) hours? on one project$/, '$1 ч. на один проект'],
    [/^Upgrade for more usage$/, 'Больше использования'],
    /* rx2 */
    [/^Auto-archive cloud chats after: (.+)$/, function (m, a) { return 'Автоархивация облачных чатов через: ' + tr(a); }],
    [/^Which country are you in\?: (.+)$/, function (m, a) { return 'В какой вы стране?: ' + tr(a); }],
    [/^Connect and join the Freebuff Discord to earn ([\d,]+) XP as a new member\.$/, 'Подключитесь и вступите в Discord Freebuff, чтобы получить $1 XP как новый участник.'],
    [/^Refer (\d+) friends? or earn ([\d,]+) XP to unlock themes$/, 'Пригласите $1 друзей или заработайте $2 XP, чтобы открыть темы'],
    [/^Send a message (\d+) days? in a row to unlock Streak Fire\.$/, 'Отправляйте сообщения $1 дн. подряд, чтобы открыть «Огненную серию».'],
    [/^(\d+) hours? a day$/, function (m, n) { return n + ' ' + ruPlural(n, 'час', 'часа', 'часов') + ' в день'; }],
    [/^(\d+) hours? wallet bonus each month, not rolled over$/, function (m, n) { return n + ' ' + ruPlural(n, 'час', 'часа', 'часов') + ' бонуса в кошелёк каждый месяц, без переноса'; }],
    [/^Top-up amount: (.+?) for (.+?) hours?$/, 'Сумма пополнения: $1 за $2 ч.'],
    [/^Buy (.+)$/, 'Купить $1'],
    [/^Charges your card (.+?) for (.+?) hours automatically when your hours run low \(under (.+?) hours\), with (.+?)% extra\. Separate from your plan\.$/, 'Автоматически спишет $1 за $2 ч., когда часы заканчиваются (меньше $3 ч.), с бонусом $4%. Отдельно от тарифа.'],
    [/^(\d+(?:\.\d+)?) hrs?$/, '$1 ч.'],
    [/^(\d+:\d+) left of (\d+:\d+)$/, '$1 из $2'],
    [/^(\d+:\d+) of (\d+:\d+) hours used, (\d+:\d+) left$/, 'Использовано $1 из $2 ч., осталось $3'],
    [/^Peak day, ([A-Z][a-z]{2}) (\d{1,2}), (\d{4})$/, function (m, mo, d, y) {
      var mn = { Jan: 'янв.', Feb: 'февр.', Mar: 'мар.', Apr: 'апр.', May: 'мая', Jun: 'июн.', Jul: 'июл.', Aug: 'авг.', Sep: 'сент.', Oct: 'окт.', Nov: 'нояб.', Dec: 'дек.' };
      return 'Пиковый день, ' + d + ' ' + (mn[mo] || mo) + ' ' + y;
    }],
    [/^Peak day, (.+)$/, 'Пиковый день, $1'],
    [/^(\d+) days?$/, function (m, n) { return n + ' ' + ruPlural(n, 'день', 'дня', 'дней'); }],
    [/^Daily activity over (\d+) days, in (.+) time$/, 'Активность за $1 дн., часовой пояс $2'],
    [/^(.+), locked, ([\d,]+) XP$/, '$1 — закрыт, $2 XP'],
    [/^Go to tab (\d)$/, 'Перейти к вкладке $1'],
    [/^Cloud project: (.+)$/, 'Облачный проект: $1'],
    [/^Show answers \((\d+)\)$/, 'Показать ответы ($1)'],
    [/^([\d.,]+) bytes?$/, function (m, n) { var v = Number(String(n).replace(/,/g, '')); return n + ' ' + (v === 0 ? 'байт' : ruPlural(Math.floor(v), 'байт', 'байта', 'байтов')); }],
    /* rx3 */
    [/^(.+?) for ([\d.,]+) hours?$/, '$1 за $2 ч.'],
    [/^Peak day, (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) (\d{1,2}), (\d{4})$/, function (m, mo, d, y) {
      var mn = { Jan: 'янв.', Feb: 'февр.', Mar: 'мар.', Apr: 'апр.', May: 'мая', Jun: 'июн.', Jul: 'июл.', Aug: 'авг.', Sep: 'сент.', Oct: 'окт.', Nov: 'нояб.', Dec: 'дек.' };
      return 'Пиковый день, ' + d + ' ' + mn[mo] + ' ' + y;
    }],
    [/^Get started with (.+)$/, 'Начало работы: $1'],
    /* rx4 */
    [/^Change (.+) shortcut$/, 'Изменить сочетание клавиш: $1'],
    /* rx5 */
    [/^(\d+) days, (.+) time\.$/, function (m, n, z) { return n + ' ' + ruPlural(n, 'день', 'дня', 'дней') + ', часовой пояс ' + z + '.'; }],
    [/^(\d+) days, (.+) time\. Send a message today to continue your streak\.$/, function (m, n, z) { return n + ' ' + ruPlural(n, 'день', 'дня', 'дней') + ', часовой пояс ' + z + '. Отправьте сообщение сегодня, чтобы продлить серию.'; }],
    [/^(.*?)Your daily hours refill at (.+?) and are spent before your wallet\.(.*)$/, function (m, pre, at, rest) {
      var r = (rest || '')
        .replace(/ (\d[\d.,]*) wallet bonus each month/, ' $1 бонуса в кошелёк каждый месяц')
        .replace(/, next on ([^;]+);/, ', следующий — $1;')
        .replace(/; it replaces any unused bonus instead of adding to it\./, '; он заменяет неиспользованный бонус, а не прибавляется к нему.')
        .replace(/^ Regional allowance\. Your plan includes (.+?) a day in full-access countries\./, ' Региональная надбавка. Ваш тариф включает $1 в день в странах полного доступа.')
        .replace(/ It’s under Account settings → Country\./, ' Это в разделе настроек «Аккаунт» → «Страна».');
      var when = String(at).replace(/^(.+?) (.+) time$/, '$1 по часовому поясу $2');
      return (pre ? tr(pre) + ' ' : '') + 'Дневные часы пополняются в ' + when + ' и расходуются раньше кошелька.' + r;
    }]
  ];
  var ATTRS = ['placeholder', 'title', 'aria-label', 'alt'];
  var SKIP_TAGS = { SCRIPT: 1, STYLE: 1, CODE: 1, PRE: 1, TEXTAREA: 1, NOSCRIPT: 1, SVG: 1, MATH: 1, CANVAS: 1, TEMPLATE: 1 };
  var started = false;

  function has(obj, key) {
    return Object.prototype.hasOwnProperty.call(obj, key);
  }

  function translateCore(core) {
    if (has(DICT, core)) return DICT[core];
    for (var i = 0; i < RX.length; i++) {
      var re = RX[i][0];
      if (re.test(core)) {
        var out = core.replace(re, RX[i][1]);
        if (out !== core) return out;
      }
    }
    return null;
  }

  function translateValue(raw) {
    if (typeof raw !== 'string' || !raw) return null;
    var m = raw.match(/^(\s*)([\s\S]*?)(\s*)$/);
    if (!m) return null;
    var core = m[2];
    if (!core) return null;
    var hit = translateCore(core);
    if (hit === null) return null;
    return m[1] + hit + m[3];
  }

  function skipElement(el) {
    if (!el || el.nodeType !== 1) return true;
    if (SKIP_TAGS[el.tagName]) return true;
    if (el.isContentEditable) return true;
    if (el.getAttribute && el.getAttribute('translate') === 'no') return true;
    if (el.classList && el.classList.contains('notranslate')) return true;
    return false;
  }

  function translateTextNode(node) {
    if (!node || node.nodeType !== 3) return;
    var parent = node.parentElement;
    if (skipElement(parent)) return;
    var next = translateValue(node.nodeValue);
    if (next !== null && next !== node.nodeValue) node.nodeValue = next;
  }

  function translateAttrs(el) {
    if (!el || el.nodeType !== 1) return;
    for (var i = 0; i < ATTRS.length; i++) {
      var name = ATTRS[i];
      var val = el.getAttribute(name);
      if (!val) continue;
      var next = translateValue(val);
      if (next !== null && next !== val) el.setAttribute(name, next);
    }
    if (el.tagName === 'INPUT') {
      var type = (el.getAttribute('type') || '').toLowerCase();
      if (type === 'button' || type === 'submit' || type === 'reset') {
        var v = el.value;
        var nv = translateValue(v);
        if (nv !== null && nv !== v) el.value = nv;
      }
    }
  }

  var QUEUE = [];
  var scheduled = false;

  function flush() {
    scheduled = false;
    var items = QUEUE;
    QUEUE = [];
    for (var i = 0; i < items.length; i++) {
      var it = items[i];
      try {
        if (it.kind === 'text') translateTextNode(it.node);
        else if (it.kind === 'el') { translateTree(it.node); }
        else if (it.kind === 'attr') translateAttrs(it.node);
      } catch (e) { /* страница могла перерисоваться */ }
    }
  }

  function schedule(item) {
    QUEUE.push(item);
    if (QUEUE.length > 4000) QUEUE.shift();
    if (!scheduled) {
      scheduled = true;
      if (typeof requestAnimationFrame === 'function') requestAnimationFrame(flush);
      else setTimeout(flush, 16);
    }
  }

  function translateTree(root) {
    if (!root) return;
    if (root.nodeType === 3) { translateTextNode(root); return; }
    if (root.nodeType !== 1 && root.nodeType !== 9 && root.nodeType !== 11) return;
    if (root.nodeType === 1) {
      if (skipElement(root)) return;
      translateAttrs(root);
    }
    // Числовые константы NodeFilter: 1 = элемент, 4 = текст, 1 = принять, 2 = отклонить.
    var walker = document.createTreeWalker(root, 5, {
      acceptNode: function (n) {
        if (n.nodeType === 1) return skipElement(n) ? 2 : 1;
        return 1;
      }
    });
    var node = walker.nextNode();
    while (node) {
      if (node.nodeType === 3) translateTextNode(node);
      else if (node.nodeType === 1) translateAttrs(node);
      node = walker.nextNode();
    }
  }

  function start() {
    if (started) return;
    started = true;
    // Первый проход после загрузки DOM и первичной отрисовки React.
    setTimeout(function () {
      try { translateTree(document.documentElement); } catch (e) { /* ignore */ }
    }, 600);
    setTimeout(function () {
      try { translateTree(document.documentElement); } catch (e) { /* ignore */ }
    }, 2500);

    try {
      var mo = new MutationObserver(function (mutations) {
        for (var i = 0; i < mutations.length; i++) {
          var m = mutations[i];
          if (m.type === 'characterData') {
            schedule({ kind: 'text', node: m.target });
          } else if (m.type === 'attributes') {
            schedule({ kind: 'attr', node: m.target });
          } else if (m.type === 'childList') {
            for (var j = 0; j < m.addedNodes.length; j++) {
              var n = m.addedNodes[j];
              if (n.nodeType === 3) schedule({ kind: 'text', node: n });
              else if (n.nodeType === 1) schedule({ kind: 'el', node: n });
            }
          }
        }
      });
      mo.observe(document.documentElement || document, {
        childList: true, subtree: true, characterData: true, attributes: true,
        attributeFilter: ATTRS
      });
    } catch (e) { /* ignore */ }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start, { once: true });
  } else {
    start();
  }
  } catch (e) { /* переводчик не должен ломать окно */ }
})();
'@

$asarPatchNodeJs = @'
// Патчит app.asar: добавляет переводчик веб-интерфейса в electron/hosted-preload.cjs.
// Аргументы: <app.asar> <файл словаря> <файл переводчика> <файл резервной копии asar>
// Вывод: STATE=applied | STATE=already | STATE=locked | STATE=error:<текст>
'use strict';
const fs = require('fs');
const crypto = require('crypto');
const vm = require('vm');

const [asarPath, dictPath, translatorPath, backupPath] = process.argv.slice(2);
const START = '/* === ru-freebuff: начало локализации веб-интерфейса === */';
const END = '/* === ru-freebuff: конец локализации веб-интерфейса === */';
const VER = '/* ru-freebuff: web-translator v9 */';
const MENU_REL = 'electron/companion/menu.cjs';
const MENU_MARK = '/* ru-freebuff: companion menu ru */';
// Перевод правой кнопки питомца Buffy (родное меню Electron, не веб).
const MENU_PAIRS = [
  ["idle: 'is idle', greeting: 'says hi', poked: 'is idle', dragged: 'is idle',", "idle: 'без дела', greeting: 'здоровается', poked: 'без дела', dragged: 'без дела',"],
  ["thinking: 'is thinking', working: 'is working', running: 'is running a command', waiting: 'is waiting',", "thinking: 'думает', working: 'работает', running: 'выполняет команду', waiting: 'ждёт',"],
  ["'needs-you': 'needs you', question: 'has a question', done: 'is done', celebrate: 'is celebrating',", "'needs-you': 'нужен вам', question: 'есть вопрос', done: 'закончил', celebrate: 'празднует',"],
  ["stuck: 'is stuck', asleep: 'is asleep',", "stuck: 'застрял', asleep: 'спит',"],
  ["const SLEEP_LABELS = [[5, '5 min'], [10, '10 min'], [30, '30 min'], [0, 'Never']]", "const SLEEP_LABELS = [[5, '5 мин'], [10, '10 мин'], [30, '30 мин'], [0, 'Никогда']]"],
  ["const PRESENCE_LABELS = [['lively', 'Lively'], ['quiet', 'Quiet'], ['paused', 'Paused']]", "const PRESENCE_LABELS = [['lively', 'Активный'], ['quiet', 'Тихий'], ['paused', 'На паузе']]"],
  ["STATUS_FOR_STATE[view.state] ?? 'is idle'", "STATUS_FOR_STATE[view.state] ?? 'без дела'"],
  ["label: a.label, click: () => actions.answer(a.id, view.requestId ?? null)", "label: ({ Approve: 'Одобрить', Deny: 'Отклонить', Allow: 'Разрешить', 'Always allow': 'Разрешать всегда' }[a.label] ?? a.label), click: () => actions.answer(a.id, view.requestId ?? null)"],
  ["label: 'Skip the intro',", "label: 'Пропустить знакомство',"],
  ["label: 'Hide companion',", "label: 'Скрыть питомца',"],
  ["label: 'Fall asleep after',", "label: 'Засыпать через',"],
  ["toggle('Celebrate milestones', 'celebrate'),", "toggle('Отмечать достижения', 'celebrate'),"],
  ["toggle('Sound when Freebuff needs you', 'sound'),", "toggle('Звук, когда вы нужны Freebuff', 'sound'),"],
  ["toggle('Bounce the Dock icon when Freebuff needs you', 'badge')", "toggle('Подпрыгивать значку Dock, когда вы нужны Freebuff', 'badge')"],
  ["toggle(`${view.shortcutLabel ?? '⌥Space'} shortcut`, 'shortcut'),", "toggle(`Горячая клавиша ${view.shortcutLabel ?? '⌥Space'}`, 'shortcut'),"],
  ["label: 'Microphone',", "label: 'Микрофон',"],
  ["label: 'System default',", "label: 'По умолчанию (система)',"],
  ["'is not available here' : 'is taken by another app'", "'недоступно здесь' : 'занято другим приложением'"],
  ["label: 'Following windows is not available here',", "label: 'Следование за окнами здесь недоступно',"],
  ["label: 'Follow windows again',", "label: 'Снова следовать за окнами',"],
  ["label: 'Open Freebuff',", "label: 'Открыть Freebuff',"],
  ["label: 'Quit Freebuff',", "label: 'Выйти из Freebuff',"],
];

function buildMenu(orig) {
  let code = orig;
  let n = 0;
  for (const [from, to] of MENU_PAIRS) {
    if (code.includes(to)) { n++; continue; }
    if (code.includes(from)) { code = code.split(from).join(to); n++; }
  }
  if (n === 0) return null;
  if (!code.includes(MENU_MARK)) code = code.replace(/\s+$/, '') + '\r\n' + MENU_MARK + '\r\n';
  new vm.Script(code, { filename: 'companion/menu.cjs' });
  return Buffer.from(code, 'utf8');
}

// Перевод питомца Buffy: реплики, надписи пузыря и подсказки диктовки (отдельные файлы Electron).
const COMP_FILES = [
  {
    rel: 'electron/companion/voice.cjs',
    mark: '/* ru-freebuff: companion voice ru */',
    check: true,
    pairs: [
      ["'Hi, I’m Buffy'", "'Привет, я Бафи'"],
      ["'Hey!', 'Hi again', 'Ready when you are'", "'Привет!', 'Снова привет', 'Готова, когда ты готов'"],
      ["'Hey', 'Hm?', 'That tickles', 'Yes?'", "'Эй', 'Гм?', 'Щекотно', 'Да?'"],
      ["'I’m up', 'Welcome back', 'Oh, hi'", "'Я проснулась', 'С возвращением', 'О, привет'"],
      ["'Done', 'All set', 'That’s that', 'Nice'", "'Готово', 'Всё сделано', 'Вот и всё', 'Отлично'"],
      ["'Okay, okay', 'I’m awake!', 'Easy there'", "'Ладно, ладно', 'Я не сплю!', 'Полегче'"],
      ["'We go again', 'Next one lands', 'Shake it off'", "'Пробуем снова', 'В следующий раз получится', 'Стряхнули и дальше'"],
      ["'Doc here. I’ve read up on this'", "'Док на связи. Я всё изучил'"],
      ["'Good to see you', 'Shall we begin?', 'Where were we?'", "'Рад тебя видеть', 'Начнём?', 'Где мы остановились?'"],
      ["'Yes?', 'Noted', 'Hmm', 'Go on'", "'Да?', 'Записал', 'Хм', 'Продолжай'"],
      ["'Back already?', 'Resuming', 'Just reading'", "'Уже вернулся?', 'Продолжаю', 'Просто читаю'"],
      ["'As predicted', 'As I suspected', 'Clean result'", "'Как и предсказывал', 'Как я и подозревал', 'Чистый результат'"],
      ["'That’s plenty', 'Please, I’m reading', 'Most irregular'", "'Достаточно', 'Пожалуйста, я читаю', 'Весьма необычно'"],
      ["'Technically, that was expected', 'Fascinating', 'Back to the books'", "'Технически это ожидаемо', 'Любопытно', 'Возвращаюсь к книгам'"],
      ["'Chef’s in. What are we cooking?'", "'Шеф на месте. Что готовим?'"],
      ["'Kitchen’s open', 'Aprons on', 'Ready to cook'", "'Кухня открыта', 'Фартуки надели', 'Готовлю'"],
      ["'Oui?', 'Taste this', 'Hands clean?', 'Mm'", "'Уи?', 'Попробуй это', 'Руки чистые?', 'Мм'"],
      ["'Ovens on', 'Back to the line', 'Service!'", "'Печи включены', 'Возвращаюсь к плите', 'Заказ!'"],
      ["'Order up', 'Plated', 'Chef’s kiss'", "'Заказ готов', 'В тарелке', 'Шефский поцелуй'"],
      ["'Not the hat', 'Out of my kitchen', 'Too many cooks'", "'Не трогай колпак', 'С кухни долой', 'Слишком много поваров'"],
      ["'Send it back', 'Burnt. Again', 'Fresh pan'", "'Верни на доработку', 'Сгорело. Опять', 'Чистая сковорода'"],
      ["'Old Buff. Been doing this a while'", "'Старый Бафф. Занимаюсь этим давно'"],
      ["'Ah, there you are', 'Back again', 'Pull up a chair'", "'А, вот и ты', 'Снова здесь', 'Присаживайся'"],
      ["'Eh?', 'Easy now', 'Mm-hm', 'I’m listening'", "'А?', 'Полегче', 'Угу', 'Я слушаю'"],
      ["'Just resting my eyes', 'Where was I', 'Still here'", "'Просто глаза прикрыл', 'На чём я остановился', 'Всё ещё здесь'"],
      ["'Good work', 'There we go', 'Done and dusted'", "'Хорошая работа', 'Вот так-то', 'Сделано и закончено'"],
      ["'My back', 'Alright, alright', 'Kids these days'", "'Спина моя', 'Ладно, ладно', 'Нынешняя молодёжь'"],
      ["'Seen worse', 'Happens to the best', 'Try it again'", "'Видал и хуже', 'С лучшими бывает', 'Попробуй ещё раз'"],
      ["'Rocky on stage. Let’s jam'", "'Рокки на сцене. Давай зажжём'"],
      ["'Let’s rock', 'Mic check', 'Ready to play'", "'Зажигаем', 'Проверка микрофона', 'Готов играть'"],
      ["'Yeah?', 'Rock on', 'Woo', 'Check'", "'Да?', 'Рок!', 'Ух', 'Проверка'"],
      ["'Encore!', 'Back on stage', 'Tuned up'", "'На бис!', 'Снова на сцене', 'Настроился'"],
      ["'Nailed it', 'That’s a hit', 'Rock on'", "'В точку', 'Хит!', 'Рок!'"],
      ["'Easy on the strings', 'Too loud!', 'Feedback!'", "'Полегче со струнами', 'Слишком громко!', 'Обратная связь!'"],
      ["'Wrong chord', 'Off-key', 'Take two'", "'Не тот аккорд', 'Фальшиво', 'Дубль два'"],
      ["1: 'I’ll wave when Freebuff needs you'", "1: 'Я помашу, когда понадоблюсь Freebuff'"],
      ["2: 'Hover me to send a message'", "2: 'Наведи на меня, чтобы написать сообщение'"],
      ["3: '⌥Space calls me from anywhere'", "3: '⌥Space вызывает меня из любого окна'"],
    ],
  },
  {
    rel: 'electron/companion/state.cjs',
    mark: '/* ru-freebuff: companion state ru */',
    check: true,
    pairs: [
      ["parts.push(`${t.done} done`)", "parts.push(`${t.done} готово`)"],
      ["parts.push(`${t.failed} stuck`)", "parts.push(`${t.failed} застряло`)"],
      ["`${waiting.length} ${waiting.length === 1 ? 'needs' : 'need'} you`", "`${waiting.length} ${waiting.length === 1 ? 'ждёт' : 'ждут'} тебя`"],
      ["text: 'Freebuff needs your OK'", "text: 'Freebuff нужно твоё согласие'"],
      ["label: 'Review'", "label: 'Проверить'"],
    ],
  },
  {
    rel: 'electron/companion/renderer/dist/companion.js',
    mark: '/* ru-freebuff: companion ui ru */',
    check: false,
    pairs: [
      ['"I’ll wave when Freebuff needs you"', '"Я помашу, когда понадоблюсь Freebuff"'],
      ['"Hover me to send a message"', '"Наведи на меня, чтобы написать сообщение"'],
      ['"⌥Space calls me from anywhere"', '"⌥Space вызывает меня из любого окна"'],
      ['`Click or ${$} to type`', '`Клик или ${$} — написать`'],
      ['"Message Buffy"', '"Написать Бафи"'],
      ['"Couldn’t send. Press Enter to retry."', '"Не отправилось. Нажми Enter, чтобы повторить."'],
      ['"Sent"', '"Отправлено"'],
      ['"Queued"', '"В очереди"'],
      ['"Start dictation"', '"Начать диктовку"'],
      ['"Stop dictation"', '"Остановить диктовку"'],
      ['"Cancel transcription"', '"Отменить расшифровку"'],
      ['"Cancel microphone request"', '"Отменить запрос микрофона"'],
      ['"Listening"', '"Слушаю"'],
      ['"Transcribing"', '"Расшифровываю"'],
      ['"Starting the mic"', '"Включаю микрофон"'],
      ['"Didn’t hear anything, check your mic"', '"Ничего не слышно, проверь микрофон"'],
      ['"Dictation failed. Please try again."', '"Диктовка не удалась. Попробуй ещё раз."'],
      ['"Dictation needs microphone access in a supported browser or the desktop app."', '"Для диктовки нужен доступ к микрофону в браузере или приложении."'],
      ['"No audio was recorded. Please try again."', '"Звук не записался. Попробуй ещё раз."'],
      ['"No microphone was found. Connect a microphone and try again."', '"Микрофон не найден. Подключи микрофон и попробуй ещё раз."'],
      ['"The microphone is unavailable. Check whether another app is using it."', '"Микрофон недоступен. Проверь, не занят ли он другим приложением."'],
      ['"The microphone stopped working. Please try dictating again."', '"Микрофон перестал работать. Попробуй продиктовать ещё раз."'],
      ['"The recording could not be read. Please try a shorter dictation."', '"Запись не читается. Попробуй продиктовать короче."'],
      ['"Transcription took too long. Please try again."', '"Расшифровка заняла слишком много времени. Попробуй ещё раз."'],
      ['`waiting ${U} min`', '`ждёт ${U} мин`'],
      ['`waiting ${Math.floor(U/60)} h`', '`ждёт ${Math.floor(U/60)} ч`'],
    ],
  },
];

function buildTextFile(orig, spec) {
  let code = orig;
  let n = 0;
  for (const [from, to] of spec.pairs) {
    if (code.includes(to)) { n++; continue; }
    if (code.includes(from)) { code = code.split(from).join(to); n++; }
  }
  if (n === 0) return null;
  if (!code.includes(spec.mark)) code = code.replace(/\s+$/, '') + '\r\n' + spec.mark + '\r\n';
  if (spec.check) new vm.Script(code, { filename: spec.rel });
  return Buffer.from(code, 'utf8');
}

function state(s) { console.log('STATE=' + s); }

function parseAsar(buf) {
  const headerSize = buf.readUInt32LE(4);
  const jsonSize = buf.readUInt32LE(12);
  const header = JSON.parse(buf.slice(16, 16 + jsonSize).toString('utf8'));
  const base = 8 + headerSize;
  return { header, base };
}

function entryFor(header, rel) {
  let node = header;
  for (const part of rel.split('/')) node = node.files[part];
  return node;
}

function buildPreload(orig, dictText, translatorTemplate) {
  const dict = Object.create(null);
  for (const line of dictText.split(/\r?\n/)) {
    if (!line || line.startsWith('#')) continue;
    const i = line.indexOf(' ||| ');
    if (i < 0) continue;
    const k = line.slice(0, i).trim();
    const v = line.slice(i + 5).trim();
    if (!k || !v) continue;
    if (dict[k] === undefined) dict[k] = v;
  }
  if (!translatorTemplate.includes('/*__DICT__*/{}')) throw new Error('нет метки словаря');
  const translator = translatorTemplate.replace('/*__DICT__*/{}', JSON.stringify(dict));
  let base = orig;
  const oldStart = base.indexOf(START);
  if (oldStart >= 0) {
    const oldEnd = base.indexOf(END, oldStart);
    if (oldEnd >= 0) base = base.slice(0, oldStart) + base.slice(oldEnd + END.length);
  }
  // Точка с запятой обязательна: оригинальный preload кончается на "}))" без неё.
  const code = base.replace(/\s+$/, '') + '\r\n;\r\n' + START + '\r\n' + translator + '\r\n' + VER + '\r\n' + END + '\r\n';
  new vm.Script(code, { filename: 'hosted-preload.cjs' });
  return code;
}

try {
  const buf = fs.readFileSync(asarPath);
  const { header, base } = parseAsar(buf);
  const targetRel = 'electron/hosted-preload.cjs';
  const target = entryFor(header, targetRel);
  if (!target) { state('error:нет hosted-preload.cjs'); process.exit(1); }
  const origPreload = buf.slice(base + Number(target.offset), base + Number(target.offset) + Number(target.size)).toString('utf8');
  const patches = new Map();
  const menuEntry = entryFor(header, MENU_REL);
  if (menuEntry) {
    const ms = base + Number(menuEntry.offset);
    const origMenu = buf.slice(ms, ms + Number(menuEntry.size)).toString('utf8');
    if (!(origMenu.includes(MENU_MARK) && origMenu.includes('Скрыть питомца'))) {
      const nb = buildMenu(origMenu);
      if (nb) patches.set(MENU_REL, nb);
    }
  }
  for (const spec of COMP_FILES) {
    const e = entryFor(header, spec.rel);
    if (!e) continue;
    const s = base + Number(e.offset);
    const origFile = buf.slice(s, s + Number(e.size)).toString('utf8');
    if (origFile.includes(spec.mark)) continue;
    const nb = buildTextFile(origFile, spec);
    if (nb) patches.set(spec.rel, nb);
  }
  if (origPreload.includes(START) && origPreload.includes(VER) && patches.size === 0) { state('already'); process.exit(0); }

  const dictText = fs.readFileSync(dictPath, 'utf8');
  const translatorTemplate = fs.readFileSync(translatorPath, 'utf8');
  const newPreload = Buffer.from(buildPreload(origPreload, dictText, translatorTemplate), 'utf8');

  // Все файлы в порядке их смещений в asar.
  const entries = [];
  (function walk(node, rel) {
    for (const [name, child] of Object.entries(node.files || {})) {
      const p = rel ? rel + '/' + name : name;
      if (child.files) walk(child, p);
      else entries.push({ path: p, node: child });
    }
  })(header, '');
  entries.sort((a, b) => Number(a.node.offset) - Number(b.node.offset));

  let offset = 0;
  const parts = [];
  for (const { path: rel, node } of entries) {
    let data;
    if (rel === targetRel) {
      data = newPreload;
    } else if (patches.has(rel)) {
      data = patches.get(rel);
    } else {
      const start = base + Number(node.offset);
      data = buf.slice(start, start + Number(node.size));
    }
    node.size = data.length;
    node.offset = String(offset);
    if (node.integrity && node.integrity.algo === 'sha256') {
      node.integrity.hash = crypto.createHash('sha256').update(data).digest('hex');
    }
    offset += data.length;
    parts.push(data);
  }

  const json = Buffer.from(JSON.stringify(header), 'utf8');
  const pad = (4 - ((json.length + 4) % 4)) % 4;
  const headerPickleSize = 4 + 4 + json.length + pad;
  const out = Buffer.alloc(8 + headerPickleSize + offset);
  out.writeUInt32LE(4, 0);
  out.writeUInt32LE(headerPickleSize, 4);
  out.writeUInt32LE(headerPickleSize - 4, 8);
  out.writeUInt32LE(json.length, 12);
  json.copy(out, 16);
  let pos = 8 + headerPickleSize;
  for (const part of parts) { part.copy(out, pos); pos += part.length; }

  // Резервная копия исходного asar (один раз).
  if (!fs.existsSync(backupPath)) {
    fs.mkdirSync(require('path').dirname(backupPath), { recursive: true });
    fs.writeFileSync(backupPath, buf);
  }

  const tmp = asarPath + '.ru-new';
  fs.writeFileSync(tmp, out);
  try {
    fs.renameSync(tmp, asarPath);
    state('applied');
  } catch (e) {
    try { fs.unlinkSync(tmp); } catch (e2) {}
    if (e.code === 'EPERM' || e.code === 'EBUSY' || e.code === 'EACCES') { state('locked'); process.exit(3); }
    state('error:' + e.code); process.exit(1);
  }
} catch (e) {
  state('error:' + (e && e.message ? e.message : String(e)));
  process.exit(1);
}
'@

function Invoke-AsarPatch {
    param([string]$NodeExe, [string]$NodeJsFile, [string]$AppAsar, [string]$DictFile, [string]$TranslatorFile, [string]$BackupAsar)

    $output = & $NodeExe $NodeJsFile $AppAsar $DictFile $TranslatorFile $BackupAsar 2>&1
    $line = $output | Where-Object { $_ -match '^STATE=' } | Select-Object -Last 1
    $state = 'error:нет ответа'
    if ($line) { $state = $line.ToString().Substring(6) }
    return $state
}

function Invoke-WebLocalization {
    param([string]$Resources, [string]$BackupDir)

    $asarPath = Join-Path $Resources 'app.asar'
    if (-not (Test-Path -LiteralPath $asarPath)) {
        Write-Host "  пропущено (нет app.asar)" -ForegroundColor DarkGray
        return $false
    }
    $nodeExe = Join-Path $Resources 'node\node.exe'
    if (-not (Test-Path -LiteralPath $nodeExe)) {
        Write-Host "  пропущено (нет node.exe)" -ForegroundColor DarkGray
        return $false
    }
    $tmpDir = Join-Path $env:TEMP ('ru-freebuff-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
    try {
        $dictFile = Join-Path $tmpDir 'web_dict.txt'
        $transFile = Join-Path $tmpDir 'web_translator.js'
        $nodeJsFile = Join-Path $tmpDir 'asar_patch_node.js'
        [System.IO.File]::WriteAllText($dictFile, $webDictText, $utf8NoBom)
        [System.IO.File]::WriteAllText($transFile, $webTranslatorText, $utf8NoBom)
        [System.IO.File]::WriteAllText($nodeJsFile, $asarPatchNodeJs, $utf8NoBom)
        if (-not (Test-Path -LiteralPath $BackupDir)) {
            New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
        }
        $backupAsar = Join-Path $BackupDir 'app.asar.orig'

        $state = Invoke-AsarPatch -NodeExe $nodeExe -NodeJsFile $nodeJsFile -AppAsar $asarPath -DictFile $dictFile -TranslatorFile $transFile -BackupAsar $backupAsar
        if ($state -eq 'already') {
            Write-Host "  веб-интерфейс уже переведён" -ForegroundColor DarkGray
            return $false
        }
        if ($state -eq 'applied') {
            Write-Host "  веб-интерфейс переведён (app.asar обновлён)" -ForegroundColor Green
            if (-not (Get-Process -Name 'Freebuff' -ErrorAction SilentlyContinue)) {
                $exe = Join-Path (Split-Path $Resources -Parent) 'Freebuff.exe'
                if (Test-Path -LiteralPath $exe) {
                    Start-Process -FilePath $exe
                    Write-Host "  Freebuff запущен." -ForegroundColor Green
                }
            }
            return $true
        }
        if ($state -ne 'locked') {
            Write-Host "  ошибка перевода веб-интерфейса: $state" -ForegroundColor Red
            return $false
        }

        Write-Host "  Freebuff запущен и держит app.asar." -ForegroundColor Yellow
        Write-Host "  Закрываю Freebuff, чтобы применить перевод..." -ForegroundColor Yellow
        try { Get-Process -Name 'Freebuff' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue } catch { }
        $deadline = (Get-Date).AddSeconds(40)
        $closed = $false
        while ((Get-Date) -lt $deadline) {
            Start-Sleep -Milliseconds 500
            if (-not (Get-Process -Name 'Freebuff' -ErrorAction SilentlyContinue)) { $closed = $true; break }
            try { Get-Process -Name 'Freebuff' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue } catch { }
        }
        if (-not $closed) {
            Write-Host "  не удалось закрыть Freebuff. Закройте его вручную и запустите скрипт снова." -ForegroundColor Red
            return $false
        }
        Start-Sleep -Milliseconds 1500
        $state = Invoke-AsarPatch -NodeExe $nodeExe -NodeJsFile $nodeJsFile -AppAsar $asarPath -DictFile $dictFile -TranslatorFile $transFile -BackupAsar $backupAsar
        if ($state -eq 'already' -or $state -eq 'applied') {
            Write-Host "  веб-интерфейс переведён (app.asar обновлён)" -ForegroundColor Green
            $exe = Join-Path (Split-Path $Resources -Parent) 'Freebuff.exe'
            if (Test-Path -LiteralPath $exe) {
                Start-Process -FilePath $exe
                Write-Host "  Freebuff запущен." -ForegroundColor Green
            }
            return $true
        }
        Write-Host "  не удалось применить перевод: $state" -ForegroundColor Red
        return $false
    } finally {
        Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

$changedFiles = 0

Write-Host "Freebuff Desktop: $resources"
Write-Host "1/2 Интерфейс и сервер (штатные файлы)..."

$uiFiles = @()
if (Test-Path -LiteralPath $shippedUiDir) {
    $uiFiles = Get-ChildItem -LiteralPath $shippedUiDir -Filter 'index-*.js' -File
}
foreach ($uiFile in $uiFiles) {
    if (Update-JsStrings -Path $uiFile.FullName) { $changedFiles++ }
}
if (Update-JsStrings -Path $shippedOrchestrator) { $changedFiles++ }

Write-Host "2/2 Загруженные hot-bundle обновления..."
if (Test-Path -LiteralPath $bundlesRoot) {
    $bundleDirs = Get-ChildItem -LiteralPath $bundlesRoot -Directory | Where-Object {
        Test-Path -LiteralPath (Join-Path $_.FullName 'orchestrator.js')
    }
    foreach ($bundle in $bundleDirs) {
        $bundleOrchestrator = Join-Path $bundle.FullName 'orchestrator.js'
        $marker = '/* ru-freebuff: localized UI is served from shipped resources */'
        $raw = $utf8NoBom.GetString([System.IO.File]::ReadAllBytes($bundleOrchestrator))
        if ($raw.Contains($marker)) {
            Write-Host "  уже отключён: $($bundle.Name)" -ForegroundColor DarkGray
            continue
        }
        # Подписанный hot-bundle проверяется по хэшу. Комментарий делает его
        # недействительным, чтобы при следующем запуске приложение взяло
        # переведённые штатные файлы из resources\orchestrator\ui.
        [System.IO.File]::AppendAllText($bundleOrchestrator, "`n" + $marker + "`n", $utf8NoBom)
        Write-Host "  помечен для отключения: $($bundle.Name)" -ForegroundColor Yellow
        $changedFiles++
    }
}

Write-Host "3/3 Веб-интерфейс (app.asar)..."
if (Invoke-WebLocalization -Resources $resources -BackupDir $backupDir) { $changedFiles++ }

Write-Host ""
if ($changedFiles -gt 0) {
    Write-Host "Готово. Изменено файлов: $changedFiles." -ForegroundColor Green
    Write-Host "Резервные копии: $backupDir"
    Write-Host "Если Freebuff не открылся сам, полностью закройте и снова запустите его."
} else {
    Write-Host "Изменений нет: перевод уже установлен." -ForegroundColor Yellow
}
