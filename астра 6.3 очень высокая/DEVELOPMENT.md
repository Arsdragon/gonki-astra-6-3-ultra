# SOLARA • Grand Tour

Godot 4.7.2 ed1daf0bf, Blender 4.3.2, Debian 13 build environment, Windows x86-64 target. Fresh project because only the specification was attached. No drive W: was mounted.

Verified MCP before editing. BlenderMCP (blender-mcp 1.5.6, MCP 1.30.0), localhost:9882, get_scene_info then execute_blender_code read-only path check, zero objects. Master /workspace/work/Solara/Opus55ForzaUltracodeEffort.blend. Initial copy stored in the run directory. No other instance used.

Plan in order of dependency
1. Parametric coachwork, pivot validation and dynamics on a test track.
2. Bake a seeded road graph, surface and elevation fields. Stream the visual chunks separately.
3. Cockpit, garage, ambient traffic, environments, events, navigation and persistence.
4. Exercise repeatable controls and performance tests, inspect rendered frames and validate the Windows pack.

## Working copy and export

Open project.godot with the standard Godot 4.7.2 editor. The master is excluded from runtime imports. All GLBs, text resources, terrain fields and fonts are included. No Blender process is needed to play or export. A full key reference in Russian is in HOW_TO_PLAY.txt.

From this directory, with the matching official export templates installed, run the following.

```sh
godot --headless --import
godot --path .
godot --headless --fixed-fps 60 -- --qa
godot --headless --fixed-fps 60 -- --qa --reload
godot --headless -s tools/builtin.gd
godot --headless -s tools/dyno.gd
godot --headless -s tools/lap.gd
godot --headless -s tools/stream.gd
godot --headless -s tools/passing.gd
godot --resolution 1280x720 --audio-driver Dummy -- --bench 24 --lite
mkdir -p ../win
godot --headless --export-release Windows ../win/Solara.exe
```

For PowerShell, run tools/rebuild.ps1 -Godot with the full path to the console executable. The optional -Rebake flag regenerates the world and game data. For a complete distributable, put the Godot and Open Sans license files in ../win/Licenses and run python tools/package.py with the output folder as its argument. The official Godot template archive SHA-256 was f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011.

## Reproducing the content

Build dependencies for Python 3.12 are pinned in tools/requirements.txt. Normal game development uses the supplied assets. For a complete art rebuild on a copy of the project, run the following from its root using an isolated environment. The add-on is fetched unmodified from https://github.com/ahujasid/blender-mcp at commit 6a5959f7374ce46f51b3664ea80444d038529248. Its SHA-256 is checked before use. It is loaded only into the dedicated Blender process. Use a fresh directory with no other service bound to localhost port 9882. The bridge allows local Python execution inside Blender, so keep it closed outside authoring sessions.

```sh
python -m pip install -r tools/requirements.txt
python tools/prepare_mcp.py
blender --factory-startup Opus55ForzaUltracodeEffort.blend --python tools/connect.py
```

In the same virtual environment from a second shell, check the reported absolute path first. The MCP client verifies the path again before every task and stores the first backup under the recorded run. The tool uses the real BlenderMCP server over stdio, with BLENDER_HOST=localhost, BLENDER_PORT=9882, DISABLE_TELEMETRY=1.

```sh
python tools/mcp_run.py
python tools/mcp_run.py "=batch=[0,1,2,3,4];exec(open('tools/cars.py').read())" "=batch=[5,6,7,8,9];exec(open('tools/cars.py').read())"
python tools/mcp_run.py "=section=(0,22);exec(open('tools/kit.py').read())" "=section=(22,44);exec(open('tools/kit.py').read())" tools/rims.py
python tools/island.py
python tools/dress.py
python tools/events.py
godot --headless --import
```

The first empty .blend was initialized locally with Blender factory settings and an empty scene. Generation after that initialization used the verified MCP bridge. Car coordinates are X across, +Y forward, Z up, metres. GLB converts to −Z forward and Y up. Objects are offset on the master sheet after their local export. Procedural box projections supply UVs. Paint, glass, emissive markers and wheel finishes are separate materials. The world kit uses vertex colours. LOD creation is enabled by the GLB importer.

## Architecture

- code/main.gd runs input, modal state, save rotation, photo capture and rewind. keys.gd supplies physical keys and controller mappings. ui.gd draws the 1600×900 logical layout inside a CanvasLayer. See HOW_TO_PLAY.txt for controls.
- The 2049² height field and nearest-link lookup remain resident. island.py resamples 29 cubic spline links at approximately four metres. AStar3D runs on 11,672 points including endpoint and junction copies. The first nine links form the 20.78 km loop. Whole network length is 46.57 km. The height grid spans ±2048 m. Roads stay within ±1950 m.
- The east is the harbour and bridge. The northern road passes a 312 m tunnel in the mountains. The west has farms and woods. The southern plateau has cactus, mesas and wind turbines. The river crosses the central valley.
- world.gd stages packed arrays on WorkerThreadPool. A low-resolution landscape covers the island while sectors are queued. Near tiles cover 256 m each. Regional MultiMesh groups, distance limits, a local light pool and short shadows limit per-frame work. props are batched per cell. A separate CPU grid handles obstacle contacts.
- The custom RigidBody3D uses a 100 Hz Jolt world for nearby vehicle collisions. Each wheel tests a vertical ray against the analytic deck or interpolated height field. Four hits drive a damped heave and tilt model. The tire model resolves longitudinal power, lateral speed, slip, transfer, braking, steering, gear changes and lift-off. No dependency on streamed triangles. Static props use simple collision radii and the road barrier uses lateral offsets. Recovery uprights the body. The car footprint is oriented along the chassis for obstacle contact.
- In 1.1, code/damage.gd stores six local crush values and aggregate wear per car, including rewind and save snapshots. Every new hit rebuilds displaced vertices and face normals from the unmodified GLB and updates part visibility. Surface overrides preserve custom paint and rims. Front and rear impacts fold end sections and skew the hubs. Side strikes buckle sills and tilt wheels. Grip, power and steering respond to the damage. At zero health engine torque cuts out and the player can rewind or reset.
- code/crash_fx.gd sends detached meshes, glass chips and sparks into a bounded world-space simulation. They bounce against the continuous road height and expire. They are cosmetic and cannot strike other cars. Large visible dents are procedural, with no soft-body solver. The rigid collision box remains at nominal dimensions. Civil traffic keeps its simpler collision response.
- Reproduce the wreck camera with `godot --fixed-fps 60 -- --preview desert 16.3 0 0 --car 6 --impact 54 1 .32 --settle`. Numbers after --impact specify impact speed in m/s and forward and right components of the contact vector. Omit --settle for flying debris. Run `--qa` followed by `--qa --reload` for automated impact, rewind and per-car save checks.
- The built-in VehicleBody3D trial used four wheels, a 1440 kg chassis and a fixed 3900 N engine command. Speed at physics ticks 400 / 800 / 1000 / 1200 was 100.4 / 195.8 / 221.8 / 208.2 km/h. Steering began after tick 900. The separate solver was selected for tunable axle losses, explicit surface pairing and consistent high-speed contact.
- traffic.gd handles 32 pooled slots. Local vehicles use collision-enabled rigid bodies controlled toward their lanes. Remote bodies are frozen and advanced at a reduced update rate. Vehicles check headways, player position, bends, right-of-way and the opposing lane. A collision stops normal following for four seconds before retirement. Visible simulation is local. Ambient life and parked cars are scenery.
- day.gd drives the procedural sky, five presets, wetness, precipitation, regional dust or snow, shadows, local headlights and six street lamps. mixer.gd synthesizes PCM loops and one-shots at 22,050 Hz. Snapshot files use user://tour.dat with a backup and a separate test slot. Dynamic traffic is regenerated.
- events.gd owns 24 entries in data/events.tres. Events begin on approach to the marker in travel direction. After the initial checkpoint, only the next gate is raised. Settings and upgrades are defined in options.tres, with per-car data in 0–9.tres. A road or rally rival is an interpolated non-contact pace car. The 10.4 s rewind restores the player only and invalidates the current event.

## Reproducible numbers

Flat-track simulation for 70 s, default parts and assists. Speeds are measured using the chassis integrator, independent of rendering. Time to 100 uses a full-throttle run, braking starts from exactly 100 km/h and finishes below 1.5 km/h. Circle g is a model estimate at 15 m/s after 2.5 seconds of steering. Landing time follows a 7 m/s upward impulse. Straight offset is the residual X displacement. Asphalt and dirt use their own traction coefficients.

| Car | 0–100 s | top km/h | 100–0 m | circle g | landing s | dirt 0–100 s | post-run lateral m |
|---|---|---|---|---|---|---|---|
| Brio | 5.32 | 185.0 | 30.0 | 1.0 | 1.13 | 7.16 | 0.0 |
| Linea | 5.0 | 201.0 | 29.5 | 1.02 | 1.13 | 6.79 | 0.0 |
| Mamba | 3.39 | 252.0 | 30.7 | 0.98 | 1.13 | 5.23 | 0.0 |
| Vela | 2.85 | 255.0 | 25.6 | 1.18 | 1.12 | 3.93 | 0.0 |
| Sirocco | 2.73 | 287.0 | 25.2 | 1.2 | 1.12 | 4.12 | 0.0 |
| Astra | 2.1 | 326.0 | 22.7 | 1.33 | 1.12 | 3.09 | 0.0 |
| Roca | 2.97 | 227.0 | 27.6 | 1.09 | 1.13 | 3.38 | 0.0 |
| Sierra | 4.48 | 186.0 | 31.7 | 0.94 | 1.13 | 5.46 | 0.0 |
| Bison | 4.51 | 202.0 | 32.5 | 0.92 | 1.13 | 5.52 | 0.0 |
| Luna | 6.62 | 152.0 | 34.6 | 0.86 | 1.13 | 10.51 | 0.0 |

The independent AI driver completed the full circuit with the Astra in 392.74 simulation seconds. Peak speed was 307.29 km/h. No recoveries, jumps in world position above 2.4 m per tick or off-road samples occurred. The maximum 3D error to the nearest four-metre lane sample was 2.23 m. The height test includes the purpose-made ramp, hence the 1.89 m maximum deck discrepancy there. This lap disables traffic and rendering. The integration suite drives each car for 1.62 seconds with real Input actions in the running game. It then separately steps scoring paths to validate records without claiming full-length race times.

Two independent high-speed streaming loops at 92 m/s on the same manager recorded 37 maximum active tiles, zero missing central tiles, at most nine pending tasks, 28 nodes and exactly 88,963,106 static bytes at both crossings. This is CPU-side staging in headless mode. Full GPU memory behaviour is unknown. The 99th percentile main-thread schedule and publication time was 0.346 and 0.302 ms, worst calls 12.887 and 8.903 ms.

## Rendering, assumptions and limitations

No physical GPU was available. The short Linux Vulkan Forward+ 1280×720 llvmpipe run before low preset optimisation averaged 571.22 ms (1.75 FPS) including one 2.55 s warm-up spike in 12 intervals. A separate 24-interval 1280×720 low run averaged 167.17 ms (5.98 FPS). The latter used a reduced 3D buffer, short ranges, no SSAO and no MSAA. The measured software-rendering speed cannot predict the frame rate on a Windows GPU. The Windows archive was run through Wine 10, both headless and in an actual OpenGL window. Wine could not report the SDR white level. Xvfb does not provide display VSync. Native Windows 11, controller hardware, audible mixing and stable 30/60 FPS recording could not be verified here.

Intersections share road positions but use simplified visual overlaps and steering. Traffic and props can appear abruptly at the streaming radius. The roadbed supports one physical surface per horizontal position. Large scenery uses coarse contacts. The off-road boundary returns the vehicle to a nearby road. Country buildings are exteriors. Tiny obstacles, crops and birds are visual. Camera clearance uses samples instead of continuous geometry sweep. Godot Compatibility rendering omits Forward+ effects including lens depth of field. Car paint and livery affect authored panels and trim. Rims add an alternate spoke cover. The project uses its own low-poly visual style.
