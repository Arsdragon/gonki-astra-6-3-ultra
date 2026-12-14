# DAYBREAK / Costa Alba

**Обновление Racing** добавляет пять гонок с пятью соперниками в каждой. Нажмите G или F7. Описание и результаты обновления находятся в DEVELOPMENT.md и validation/racing-*.txt.

## Исходная версия до обновления

Собрана одиночная аркадная гонка для Windows x64. В первом запуске Vela стоит на побережье перед радаром. Для езды используйте WASD, для смены машины Tab, для карты M, для возврата на трассу R. Нажмите F2 для настройки мира и помощников, F3 для консоли, T для тюнинга, P для фотокамеры, Esc для паузы. Полный список клавиш находится в README_RU.txt.

## Что проверено

- Проект создан с нуля на облачной Linux-машине, поскольку каталог на W: не был подключён. Godot 4.7.2 и Blender 4.3.2 уже были установлены. Установлен MCP for Blender 2.5.2 в отдельном окружении Python. Уровень усилий не менялся.
- До моделирования get_scene_info показал пустую сцену. Клиент сверил открытый файл и порт через execute_blender_code, затем создал резервную копию. Редактирование моделей, сохранение и экспорт проходили через проверенный MCP. Источник содержит 10 автомобилей, 4 транспортных модели и 23 элемента окружения. В Godot импортированы 15 файлов GLB с UV-развёрткой. Машины имеют по четыре отдельных колеса, тормозные диски, отделку, руль и источники световой индикации.
- Из гаража выбраны Vela, Pico, Forma, Riot, Comet, Linea, Brava, Atlas, Mesa и Perla. Для каждой машины измерены разгон и торможение. Тесты из распакованной сборки пройдены после исправления ошибки сериализации сцепления и передаточных чисел. Результаты в DEVELOPMENT.md и validation/windows-drive.txt.
- Доступны побережье, высокогорье, каньон и долина. Общая длина по узлам 55,942 км, основное кольцо 24,236 км. В тесте движения без трафика достигнут последний узел кольца, сбросов 0. Пик скорости на кольце 117,85 км/ч. Отдельно на повторяемом прямом участке Vela достигла 304,5 км/ч.
- В потоке используются компактная машина, такси, фургон и грузовик. Есть выбор плотности, полосы, замедление у препятствий и простая реакция на касание. Подтверждено движение трафика. Включены пять состояний погоды, смена времени, настройки машин, карта с маршрутом, радары, средняя скорость, дрифт, прыжок, контрольные точки, кольцевой таймер и профиль пользователя. Очки испытаний проверены подачей сценарных позиций отдельно от теста руления. В тесте трамплина автомобиль пролетел 41,85 м.
- Старт Windows EXE, гараж, заезд и графика проверены под Wine 10. Повторный импорт чистой копии исходников в Linux и запуск основной сцены успешны. Проверены кадры в 1280×720 и 1920×1080. Для Windows ZIP SHA-256 равен 0eaa3fcd4c6234c48e0008c17ea0447d9bdfd65b93a684f1116814037e68b1e5.

## Ограничения

Это стилизованная игровая сборка. Физика использует кинематическую модель и пробы рельефа. Возможны пересечения камеры с декорациями, столкновения у ограждений, появление транспорта в поле зрения и позднее появление растительности. Трафик не моделирует полноценные правила проезда всех развилок. Отсутствуют сетевой режим, соперники в гонках, повреждения и перемотка. Салон и приборы упрощены. Режим фоторедактирования ограничен управлением камерой и зумом.

Вместо Forward+ используется рендерер совместимости. В тесте EXE через Wine на программном Mesa llvmpipe получено около 1,65 кадра/с в 1280×720. Цель плавной записи в этой среде не достигнута. F4 включает экономный режим. Нативный запуск Windows 11, аппаратная видеокарта, прослушивание звука и физический геймпад не проверялись. Состояние отдельных функций перечислено в FEATURE_MATRIX.md.

## Claude Opus 5.5 Godot Forza Session Metrics

Project: Godot 4.7 Forza-style open-world racing game
Effort level under test: ultracode (attached benchmark label only, actual setting unchanged)
Run/session identifier: 20261212T153940Z
Working-directory full path: /workspace/work/Daybreak
Start timestamp and timezone: 2026-12-12T18:39:40+03:00
End timestamp and timezone: 2026-12-12T19:10:42+03:00
Elapsed wall-clock time (HH:MM:SS): 00:31:02
Elapsed minutes: 31.03
Known pauses / resumed segments: none. Measured from setup after prompt receipt through validation and report preparation, excluding final packaging.

Requested model: Claude Opus 5.5 (benchmark document)
Actual model identifier(s): OpenAI Codex based on GPT-6. No subagents.
Input tokens (state whether uncached or inclusive): unavailable
Cache-read tokens: unavailable
Cache-write tokens: unavailable
Output tokens: unavailable
Thinking/reasoning tokens (included / separate / unavailable): unavailable
Deduplicated total tokens: unavailable
Usage source and observation cutoff: Exact token usage unavailable from the accessible runtime.
Unmeasured work / limitations: No session-scoped counters exposed.

Token-only API-equivalent cost (USD): unavailable
Official pricing source, verification date and tier: https://platform.claude.com/docs/en/about-claude/pricing is inapplicable to the actual runtime. No tier or rates applied.
Rates and formula used: unavailable
Measured / estimated / unavailable, with reasons: elapsed measured from OS timestamps. Token and USD totals unavailable, no estimates.

Blender MCP server/tool namespace actually used: MCP for Blender, get_scene_info and execute_blender_code via stdio client
Blender host: localhost
Blender port: 9882
Blender master file: Opus55ForzaUltracodeEffort.blend
Verified full path of master file: /workspace/work/Daybreak/Opus55ForzaUltracodeEffort.blend
Approximate number of major Blender assets created: 37 (10 player vehicles, 4 civilian vehicles, 23 modular props)
