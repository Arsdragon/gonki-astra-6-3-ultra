# Vela Coast 2.0

| Feature | Status | Verification and boundaries |
|---|---|---|
| Direct free roam | WORKING | Fresh Godot startup and desktop exports |
| Nine routes, four regions, map | WORKING | Scripted timed loop, arrival in all regions and route checks |
| Garage and ten models | WORKING | Selected and accelerated all ten. Garage rendered |
| Suspension and handling | PARTIAL | Four actual wheel rays, spring forces, gear curves, steering, assist logic, lateral slip and ground recovery. Arcade contact solver with simplified drivetrain |
| Damage and repair | PARTIAL | Impact reduces performance. No deformable parts |
| Camera modes | WORKING | Chase, hood, cockpit and bumper. Decorative cockpit instruments |
| Civilian traffic | PARTIAL | Pooled following, turns, yielding, limited passing, impact and reset. No full rigid-body traffic or exhaustive intersection test |
| Navigation | WORKING | Nine A* routes, map overlay, directional chevrons, rerouting to a selected destination |
| Speed traps, speed zone and checkpoint events | WORKING | Automated records for both traps, speed zone, sprint, Cup, Grand Loop and three extra stages |
| Opponents | PARTIAL | Three visible spline drivers with corner speed and lane logic, local contact response and finishing order in Valle Cup. No AI on time trials |
| Drift and jump | WORKING | Both zones completed, independent positive handbrake score, ramp launch and landing recorded |
| Credits, records, collectibles | PARTIAL | A compass collected, score and records persisted. Credits are points only. No hidden vehicle unlocks |
| Free-roam rewind | WORKING | Input test moved the car back 36.35 m. Traffic snapshots, no reversal of rewards |
| Garage customization | WORKING | Paint, finish, rims, upgrades and reduced tuning set. Tuning survived car switch and save round trip |
| Climate and time | WORKING | Clear, cloud, fog, storm and rain presets. Inspected clear and wet night. No seasonal progression |
| Sounds | PARTIAL | Generated PCM engine, air intake, shifts, wind, impacts, horn and road. Dummy audio used, no listening test |
| Photo tools | PARTIAL | Inspected lens effect and tested pause. No physical camera lens simulation |
| Controller | PARTIAL | Mapped main actions and menus. No connected gamepad test |
| Graphics and streaming | PARTIAL | Near tiles synchronous, outer tiles on workers, bounded cache. Tested a CPU renderer only |
| Export | WORKING | Linux native and Windows executable under Wine. No physical Windows GPU measurement |
| Online, campaign, paid upgrades, wildlife AI | NOT IMPLEMENTED | Local free roam. Seabirds are decorative |

## 2.1 – Vehicle damage
Player cars use four impact zones, runtime vertex displacement, detachable Blender parts, wheel loss, smoke and engine failure. Cosmetic debris bounces against local terrain for six seconds. The driving collision footprint stays unchanged. Traffic and race rivals trigger player damage but keep their original models. F6 restores factory geometry. Rewind restores zone state without simulating airborne debris in reverse. See tools/crashtest.gd.

## 2.2 – Hillside handling
The player vehicle fits pitch and roll to wheel contacts, checks ground clearance at the axles and overhangs, and samples the same diagonal used by the visible terrain. Lateral sliding is independent of drive torque and recorded in rewind. Rain reduces hillside grip. The approach check blocks steeper faces and handles airborne impacts. Large canyon rocks and tunnel-side boulders have approximate solid bounds. This remains an arcade solver with no rigid-body rollovers. Regression script: tools/hilltest.gd.

## 2.3 – Takeoff and landing
The car retains velocity over natural crests, road drops and the jump ramp. Vertical motion uses constant gravity (9.81 m/s²). Ground support only pushes upward. Flight disables steering and tyre forces, extends the wheels and measures horizontal distance. Relative landing speed compresses the springs and can damage the car. Pitch follows flight direction with damping. There is no free rigid-body rotation. Press J in free drive to line up for the ramp. See tools/flighttest.gd.
