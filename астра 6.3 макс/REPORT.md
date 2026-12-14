# SKYLANE • версия 1.1

Обновление затрагивает все десять машин игрока. В мастер-файле 516 объектов. Кузов мнётся в месте контакта. При сильных ударах отделяются панели, разбиваются фары и стёкла. На приборном экране появляется схема повреждений. При 100% урона машина теряет колёса, останавливается двигатель, начинается пожар и прекращается текущий заезд. Клавиша R возвращает целую машину, удержание Z позволяет отмотать события до удара.

В физическом тесте Sirocco дважды направляли к одному дереву в Золотой долине. При начальных 108 км/ч машина получила 46,56% урона. При 244,8 км/ч урон достиг 100%, отделились 12 групп деталей. Числа зависят от машины и условий контакта. На десяти автомобилях прошли 181 проверку. В архиве исходников лежат журналы qa/package_collision.txt и qa/package_wreck.txt. Ограничения и методика описаны в DEVELOPMENT.md. Гражданский поток не получил разрушаемую геометрию, коллизия машины игрока сохраняет упрощённую форму.

В Windows-архиве 1.1 файл Skylane.exe и данные Skylane.pck идут вместе. Архив весит 60 967 196 байт. При запуске EXE через Wine 10 в режиме OpenGL работали 15 звуковых слоёв. Нативная Windows не проверялась.

SHA-256 для Skylane-1.1-Windows-x64.zip

`3701bda1e3759330fa085393cca91d6a12cd0990f502c53da01511c9d3cd5d64`

---

# Архивный отчёт о версии 1.0

Дальнейшие цифры, ограничения и хеш относятся к исходному выпуску.


## Как начать

Распакуйте весь архив Windows x64 и откройте Skylane.exe. Сохраните рядом Skylane.pck. Для упрощённого рендера запустите Skylane-OpenGL.cmd. Внешние программы для игры не нужны. Файл README_RU.txt содержит управление и примеры консольных команд.

Старт — в ярко-красной Sirocco на правой полосе в Золотой долине. Первая проверка скорости находится прямо впереди. Для полного круга откройте F2, выберите «Кольцо» и нажмите Enter. Поезжайте прямо через арку и проходите следующие ворота. На карте M можно поставить GPS кликом или выбрать ближайшее к курсору событие клавишей X. Клавиша R ставит машину обратно на дорогу.

## Что вошло в игру

В отдельном мире размером 4096 × 4096 м есть «Золотая долина», «Снежный хребет», «Медный каньон» и «Лазурный берег». Общая длина 11 маршрутов по горизонтальной проекции их осей составляет 48,04 км. Кольцо «Корона» занимает 20,651 км. На карте встречаются горные повороты, сквозные тоннели, мосты, заправки, фермы и приморские посёлки.

Гараж содержит ровно десять ездовых машин. Поведение меняют масса, привод, кривые сцепления и тяги, передаточные отношения, подвеска и аэродинамика. Сочетание параметров определяет сильные стороны машины. На гравии Kite через 4 с достигла 113,8 км/ч, Sirocco за то же время — 81,5 км/ч.

Машина | Назначение | Привод | Класс | Мощность, л. с.
---|---|---|---|---:
Flick | Хетчбэк | FWD | B 624 | 211
Linea | Седан | FWD | C 540 | 182
Bison | Маслкар | RWD | A 748 | 506
Comet | Спорткупе | RWD | A 792 | 387
Velvet | Гран-турер | RWD | S 831 | 594
Sirocco | Суперкар | AWD | S 927 | 723
Kite | Ралли | AWD | A 784 | 355
Atlas | Внедорожник | AWD | B 652 | 379
Dune | Пикап | RWD | B 606 | 391
Mistral | Родстер | RWD | D 485 | 122

В гараже доступны краски, покрытия, полосы, диски, шесть групп улучшений и восемь настроек. Первая находка Mistral даёт янтарный вариант. Машина доступна сразу. В игре 22 активности и точки интереса со счётом, включая радары, зоны средней скорости, дрифт, прыжки, спринты, кольцо, кросс, талисманы и фототочки. Профиль хранит настройки, рекорды и кредиты. За кредиты можно открыть перламутр.

Трафик ездит по полосам в двух направлениях. В пуле 32 места, бюджет до 26 активных машин, шесть разных моделей. Приблизившись к игроку, они переходят на динамические коллизии. В тесте движения за ведущей машиной гражданский автомобиль снизил скорость до 0,83 м/с при дистанции 8,47 м. В отдельном манёвре зарегистрирован удар и износ. Проверены переходы между дорогами.

## Управление

Клавиша | Действие
---|---
WASD, стрелки | Газ, тормоз, задний ход, руль
Пробел, Z, R | Ручник, перемотка, восстановление
Tab или F1, 1–4 | Гараж и его разделы
M, X, Delete | Карта, быстрый старт выбранного события, очистка GPS
C, B, правая кнопка мыши | Камера, обзор назад, поворот взгляда
J, Q, E | Режим коробки, понижение и повышение передачи
P, F, F12 | Фоторежим, фокус в Forward+, снимок
F2, F3, F4 | Тестовое меню, телеметрия, скрытие HUD
Ё или ~ | Консоль, для справки введите help
Esc, F11 | Пауза, полный экран

## Сцена и инструменты

В приложении был только текстовый промпт. В Linux-среде отсутствовали Windows-каталог W: и подготовленный проект. Создан один новый проект /workspace/work/Skylane с использованием установленного Godot 4.7.2. Blender 4.3.2 уже был установлен. Создан пустой мастер. Установлен локальный клиент MCP, без глобальной регистрации. Идентифицирован сервер MCP for Blender, методы get_scene_info и execute_blender_code, адрес localhost:9882. Перед моделированием подтверждены точные путь /workspace/work/Skylane/Opus55ForzaUltracodeEffort.blend и пустая сцена, создана резервная копия. После моделирования клиент подтвердил 306 объектов. Из сцены экспортированы 56 моделей GLB, в том числе 10 игровых машин, 6 гражданских и 40 моделей для мира. Сцену сохранили с видимой Sirocco. Остальные коллекции включаются через Outliner. Blender закрыт через тот же MCP.

## Что проверено

* Чистая копия из Git без .godot импортирована заново. Основная сцена запустилась и прошла повторный набор интеграционных проверок без ошибок.
* Физический автопроезд прошёл всё кольцо без телепортаций и без подмены движения. Время на таймере 6 мин 4,45 с. Скорость достигала 311,2 км/ч. Поток был отключён. На прямой самой быстрой оказалась Sirocco с 344,1 км/ч. Подробные замеры всех машин приведены в DEVELOPMENT.md.
* Отдельно проверены контакты колёс, торможение, реакция трафика, переключение погоды, активация зон, трамплин, покупка покрытия и загрузка профиля. Проверки отдельных ворот и очков использовали программное воспроизведение состояния машины. Есть журнал и снимки в qa/.
* Сборка Windows x64 после распаковки прошла запуск в Wine 10 без окна и с окном OpenGL. Оба процесса вернули 0, в игре было 18 гражданских машин и 4 контакта подвески. В графическом режиме активировались 13 звуковых каналов. Wine сообщил о недоступном уровне белого SDR.
* Визуальная проверка выполнена в Godot с Vulkan Forward+ и OpenGL Compatibility. Проверены размеры 1280 × 720 и 1920 × 1080. Система использовала программный рендер llvmpipe. Наблюдалось от 1 до 4 FPS, поэтому целевые 30–60 FPS на игровом ПК и плавность записи не подтверждены. В ходе контрольного круга выборки MEMORY_STATIC лежали в пределах 136–145 МиБ. В ускоренном стендовом тесте была диагностика заполнения очереди задач Jolt. Десять испытаний завершены.
* Остаются упрощения. Соперник движется по трассе без контакта с игроком, мелкий декор пропускает машину, износ влияет на тягу без деформаций кузова. Возможны неточные перестроения и видимые швы отдельных объектов. Реальные геймпад, аудиовыход, Windows 11 и дискретный GPU не проверялись.

Статусы и границы проверок собраны в FEATURE_MATRIX.md. Порядок воспроизведения сборки и работы с моделями находится в DEVELOPMENT.md. RESEARCH_NOTES.md перечисляет использованные материалы.

Контрольная сумма SHA-256 Windows-архива — f97962130ef47e759018f3bf02487effd86041ca24fe33ddfb5460fc9b487e59.

## Claude Opus 5.5 Godot Forza Session Metrics

```text
Project: Godot 4.7 Forza-style open-world racing game — SKYLANE
Effort level under test: ultracode (label from the supplied brief, no effort change made)
Run/session identifier: 20261212T214457Z
Working-directory full path: /workspace/work/Skylane
Start timestamp and timezone: 2026-12-13T00:44:57+03:00
End timestamp and timezone: 2026-12-13T10:25:39+03:00
Elapsed wall-clock time (HH:MM:SS): 09:40:42 (measured, includes interruption)
Elapsed minutes: 580.70 (measured and rounded)
Known pauses / resumed segments: last pre-resume clock sample 2026-12-13T01:26:11+03:00, first post-resume clock sample 2026-12-13T10:23:13+03:00. Observed gap 08:57:02. Exact downtime endpoints unavailable. Two observed work windows total about 00:43:40 (43.67 min) excluding this gap.

Requested model: Claude Opus 5.5 (label from brief)
Actual model identifier(s): Codex based on GPT-6. Exact deployment identifier unavailable. No delegated agents.
Input tokens (state whether uncached or inclusive): unavailable
Cache-read tokens: unavailable
Cache-write tokens: unavailable
Output tokens: unavailable
Thinking/reasoning tokens (included / separate / unavailable): unavailable
Deduplicated total tokens: unavailable
Usage source and observation cutoff: session counters not exposed through the accessible runtime, checked by report close.
Exact token usage unavailable from the accessible runtime.
Unmeasured work / limitations: elapsed clock starts after initial cloud setup and reading the attachment. Report sealing, compression of source archive and final response follow the cutoff.

Token-only API-equivalent cost (USD): unavailable
Official pricing source, verification date and tier: https://platform.claude.com/docs/en/about-claude/pricing, accessed 2026-12-13 (OS UTC+03). Standard API tier not applicable to the actual model.
Rates and formula used: no rates applied. For mutually exclusive categories the formula would be sum(tokens_i * USD_per_million_i) / 1,000,000.
Measured / estimated / unavailable, with reasons: elapsed measured, interruption from observed interval, tokens and cost unavailable. The requested Anthropic model was not the executing model.

Blender MCP server/tool namespace actually used: MCP for Blender (mcp-for-blender 2.5.2), get_scene_info, execute_blender_code
Blender host: localhost
Blender port: 9882
Blender master file: Opus55ForzaUltracodeEffort.blend
Verified full path of master file: /workspace/work/Skylane/Opus55ForzaUltracodeEffort.blend
Approximate number of major Blender assets created: 56 GLB models, 306 Blender objects
```
