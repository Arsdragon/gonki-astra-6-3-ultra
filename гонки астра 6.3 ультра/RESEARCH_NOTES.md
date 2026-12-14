# Ridgeway — ориентиры для разработки

13 декабря 2026 г. Материалы изучены через HTTP. Это перечень проектных решений. Статус реализации каждого пункта указан отдельно в FEATURE_MATRIX.md. Все трассы, названия, модели, звуки и графика для игры создаются заново.

## Как устроен референс Forza Horizon 5

| Приём и источник | Выбор | Применение и причина |
| --- | --- | --- |
| В свободной поездке сменяются 11 биомов, включая каньоны, фермы и разные берега [1, 2] | ADAPT | Четыре контрастных района в пределах 4 × 4 км помогают ориентироваться по силуэтам и растительности. |
| Пустынные прямые, извилистые дороги, срезки по пересечённой местности [2, 4] | ADOPT | Общая сеть с кольцом, серпантином и грунтовыми ответвлениями позволяет пробовать разные машины в одной поездке. |
| Местный климат, еженедельные сезоны, пыльные и тропические бури, меняющиеся пути [1, 2] | ADAPT | Пять переключаемых погодных состояний. Дождь влияет на сцепление, туман ограничивает дальность видимости. Так условия можно повторить при тестах. |
| Закат над морем, ночные заезды, смена времени суток [2, 4, 6] | ADOPT | Связать положение солнца, цвет неба, освещение дорог и фары с одними часами. |
| Дорожные, грунтовые и внедорожные гонки с контрольными точками, спринты и круги [3, 4] | ADAPT | Заезды на время встроить в доступные дороги. Покрытие меняет ценность разных настроек шин и подвески. |
| Фестивальные площадки открывают дисциплины, на карте есть коллекционные объекты [3, 4] | ADAPT | Оставить яркие указатели, места для фото и узнаваемые ориентиры. Доступ к дорогам открыт со старта. |
| Камера мгновенной скорости, средняя скорость между воротами, очки заноса и дальность полёта [4, 5] | ADOPT | Оценивать разные навыки, у каждого задания хранить свой лучший результат и единицы измерения. |
| Большой парк от внедорожников до суперкаров, классы производительности, окраска, улучшения и настройка [1, 2, 7, 8] | ADAPT | Десять вымышленных машин. Привод, масса, тяга и шасси различают поведение. Настройки должны отражаться на движении и сводке параметров. |
| Гражданские машины в свободной езде и уличных гонках [4, 9] | ADOPT | Трафик использует полосы общей дороги, учитывает помехи, плотность можно менять для заездов. |
| Чайки на берегу, местная фауна, природные звуки и эхо каньона [2] | ADAPT | Выделять регионы растительностью и звуковым фоном. Симуляция животных имеет низкий приоритет для дорожной игры. |
| Мини-карта, маршрут к отмеченной точке, рекомендуемая траектория, настройки интерфейса [9, 10, 11] | ADAPT | Держать центр экрана свободным. Выделять положение, направление, следующую цель, текущую скорость и передачу. Разделять навигационную линию и помощь при торможении. |
| Настройки сложности, рулевая помощь, контроль тяги, выбор передачи, линия прохождения [4, 8, 9, 10] | ADAPT | Раздельные переключатели ABS, контроля тяги, стабилизации, руления и коробки позволяют учиться дрифту. Линия торможения дополнительна. |
| В фоторежиме время останавливается, можно менять освещение и погоду [6, 12] | ADAPT | Отдельное управление камерой и полем зрения, снятие кадра без HUD позволяют показать кузов и ландшафт. |
| Кампания, сетевые испытания, редактор режимов, еженедельные награды [1, 3, 4] | SKIP | Задача предусматривает сразу доступную локальную игру без сценария и сети. |

## Очерёдность

1. Запуск, экспорт машины из Blender, управляемость, камера и стабильный контакт с дорогой на высокой скорости.
2. Единая сеть и потоковая загрузка, первая трасса, приборы, консоль, гараж и гражданский трафик.
3. Четыре региона, длинное кольцо, десять машин с собственным звуком и характеристиками, погода, освещение и окружение.
4. Измерители скорости, заносы, прыжки, гонки, настройка авто, фото, карта, навигация и сохранения.
5. Визуальный контроль, тесты физики и производительности, проверка сборки для Windows.

## Технические решения для Godot

Локально проверены `godot --help` и `godot --headless --dump-extension-api-with-docs` на **4.7.2.stable.official.ed1daf0bf**. Имена классов, методов и свойств ниже сверены с выгрузкой установленного движка. Класс в API ещё не гарантирует, что все его эффекты поддерживает видеодрайвер.

- **ADAPT.** Встроенные [VehicleBody3D](https://docs.godotengine.org/en/4.7/classes/class_vehiclebody3d.html) и [VehicleWheel3D](https://docs.godotengine.org/en/4.7/classes/class_vehiclewheel3d.html) используют лучи. Система удобна для базовой пробы, но документация отмечает ограничения модели. У кузова направление MODEL_FRONT (+Z), у игровых моделей принято −Z. При сравнении учитывать знак.
- **ADOPT.** [Jolt](https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html) встроен. [RigidBody3D](https://docs.godotengine.org/en/4.7/classes/class_rigidbody3d.html) поддерживает `_integrate_forces` и `apply_force` со смещением точки в мировых осях относительно центра узла. [intersect_ray](https://docs.godotengine.org/en/4.7/classes/class_physicsdirectspacestate3d.html) принимает PhysicsRayQueryParameters3D. Исключать собственный RID, при пустом результате не давать шине силу сцепления.
- **ADOPT.** Дороги можно собирать через [ArrayMesh.add_surface_from_arrays](https://docs.godotengine.org/en/4.7/classes/class_arraymesh.html). [SurfaceTool](https://docs.godotengine.org/en/4.7/classes/class_surfacetool.html) позволяет вычислить нормали перед commit. Для [HeightMapShape3D](https://docs.godotengine.org/en/4.7/classes/class_heightmapshape3d.html) размеры задаются до map_data, длина массива равна ширине, умноженной на глубину. Мост над дорогой требует отдельного коллайдера.
- **ADOPT.** [WorkerThreadPool](https://docs.godotengine.org/en/4.7/classes/class_workerthreadpool.html) предоставляет add_task, is_task_completed, wait_for_task_completion. Считать массивы в фоне, подключать готовые фрагменты на главном потоке, завершать каждую задачу вызовом wait.
- **ADAPT.** Группировать [MultiMeshInstance3D](https://docs.godotengine.org/en/4.7/classes/class_multimeshinstance3d.html) по участкам. [Дальность показа](https://docs.godotengine.org/en/4.7/tutorials/3d/visibility_ranges.html) задаётся visibility_range_end с запасом для переключения. [Окклюзия](https://docs.godotengine.org/en/4.7/tutorials/3d/occlusion_culling.html) полезнее за плотными преградами, на открытой равнине проверять её стоимость.
- **ADAPT.** [WorldEnvironment](https://docs.godotengine.org/en/4.7/classes/class_worldenvironment.html) хранит [Environment](https://docs.godotengine.org/en/4.7/classes/class_environment.html) со свойствами sky, glow_enabled, ssao_enabled, ssil_enabled, volumetric_fog_enabled и sdfgi_enabled. Дорогие эффекты Forward+ требуют замеров. Для брызг или пыли [GPUParticles3D](https://docs.godotengine.org/en/4.7/classes/class_gpuparticles3d.html) принимает процессный материал.
- **ADAPT.** [AudioStreamGenerator](https://docs.godotengine.org/en/4.7/classes/class_audiostreamgenerator.html) поддерживает синтез, [AudioStreamPolyphonic](https://docs.godotengine.org/en/4.7/classes/class_audiostreampolyphonic.html) совмещает несколько голосов. Генерируемые заранее петли позволяют менять высоту тона по оборотам с меньшими затратами. [InputMap](https://docs.godotengine.org/en/4.7/classes/class_inputmap.html) связывает клавиши и геймпад с одним действием.
- **ADOPT.** При [импорте glTF](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html) проверять оси и автоматические LOD. [Суффиксы](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html) `-colonly` и `-convcolonly` генерируют формы. Для подвижных машин предпочтительна простая программная форма. В [CLI](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html) связка `--headless --import` обрабатывает ресурсы, `--check-only --script` проверяет синтаксис, `--quit-after N` ограничивает число итераций. Снимки требуют графического драйвера.

## Источники по игровым механикам

1. [Xbox — общая структура, климат и редактор](https://www.xbox.com/en-US/games/forza-horizon-5)
2. [Xbox Wire — биомы, сезоны, дорожная сеть, звуки и животные](https://news.xbox.com/en-us/2021/07/26/exploring-the-biomes-and-seasons-of-forza-horizon-5/)
3. [Forza Support — дисциплины и фестивальные площадки](https://support.forza.net/hc/en-us/articles/4410404129811-Forza-Horizon-5-gameplay-FAQ)
4. [TrueAchievements — управление и правила активностей](https://www.trueachievements.com/game/Forza-Horizon-5/walkthrough/2)
5. [Forza Support — виды дорожных трюков](https://support.forza.net/hc/en-us/articles/15244238715283-FH5-Release-Notes-March-28th-2023)
6. [Forza Support — обновление фоторежима](https://support.forza.net/hc/en-us/articles/16788092475539-FH5-Release-Notes-May-23rd-2023)
7. [QuickTune — настройка по типам трасс и погоде](https://forzaquicktune.com/tuning-guide/fh5/)
8. [Forza Support — рулевое управление и шасси](https://support.forza.net/hc/en-us/articles/4409761195923-FH5-Wheel-Setup-and-Tuning)
9. [Forza Support — поведение трафика, точек маршрута и ассистентов](https://support.forza.net/hc/en-us/articles/4418548807699-FH5-Fixed-Issues)
10. [Forza Support — видимость подсказок и настройки доступности](https://support.forza.net/hc/en-us/articles/4409280058259-Forza-Horizon-5-Accessibility-Support)
11. [Xbox Wire — настройки интерфейса и сложности](https://news.xbox.com/en-us/2021/11/04/gaming-for-everyone-the-accessibility-features-of-forza-horizon-5/)
12. [Forza Support — часы в фоторежиме и гражданское движение](https://support.forza.net/hc/en-us/articles/4494846412819-FH5-Release-Notes-March-1st-2022)
