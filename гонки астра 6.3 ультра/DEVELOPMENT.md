# Ridgeway · технические заметки

Исходный проект для Godot 4.7.2 stable ed1daf0bf, GDScript и C++17, Forward+, физика Jolt с частотой 120 Гц. Подробное управление в README.md, проверки в FEATURE_MATRIX.md и tests/. Движок для Windows включён в EXE. Исходники в отдельном архиве не требуют авторских инструментов для игры.

## Открытие, сборка и воспроизводимость

1. Откройте project.godot через менеджер проектов Godot 4.7.2 и дождитесь импорта. Запустите F5. Для CLI из корня используйте команды ниже.
2. Для экспорта установите стандартные шаблоны Godot 4.7.2 stable. В папке с игрой должны остаться Ridgeway.exe, Ridgeway.pck, ridge_lattice.dll и файлы лицензий. Экспортёр проверяет заголовки PE и PCK и копирует справку и запасной способ запуска. При работе под Linux аргумент --tpz позволяет указать официальный архив шаблонов. Его SHA-512 сверяется с опубликованной суммой.
3. Для регенерации рельефа запустите tests/world_bake.gd, затем tools/chart.gd. Не нужно делать это для обычного запуска. Для звука используются tools/synthesize_audio.py и tools/crash_fx_audio.py с NumPy, для карточек машин tools/gallery.gd с реальным рендерером. После изменения материалов или ресурсов повторите импорт.

~~~sh
godot --headless --import
godot --path .
godot --headless --fixed-fps 60 --quit-after 120 -- --test
python tools/export_windows.py --godot godot
~~~

## Структура

- main.tscn и scripts/main.gd собирают граф игры, загружают настройки, обрабатывают паузу, свободную камеру, восстановление и историю машины. При перемещении синхронизируются Node3D и PhysicsServer3D. scripts/inputs.gd регистрирует физические клавиши и оси.
- scripts/world_routes.gd задаёт сеть в метрах. Прямые и кривые делят точки в узлах. Точки поверхности, локальный уклон, поперечный вектор и признаки мостов или тоннелей используются совместно рендерером, трафиком, A* и событиями. 18 дорог, 31 перекрёсток, 45 164,34 м. Нулевая дорога образует кольцо 26 179,17 м.
- Долина Роса в центре и на западе, Белый хребет на севере, Янтарные каньоны на юго-западе и Бирюзовый берег на востоке. Центр карты в начале координат. Основная площадь поездок примерно 4 × 4 км. За границей и в глубокой воде действует автоматический возврат.
- scripts/world_map.gd с seed 21921 запекает 1025 × 1025 высот с шагом 4 м. Предварительно подготовлены откосы и выемки. scripts/world_stream.gd подменяет дальние сектора детальными блоками 256 м. WorkerThreadPool готовит данные. Узлы и GPU-ресурсы создаются на основном потоке. Рядом с дорогами используются MultiMesh, дистанционное отсечение, общие коллайдеры и упрощённые стволы. Вдали и у мелких декоративных объектов коллизий нет.
- scripts/vehicle.gd и car_*.gd используют параметры из data/cars, включая кривые момента, привод, трансмиссию, шины, пружины, тормоза, аэродинамику и настройки. Для дисков есть альтернативные геометрии и независимый цвет. Урон уменьшает тягу максимум на 22 процента. Камера в scripts/drive_cam.gd. Результаты сравнения с VehicleBody3D ниже.
- scripts/traffic*.gd построены вокруг 22 повторно используемых машин и общей логики полос. Рядом с игроком Jolt управляет корпусом, отдалённое движение кинематическое. Пороги переключения 82 и 103 м. Удаление за 485 м. Плотность зависит от дороги, часа и ручной настройки. 12 машин припаркованы. Соперники следуют маршруту и не сталкиваются с игроком.
- scripts/festival.gd читает data/festival.tres. Ворота сверяют направление движения и локальную ширину. Для трасс контролируется порядок ворот, при выезде за пределы коридора попытка отменяется. У прыжка отдельно фиксируются отрыв и посадка. Время отсчитывается по физическим шагам. Вторая попытка без улучшения не стирает рекорд. Фототочка проверяет расположение автомобиля и факт записи файла.
- scripts/climate.gd и data/sky.tres объединяют часы, освещение, туман, облачность, дождь, вероятность вспышек и мокрое покрытие. Цикл суток занимает 36 мин 48 с. Автосмена погоды включается в F2. Скрипт soundscape.gd микширует 70 оригинальных сэмплов, загруженных в начале поездки.
- HUD и панели — scripts/display.gd на Control в CanvasLayer, отдельный SubViewport для предпросмотра окраски. Навигация — scripts/nav.gd, AStar3D, маршрут прокладывается до ближайшей точки дороги. Включаемая подсказка замедления оценивает угол будущего поворота.
- scripts/records.gd ведёт версионированный JSON, временный файл и предыдущую копию. При восстановлении отбрасываются текущая гонка, история перемотки и динамические машины.
- В графике выбран упор на силуэты, динамическое солнце, туман, шейдерное небо, локальное освещение, SSAO и glow. В быстром режиме меньше дальность теней и внутреннее разрешение. Вариант OpenGL не требует Vulkan. Глобальная трассировка непрямого освещения не используется.

## Мягкий кузов и столкновения в версии 1.2

В исходном архиве лежат готовые расширения Godot для Windows x64 и Linux x86-64. Для пересборки на Linux понадобятся Python 3, g++ с C++17 и MinGW-w64 x86-64. Запустите `python tools/build_lattice.py`, затем перезапустите редактор и заново экспортируйте игру. Для одной платформы добавьте `--only linux` или `--only windows`. Переменные CXX и MINGW_CXX позволяют выбрать компиляторы. Заголовок native/gdextension_interface.h получен от Godot 4.7.2 через `--headless --dump-gdextension-interface`. Нужна стандартная сборка Godot с одинарной точностью.

### Как проходит удар

1. Для каждого из 10 кузовов tools/body_sections.py считывает через Blender MCP профиль в 13 поперечных сечениях. Высоты хранятся в data/body_sections.json. Расширение native/lattice.cpp создаёт 195 узлов в 13 рядах по 5 × 3 точки и 1711 продольных, поперечных и диагональных связей. Масса распределена с учётом высоты узла и положения вдоль кузова. Десять узлов у центрального тоннеля закреплены в локальной системе отсчёта автомобиля. Жёсткость порогов и силовой клетки салона выше жёсткости передней и задней зон смятия.
2. Jolt рассчитывает движение автомобиля с частотой 120 Гц. scripts/vehicle.gd объединяет точки одного контакта, определяет относительную скорость сближения, нормаль и полученный импульс. Лучи по деформированной поверхности уточняют ширину и высоту препятствия. У узкой опоры и плоской стены разное пятно контакта. Порог непрерывного обнаружения в Jolt уменьшен до 0,4 для узких препятствий на стыке секций.
3. В системе координат кузова контактная пружина и демпфер нагружают узлы. В расчёт входят приведённая масса, инерционные нагрузки при линейном и угловом ускорении. Метод XPBD делает четыре подшага по 1/480 с и четыре итерации на подшаг. В упругой области связь стремится вернуться к исходной длине. После предела текучести меняется её свободная длина. Разорванная связь перестаёт передавать усилие. Соседние слои ограничивают взаимное проникновение.
4. scripts/body_frame.gd перестраивает 24 выпуклые секции Jolt по новым положениям узлов вне расчёта контактов. При движении порог обновления составляет 4 мм, при затухании 0,6 мм. Смещение центра масс вычисляется по тем же весам, что и в решателе. При следующем ударе Jolt использует текущие секции, а каркас сохраняет накопленное смятие и разрывы.
5. scripts/axle_damage.gd вычисляет смещение ступицы, развал, схождение, состояние подвески и зазор до арки у каждого колеса. Эти данные изменяют точки опоры, ход, демпфирование, направление сил шины и сопротивление качению. scripts/car_visuals.gd использует ту же геометрию для колёс и тормозных дисков. Повреждения влияют на траекторию и при всех четырёх колёсах.
6. Вершинный шейдер scripts/crush.gdshaderinc интерполирует смещения узлов из текстуры RGBAF и пересчитывает нормали. Поверхности, полосы и отделяемые панели следуют каркасу. Клавиша F4 показывает узлы, важнейшие целые связи, все связи с остаточным изменением длины от 2%, разрывы и углы схождения.
7. Перемотка восстанавливает положения, скорости, текущую свободную длину каждой связи, активные пятна контакта и состояние деталей. История до аварии остаётся доступной после полной поломки. R и ремонт в меню сбрасывают структуру. Перемещение по карте сохраняет повреждения.

### Границы модели

Общее движение и первый импульс контакта рассчитывает Jolt. Внутренний решатель работает в системе координат кузова, последовательно обновляя форму внешних секций и подвеску. Перемещение узлов ограничено для устойчивости при многократных ударах. Есть разделение соседних слоёв, полного самоконтакта всех поверхностей нет. Механизмы подвески представлены точками крепления и лучами. Давление в шинах и деформация протектора отдельно не рассчитываются. Лёгкие касания до порога урона, приземления на колёса и касания днищем не создают ударной нагрузки на каркас. Остаточные изгибы и разрывы каркаса определяет решатель. Отрыв обвеса и колёс, трещины стекла, падение тяги и остановка двигателя при 100% урона используют игровые пороги.

Отделённые части на 12 секунд получают собственные твёрдые тела. Для колёс используются цилиндры, для панелей — коробки. Обломки сталкиваются с окружением, проезду машин они не мешают. Z очищает летящие части и эффекты. Мягкий кузов действует на все машины игрока. Фоновый трафик использует жёсткие корпуса.

### Проверки

~~~sh
godot --headless --fixed-fps 120 --script tests/soft_collision.gd -- --test
godot --headless --fixed-fps 120 --script tests/soft_handling.gd -- --test
godot --headless --fixed-fps 120 --script tests/soft_post.gd -- --test
godot --headless --fixed-fps 120 --script tests/soft_wheels.gd -- --test
godot --headless --fixed-fps 120 --script tests/crash_physics.gd -- --test
godot --headless --fixed-fps 60 --script tests/crash_visuals.gd -- --test
godot --fixed-fps 120 --write-movie ../brava.avi --resolution 1280x720 --script tests/crash_movie.gd -- --test --two --structure --highspeed
~~~

soft_collision проверяет упругий возврат, остаточное смятие, разрыв, повторный удар о ту же стену и продолжение расчёта из снимка. soft_handling прикладывает одинаковые зеркальные нагрузки. soft_post направляет каждую машину на стойку шириной 24 см левым углом, правым и по центру. После каждого столкновения машина переносится без ремонта на ровный участок для измерения увода. soft_wheels сравнивает видимое и физическое положение колёс. В последнем тесте Brava дважды сталкивается с временным отбойником на фестивальной прямой. Полученная запись содержит 120 кадров в секунду для просмотра удара в замедлении.

## Blender MCP

Окружение не содержало указанного в задании диска W или существующего проекта. В /workspace/work/Ridgeway создан отдельный пустой мастер. Перед моделированием клиент tools/connect.py вызвал по stdio MCP for Blender → localhost:9882 инструменты get_scene_info и execute_blender_code, сверил /workspace/work/Ridgeway/Opus55ForzaUltracodeEffort.blend и скопировал исходное состояние в backups. При повторных подключениях сверка пути обязательна. Blender 4.3.2. Установлены локально blender-mcp 2.0.0, mcp-for-blender 2.5.2 и mcp 1.30.0. Данные из маркетплейсов не использовались.

Мастер сохранён с коллекциями Cars, Traffic, Festival, Props и Gulls. Результат — 414 объектов и 53 файла glTF 2.0. У всех машин проверены оси, UV, материалы и четыре пары колёс и тормозных дисков с центрами на осях. В Blender продольная ось +Y, вверх +Z. В игре вперёд −Z, вверх +Y. Размеры в метрах. В мастер-файле модели разнесены для просмотра, при экспорте каждая центрируется. Включён импорт готовых GLB, прямой импорт .blend отключён. Для обычного запуска MCP не нужен.

При переэкспорте запустите один собственный Blender с мастер-файлом и дополнением MCP for Blender на localhost:9882. Клиент завершится, если путь отличается. Воспроизводимое окружение использует виртуальную среду с blender-mcp==2.0.0, MCP_ADDON_DIR указывает на каталог blender_mcp/bundled из пакета. Не включайте несколько подключений к одной сцене. Штатные скрипты изменяют только свои коллекции. Для нового проекта tools/empty.py создаёт пустой файл, только если мастер отсутствует. Для текущего проекта этот шаг пропустите.

~~~sh
blender --factory-startup Opus55ForzaUltracodeEffort.blend --python tools/start_connector.py
# В отдельном терминале активируйте виртуальное окружение Python
python tools/connect.py
python tools/connect.py cars.py
python tools/connect.py body_sections.py
python tools/connect.py traffic.py
python tools/connect.py props.py
python tools/connect.py festival.py
python tools/connect.py wildlife.py
python tools/connect.py inspect_cars.py
godot --headless --import
~~~

## Повторная проверка

~~~sh
godot --headless --fixed-fps 60 --script tests/state.gd -- --test
godot --headless --fixed-fps 120 --script tests/traffic_test.gd
godot --headless --fixed-fps 30 --script tests/traffic_lap.gd
godot --headless --fixed-fps 120 --script tests/events_check.gd
godot --headless --fixed-fps 60 --script tests/world_laps.gd -- --pace
godot --headless --script tests/audio_check.gd
XDG_DATA_HOME="$PWD/../uisave" godot --headless --fixed-fps 60 --script tests/interfaces.gd -- --test
XDG_DATA_HOME="$PWD/../uisave" godot --headless --fixed-fps 60 --script tests/unlocks.gd -- --test
godot --resolution 1280x720 --fixed-fps 60 -- --test --qa spawn garage style map free coast night
~~~

Два теста с отдельным XDG_DATA_HOME предназначены для Linux. Они записывают тестовый профиль и проверяют восстановление. Для замера на целевом ПК в PowerShell запустите команду ниже. Тест считает время по монотонным часам между кадрами. Фиксированный шаг задаёт только игровое время, частота рендеринга измеряется независимо. 32 кадра дают короткий контрольный замер.

~~~powershell
.\Ridgeway.exe --resolution 1280x720 --fixed-fps 60 -- --test --qa spawn bench
~~~

Три прохода по 17 453 отсчёта с шагом 1,5 м, эквивалент 324 км/ч. В каждом 15 детальных секторов после возврата, максимум 21, 1137 узлов, 81,35 МиБ статической памяти по счётчику Godot. Нет пропусков или дублирования текущего сектора. p99 вызова update_focus составлял 1,47–1,55 мс, худший отдельный вызов 45,32 мс при параллельном программном рендеринге. Это измерение одной функции. Частота кадров с аппаратным ускорением неизвестна.

Финальная проверка кольца после установки коллизий крупных деревьев дала 525,53 с, 321,32 км/ч, максимальное отклонение 0,56 м и 0 ошибок. В таблице ниже сохранён также исходный прогон до финальной доработки окружения.

## Driving checks

Godot 4.7.2-stable (official), Jolt Physics at 120 physics ticks per second. Empty level test strip, default assists and stock settings unless specified. Speed uses chassis velocity, not wheel rpm. Input is injected through the game InputMap.

VehicleBody3D prototype with four VehicleWheel3D nodes, Solis wheelbase, 1510 kg, fixed 2400 N per driven wheel, no gearbox. Measured 0–100 km/h in 5.76 s and 144.5 km/h after 10 s. This is a functional baseline, not an equal-power comparison. The game uses the custom four-ray body to expose contact patches, wet grip, brake lock, torque split and weight transfer independently.

Each car starts from rest on dry asphalt. Wide-open throttle for 55 simulated seconds is followed by full braking. Distance is measured from the first tick below 100 km/h until 1 km/h. The last two columns measure lateral excursion without steering and the number of airborne physics ticks during acceleration.

| Car | 0–100 s | Peak km/h | 100–1 m | Deviation m | Air ticks |
|---|---:|---:|---:|---:|---:|
| Solis | 2.77 | 349.7 | 28.8 | 0.000 | 0 |
| Vela | 6.35 | 237.4 | 38.6 | 0.000 | 0 |
| Oris | 8.18 | 205.5 | 41.0 | 0.000 | 0 |
| Brava | 5.39 | 283.7 | 38.6 | 0.000 | 0 |
| Kite | 4.39 | 264.9 | 33.2 | 0.000 | 0 |
| Lyra | 2.94 | 309.1 | 32.9 | 0.000 | 0 |
| Trek | 3.77 | 233.1 | 36.0 | 0.000 | 0 |
| Mesa | 4.58 | 231.8 | 41.0 | 0.000 | 0 |
| Titan | 5.74 | 197.9 | 42.7 | 0.000 | 0 |
| Mira | 7.77 | 181.2 | 43.3 | 0.000 | 0 |

Solis checks on the same physics fixture

- Constant 78% right input at 81.2 km/h average gave 1.28 g mean lateral acceleration, measured as speed times yaw rate in the last seven of ten seconds. Peak slip angle 4.7°.
- 270 km/h, one second of left input, one second right, three coasting. Peak slip angle 3.1°, peak body tilt 0.8°, final slip angle 0.0°.
- Injected 47 m/s forward and 7.7 m/s upward velocity. Peak height 3.01 m, first touchdown at 72.1 m. After four seconds, grounded true, up-axis dot 1.000.
- 0–100 km/h by surface in seconds. asphalt 2.77, wet 3.17, concrete 2.79, dirt 4.05, gravel 4.01, grass 5.17, sand 6.68.
- Automatic reverse 54.5 km/h after two seconds, manual upshift selected gear 2. A 0.45-second handbrake pull at 97 km/h produced a peak 60.1° slide.

## Scenic loop

A pure-pursuit test driver used throttle, steering and brake actions only. After the road spawn, no script moved the car or set its velocity. The Solis completed the 26,179.17 m main loop in 525.56 simulated seconds, peaking at 321.32 km/h. Maximum lateral deviation from the target line was 0.798 m. No airborne physics ticks or track departures were detected. This run included the road network, loaded vehicle model, streaming terrain and roadside scenery, with traffic and events absent.

Active near chunks went from 8 at initial load to 14 at finish, with a peak of 21. 367 were built and 353 retired, accounting for all 14 remaining near chunks. The engine's static memory monitor read 80.65 MiB at start and 81.81 MiB at finish. One lap with different residency counts cannot establish long-term memory stability. Jolt emitted one transient warning about the job queue limit during the accelerated loop. The headless test measures physics and streaming, and does not establish rendered FPS or hitch-free presentation.

## Repeat

Run from the project folder after importing the assets.

```sh
godot --headless --fixed-fps 120 --script tests/drive_test.gd
godot --headless --fixed-fps 120 --quit-after 1500 --script tests/drive_smoke.gd
godot --headless --fixed-fps 30 --script tests/drive_loop.gd
godot --fixed-fps 60 --resolution 1280x720 --script tests/drive_smoke.gd -- --pictures
```

The first command writes the straight-line and handling results to `user://drive_results.md`. The second exercises all ten imported models, wheel pivots, materials, customization, lights, dashboard needles and acceleration. The last command saves chase and cockpit images for every model, plus hood and bumper views for Solis.
