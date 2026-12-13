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
