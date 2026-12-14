Plan: Blender shell and running gear, procedural road and driving, linked regions, traffic, garage, events, tests and export. MCP for Blender / execute_blender_code at localhost:9882 verified /workspace/work/Vela/Opus55ForzaUltracodeEffort.blend. Original three-object scene saved in ../backup.

# Vela Coast
Open project.godot in Godot 4.7.2 or run godot --headless --import then godot --path . from this directory. Read HOW_TO_PLAY.txt for controls. The runtime uses the GLBs only. The master .blend is an editable source in the root, excluded from import. The target Windows checkout did not exist here. This project started empty under Debian 13.

## Reproduction
Godot 4.7.2 stable ed1daf0bf, Blender 4.3.2, Python 3.12, locally installed blender-mcp 2.0.0 and mcp-for-blender 2.5.2. The isolated environment and executable templates live outside this source archive.
The add-on was retrieved from https://github.com/ahujasid/blender-mcp/blob/main/addon.py. Start a trusted Blender instance with the included master and the add-on listening only on localhost port 9882. For the automated setup, put addon.py one directory above the project and run blender --factory-startup Opus55ForzaUltracodeEffort.blend -P tools/boot.py with a display. Use a dedicated virtual environment containing mcp-for-blender. With a backup, invoke python tools/mcp_call.py tools/models.py tools/props.py tools/kit.py tools/coast.py tools/landmarks.py from that environment. The script verifies the absolute master path before sending code. These scripts regenerate named collections and overwrite exports. Do not use them in unrelated scenes. Reimport in Godot. No network is needed to play.

tools/map.py requires numpy and scipy. It bakes splines sampled around 4 m apart and a pair of 1025-square float grids. tools/specs.py regenerates handling data. tools/build.sh uses Windows and Linux x86_64 release templates from the official 4.7.2 export bundle extracted to the parent folder as windows_release_x86_64.exe and linux_release.x86_64. Windows users may change custom release paths in export_presets.cfg or use the editor's installed matching templates.
Run the scripted checks with an isolated XDG_DATA_HOME to protect player saves. Use godot --headless -s tools/verify.gd -- qa. For render QA use godot --audio-driver Dummy -s tools/gallery.gd -- gallery or tools/perf.gd with --resolution 1920x1080. The QA image paths target /workspace/work on the test host.

## Architecture and decisions
The 4096 m square contains nine connected splines. The coastal loop measures roughly 20.3 km of the 41.7 km network. Coordinates and samples live in data/roads.json. A spatial hash indexes routes, AStar3D joins neighboring splines, and a height map plus an independent static road mesh support wheel queries. The camera follows height and nearby large props. Terrain tiles of 256 m each are created around the player. Neighbor tiles are always available synchronously. WorkerThreadPool prepares the outer rings. The main thread installs finished surfaces and releases tiles beyond the cache. Headless QA builds tiles synchronously for deterministic coverage. The two-lap streaming harness measured 42 retained tiles, 1821 scene nodes and 81.15 MiB of static memory at both lap boundaries. Its worst synchronous request took 103.8 ms. This is a stress test, not rendered-lap timing.

Drive.gd uses a kinematic arcade solver with four vertical ray queries. Suspension.gd integrates each spring and damper, uses lateral load transfer and body heave, and adjusts grip using vertical load. Drivetrain configuration selects driven wheels, front or rear axle loading and lateral behavior. A swept rigid chassis is not used. Vertical movement follows the wheel support surface and launch geometry. Damage is a scalar power penalty. Assist names are abs, tcs, stm, auto and steer. Tuning is per car in a variant save array with migration from the original four values. The original ten vehicles remain available. Decorative mirrors and dashboards do not simulate the instruments.

Physics lab results are in qa/physics.txt. Two separate 1320 kg test bodies on a straight with nominal 2350 N per wheel reached 161.8 km/h with VehicleBody3D and 162.0 with a custom four-ray RigidBody3D after ten seconds. Both remained upright in that short test. The production arcade controller uses a different force curve and reached 223.5 km/h in the same elapsed time. The comparison is a reference, not an equal-power ranking. The decision to retain the arcade solver is based on verified loop completion and controlled landings. Its 40-second flat-road peak was 345.1 km/h in Flux. The pad metric estimates lateral acceleration from yaw rate times speed. Synthetic road tests wrap the straight at 1.3 km. See qa/drive.txt for 0–100 and braking measurements on the coastal start.

Traffic uses up to 22 local cars. Distant cars update less often. Lane prediction, intersection yielding, limited passing and impact response share the road graph. Valle Cup temporarily replaces traffic with three kinematic opponents. Events load data/events.json. Each entry defines road index, start sample, display title and length in samples. A negative length denotes the entire loop. Farm Run offsets intermediate checkpoints into the fields. Journey.gd handles routing, collectibles and bounded player and traffic history. Rewind does not undo score, time of day or collection state. Saves include records, time, weather, garage builds, settings and car state. Dynamic traffic is regenerated.

## QA commands
Run from this directory. Use an isolated data directory, particularly for tests that explicitly enable saving.

    godot --headless --import
    godot --headless --quit-after 8 -- clean
    XDG_DATA_HOME=/tmp/vela-qa godot --headless -s tools/extended.gd -- qa
    XDG_DATA_HOME=/tmp/vela-qa godot --headless -s tools/verify.gd -- qa
    godot --headless -s tools/trails.gd -- qa
    godot --headless --fixed-fps 120 -s tools/physics_lab.gd -- qa
    godot --headless -s tools/stream_check.gd -- qa
    godot --audio-driver Dummy --resolution 1280x720 -s tools/perf.gd -- perf

The last command requires a display. For a rendered still define VELA_QA_DIR as an existing writable folder and launch with -- shot cup or -- shot garage 6. The game's default start does not depend on any development directories. Tests skip rendering-only labels and audio on headless runs.
