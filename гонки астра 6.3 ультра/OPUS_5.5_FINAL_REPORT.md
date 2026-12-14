# Ridgeway · отчёт исходной версии 1.0

Сведения в этом отчёте относятся к первой сборке. Описание мягкого кузова, разрушений и проверок версии 1.2 находится в README.md, DEVELOPMENT.md и PROGRESS.md.

**Сборка Windows x64 и исходники Godot 4.7.2 готовы.** Распакуйте игровой ZIP и запустите Ridgeway.exe рядом с Ridgeway.pck. Старт в Solis на фестивальной прямой. Поддерживается отдельный режим запуска через Ridgeway-OpenGL.cmd. Игра локальная, установки Blender и Godot для запуска не требует. Логотип, модели, дороги, эффекты и звук созданы для проекта.

## Что можно попробовать

- F1 открывает 10 доступных машин. Vela — хетчбэк, Oris — седан, Brava — маслкар, Kite — спорткупе, Lyra — гран-турер, Solis — суперкар, Trek — ралли, Mesa — внедорожник, Titan — пикап, Mira — родстер. Q/E переключают вкладки гаража, A/D меняют параметр. Доступны 6 видов улучшений и 8 регулировок, диски, цвет, полосы и покрытие. Специальные дизайны приобретаются за заработанные CR.
- WASD или стрелки управляют автомобилем, пробел включает ручник, H подаёт сигнал, C меняет камеру, R возвращает на дорогу, Z перематывает машину. На руление и ускорение влияют поверхность, дождь, настройки, привод и повреждения.
- M открывает карту. ЛКМ или Enter устанавливает GPS-цель, E у значка перемещает к старту, X отменяет. N включает линию с подсказкой торможения. Есть асфальт, бетон, грунт, гравий, трава, песок и мокрое покрытие.
- F2 открывает точки перемещения, испытания, погоду, время, трафик, параметры графики и помощников. Клавиша под Esc открывает консоль. Для списка введите help. P открывает фоторежим, F3 скрывает интерфейс, F12 сохраняет PNG, F11 меняет режим окна. Описание остальных команд, управления с геймпада и сохранений в README.md.
- Четыре региона занимают примерно 4 × 4 км. Долина Роса, Белый хребет, Янтарные каньоны и Бирюзовый берег связаны 18 дорогами с 31 перекрёстком. Всего 45,16 км дорог. Большое кольцо — 26,18 км.
- 19 точек активностей. Два радара, две скоростных зоны, две дрифт-зоны, трамплин, три спринта с соперниками, кольцо на время, кросс, четыре щита, две фототочки и спрятанная Mira. Обнаружение родстера открывает специальную схему окраски. Все машины доступны с первого запуска.
- Трафик состоит из шести типов транспорта, от компактной машины до автобуса, грузовика и трактора. Пул из 22 машин, кинематическое движение вдалеке и физическая реакция вблизи, дистанция, приоритеты, торможение, обгоны, восстановление, зависимость от времени и района. На стоянках 12 автомобилей. Два бесконтактных соперника участвуют в спринтах.

## Проверки и ограничения

1. Готовый Windows EXE проверен через Wine 10. В Godot и Wine получены и просмотрены кадры с виртуального экрана, включая 1280×720 и 1920×1080. Проверены Vulkan Forward+ и OpenGL. В журнале Wine были сообщения о службе Bluetooth и определении яркости SDR. Они не помешали запуску. Проверки на физическом ПК с Windows 11 не было. Сборка не подписана.
2. Среда не предоставила аппаратную видеокарту. Windows EXE в Wine на Mesa llvmpipe, Vulkan, 1280×720 за 32 отрисованных кадра показал 1,70 FPS, в среднем 586,75 мс, медиана 612,89 мс, p95 810,01 мс. В кадре при разгоне 1079 вызовов рисования, 581 896 примитивов. В программном OpenGL 1024×576 счётчик на кадрах регионов показал от 2 до 4 FPS. Цель 60 FPS и нижняя граница 30 FPS на стенде не достигнуты. Скорость на реальном игровом ПК остаётся неизвестной.
3. Полный круг пройден без отрисовки и без трафика через управляющие действия, без принудительного изменения положения. Время 8 мин 45,53 с, пик скорости 321,32 км/ч, вылетов нет. В отдельных ускоренных тестах Jolt предупреждал о кратковременном заполнении очереди заданий. Три прогона стриминга дали стабильные замеры памяти и числа узлов в конце кругов. Самый долгий вызов обновления сектора занял 45,32 мс. Бесшовность при рендеринге всего круга не подтверждена.
4. Импортированы и проверены 10 игровых машин, 6 моделей транспорта, 26 объектов окружения, 10 фестивальных объектов и чайка. Среди проверок — повторный рендер кузовов и салонов после доработки приборных панелей, все четыре пары колёс и тормозных дисков, переключение машин и разгон. Для Solis разгон до 100 км/ч на сухом асфальте занял 2,77 с, на мокром 3,17 с. Измерения по десяти машинам и прототипу VehicleBody3D включены в DEVELOPMENT.md.
5. Автотест трафика прошёл 5685 шагов, включая торможение, пересечение, обгон и аварию. На отдельном круге с движущейся камерой проверено 473 активации, внезапных появлений в поле зрения не обнаружено. Машины пользуются 17 дорогами, один грунтовый участок зарезервирован для трамплина.
6. В тесте зарегистрированы результаты всех 19 активностей. Для прыжка использована реальная физика, для остальных — воспроизведение траекторий. Проверены улучшение и сохранение рекорда, пропуск ворот и место в гонке. Вручную все испытания от начала до конца не проходились. Часть небольших декораций не имеет коллизий. Повреждения влияют на тягу, без деформации кузова. Перемотка восстанавливает только машину игрока и прекращает активный заезд.
7. Проверены все 124 условия в тесте интерфейса, включая повторные команды консоли, настройки, меню, восстановление профиля и имитацию кнопок и осей геймпада. Физический контроллер не подключался. Отдельные тесты подтвердили покупку окраски один раз, награду за находку, сохранение баланса и выпуск кадра PNG без HUD. На тестовом аудиовыходе проверены 67 оригинальных сэмплов и 10 банков мотора.
8. Окружение предоставило Linux вместо предполагаемого диска W. Создан собственный проект в /workspace/work/Ridgeway. Установленный Blender 4.3.2 подключён через локальный MCP. До моделирования вызваны get_scene_info и execute_blender_code, сверен точный путь, создана резервная копия исходного состояния. Все изменения моделей и экспорт выполнены через проверенный сервер. Мастер содержит 258 объектов в пяти коллекциях. Игровая сборка читает импортированные ресурсы, исходный .blend в неё не входит.

## Участники и учёт

Разработка велась в Codex на GPT-6. Параллельные агенты унаследовали ту же модель и настройки. Выделялись задачи исследования и объектов окружения, моделирования машин, физики, ландшафта, трафика, подготовки Windows и звука, проверки интерфейса. Управление Blender MCP, интеграция, фестиваль, погода, навигация, интерфейс, упаковка и проверка результатов выполнялись в основной сессии. Время параллельных задач отдельно не прибавлялось. Метка ultracode перенесена из названия теста и не является измерением фактического режима Codex. Настройки усилий не менялись.

## Claude Opus 5.5 Godot Forza Session Metrics

Project: Godot 4.7 Forza-style open-world racing game (Ridgeway)
Effort level under test: ultracode (label in the supplied brief, no effort changes)
Run/session identifier: rw1
Working-directory full path: /workspace/work/Ridgeway
Start timestamp and timezone: 2026-12-13T11:33:43+03:00
End timestamp and timezone: 2026-12-13T16:46:37+03:00
Elapsed wall-clock time (HH:MM:SS): 05:12:54 (measured)
Elapsed minutes: 312.90 (measured)
Known pauses / resumed segments: last OS observation before interruption 2026-12-13T11:52:04+03:00, first OS observation after resume 2026-12-13T16:36:08+03:00. Gap 04:44:04. Approximate time outside this gap 00:28:50. The gap is bounded by observations, not an exact runtime suspension counter.

Requested model: Claude Opus 5.5 (attached benchmark)
Actual model identifier(s): Codex based on GPT-6, inherited by all delegated agents. Exact API model ID unavailable.
Input tokens (state whether uncached or inclusive): unavailable
Cache-read tokens: unavailable
Cache-write tokens: unavailable
Output tokens: unavailable
Thinking/reasoning tokens (included / separate / unavailable): unavailable
Deduplicated total tokens: unavailable
Usage source and observation cutoff: runtime available to this task at 2026-12-13T16:46:37+03:00 provides no per-request accounting for this run.
Unmeasured work / limitations: includes no separate billing figures for subtasks. File reading and environment startup preceded the first timestamp. Packaging the completed report follows the cutoff.

Exact token usage unavailable from the accessible runtime.

Token-only API-equivalent cost (USD): unavailable
Official pricing source, verification date and tier: https://platform.claude.com/docs/en/about-claude/pricing applies to Anthropic models. No corresponding tier or verification date for the model used.
Rates and formula used: none
Measured / estimated / unavailable, with reasons: measured elapsed time, estimated active time, usage and cost unavailable due to missing usage records and a different model.

Blender MCP server/tool namespace actually used: MCP for Blender over stdio, get_scene_info and execute_blender_code
Blender host: localhost
Blender port: 9882
Blender master file: Opus55ForzaUltracodeEffort.blend
Verified full path of master file: /workspace/work/Ridgeway/Opus55ForzaUltracodeEffort.blend
Approximate number of major Blender assets created: 53 exported GLB files, 258 mesh objects.
