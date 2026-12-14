# Исследование и границы LINEFALL

Проверено по сети 13 декабря 2026 года. Цель — собственная игра про поездки по сельским дорогам. Референс Forza Horizon 5 использован для разбора механик. Карта, графика, формы кузовов, тексты, интерфейс и звук создаются заново.

| Наблюдение и источник | Решение | Приоритет и смысл для нашей игры |
|---|---|---|
| Свободный мир соединяет побережье, гору, каньоны и сельскую местность [1–3] | ADAPT | P0. Четыре региона на 4 × 4 км. Смена растительности, уклона и дорожного покрытия подсказывает темп. |
| Шоссе, грунт и бездорожье используются как сцена гонок и исследования [1, 4, 9] | ADOPT | P0. Проходимая сеть с кольцом длиннее 20 км, срезками, перекрёстками и вертикальными развязками. |
| Большой гараж, классы и настройка силовой передачи, подвески, резины и торможения [2, 5] | ADAPT | P0. Ровно десять собственных кузовов. Мощность, передаточные отношения, привод и сцепление проверяются на полигоне. |
| Помощники выбираются в меню, есть подсказки траектории и повтор попытки [6, 7] | ADOPT | P0. Отдельные переключатели ABS, TCS, стабилизации, руления и коробки. Доступ из консоли и панели. |
| На дорогах встречаются гражданские машины. Визуальное появление транспорта на большой скорости заметно [4] | ADAPT | P0. Повторное использование машин, ограничение по дальности и приоритетам, торможение и реакция на аварию. |
| Дождь, сезонные бури, локальные явления в разных биомах, изменение времени суток [2, 3, 8] | ADAPT | P1. Пять погодных пресетов, освещение, дымка, видимость, сцепление и мокрый асфальт. Календарь сервиса не нужен. |
| Животные, растительность и природные звуки помогают различать места [4] | ADAPT | P1. Местные наборы деревьев, птицы и синтезированные фоны, разные шумы покрытия и салона. |
| На карте видны испытания, ориентиры, подсказки пути, минимальная навигация в движении [6, 7] | ADOPT | P1. Контрастные метки, мини-карта, полноэкранный атлас, маршрут до точки. |
| Дорожные события, длинные прыжки, поиск предметов и мест съёмки [1, 8, 9] | ADAPT | P1. Ворота скорости, среднее по сектору, дрифт, прыжки, гонки и кольцо на время. Личные рекорды хранятся локально. |
| Фоторежим с выбором погоды, времени и положением камеры [8] | ADOPT | P2. Остановка симуляции, свободная камера, фокусное расстояние, резкость и чистый кадр. |
| Фестиваль, площадки и стилизация точек интереса [1, 3] | ADAPT | P2. Свой язык сигналов, цвет, павильоны и знаки, мгновенный старт в машине. |
| Сетевые плейлисты, лицензированные машины, кампании, конструктор событий, музыка и магазин [1, 2] | SKIP | Локальная игра без сюжета, сервисов и заимствованных материалов. |

Дополнение заказчика с наивысшим приоритетом — прогрессирующее разрушение от места удара до остановки разбитого автомобиля, с восстановлением по команде. Это самостоятельная игровая система.

## Прочитанные источники

1. https://news.xbox.com/en-us/2021/11/09/forza-horizon-5-available-now/
2. https://www.xbox.com/en-US/games/forza-horizon-5
3. https://www.windowscentral.com/forza-horizon-5-map
4. https://www.windowscentral.com/forza-horizon-5
5. https://www.windowscentral.com/forza-horizon-5-tuning-guide
6. https://www.familygamingdatabase.com/accessibility/Forza+Horizon+5
7. https://caniplaythat.com/2021/11/04/forza-horizon-5-accessibility-review/
8. https://forza.net/news/forza-horizon-5-explore-the-horizon
9. https://www.trueachievements.com/game/Forza-Horizon-5/achievements

## Godot 4.7

* [VehicleBody3D](https://docs.godotengine.org/en/4.7/classes/class_vehiclebody3d.html) использует лучи и условно положительную ось Z. Документация предупреждает об ограничениях. Сравниваем на площадке с [RigidBody3D](https://docs.godotengine.org/en/4.7/classes/class_rigidbody3d.html), четырьмя запросами [intersect_ray](https://docs.godotengine.org/en/4.7/classes/class_physicsdirectspacestate3d.html) и собственной моделью сцепления. [Jolt](https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html) встроен в движок, частота выбрана 100 Гц.
* [ArrayMesh](https://docs.godotengine.org/en/4.7/classes/class_arraymesh.html) принимает готовые массивы геометрии, [SurfaceTool](https://docs.godotengine.org/en/4.7/classes/class_surfacetool.html) удобен при построении вершин. Для уклонов проверяем [HeightMapShape3D](https://docs.godotengine.org/en/4.7/classes/class_heightmapshape3d.html). При генерации в [WorkerThreadPool](https://docs.godotengine.org/en/4.7/classes/class_workerthreadpool.html) забираем завершённые задачи и подключаем узлы на главном потоке.
* [MultiMeshInstance3D](https://docs.godotengine.org/en/4.7/classes/class_multimeshinstance3d.html) группирует повторы. [Дальности](https://docs.godotengine.org/en/4.7/tutorials/3d/visibility_ranges.html) полезны на открытой дороге. [Окклюзия](https://docs.godotengine.org/en/4.7/tutorials/3d/occlusion_culling.html) окупается за крупными преградами, мелкую траву не делаем окклюдером.
* [Настройки среды](https://docs.godotengine.org/en/4.7/classes/class_environment.html) различаются по рендерерам. Объёмный туман и SDFGI зависят от Forward+, для совместимости нужны обычный туман и освещение от неба. [Частицы](https://docs.godotengine.org/en/4.7/classes/class_gpuparticles3d.html) ограничиваем по числу и области.
* [AudioStreamGenerator](https://docs.godotengine.org/en/4.7/classes/class_audiostreamgenerator.html) требует своевременного пополнения буфера. [AudioStreamPolyphonic](https://docs.godotengine.org/en/4.7/classes/class_audiostreampolyphonic.html) даёт несколько голосов. Для процессора выгодны заранее синтезированные петли, параметры которых меняются каждый кадр.
* [InputMap](https://docs.godotengine.org/en/4.7/classes/class_inputmap.html) объединяет устройства одним действием. [Суффиксы импорта](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html) позволяют готовить формы столкновений. Для машин применим простые формы в коде с отдельными осями колёс. [Параметры импорта](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html) и [CLI](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html) сверены с установленной веткой. Проверка ресурсов и физики без окна дополняется съёмкой через настоящий рендерер.
