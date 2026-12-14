Setup complete. Next car, road, driving. See DEVELOPMENT.md.
Ten cars exported through MCP. All 20 front and rear views checked in Godot. Next terrain, handling, traffic.
World and driver launched, first viewport checked. Next traffic, HUD, tests. Linux llvmpipe.
Ten vehicles, event scoring, menu selection, saved profiles and the traffic-free loop test exercised. Added A* route, inspected 1080p. Next final pack verification, docs, distribution.

Release verification complete
- First Windows export lost default packed arrays. Detected by rerunning the actual release, then fixed in all ten .tres files. Numeric checks now reject missing acceleration.
- Rebuilt Windows ZIP, extracted and compared PCK. Wine 10 EXE ran the verify, loop and graphics tests from the extracted directory. See validation. Fresh editor import in an empty copy returned READY with no script errors. Blender and Godot processes have exited.
- Further work would prioritize real GPU and controller measurements, traffic at complex intersections, then finer contact and suspension. No claimed native Windows performance.

Racing update
- Added the G menu with five circuits and sprints, three levels, grid, rivals, gates, laps, pause, finish and best scores.
- Tested the extracted Windows archive under Wine, checked the gameplay views, reran the existing car checks and verified old free drive activities. Numeric logs in validation/racing-*.txt.

### Обновление повреждений
Обновлены десять моделей в Blender и экспорт GLB. В свободной езде и гонках появились накапливаемые повреждения, деформация, отрыв деталей, дым, искры и остановка разбитой машины. Проверены пять трасс, возврат на дорогу, ремонт и перезапуск заезда.
