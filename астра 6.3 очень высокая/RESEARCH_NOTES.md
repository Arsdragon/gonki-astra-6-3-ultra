# Research • Solara

1. ADOPT — seamless regional exploration. A single tour linking high passes, arid mesas, rural fields and a seafront. The reference uses biome contrast to make a road leg memorable even without the map.
2. ADAPT — everyday cars through exotics, performance classes, parts and chassis settings. Ten fictional designs, each with a drivetrain and upgrade state. Split steering, stability, traction, ABS and shifting so help can be removed independently.
3. ADAPT — traffic and ambient life. Local lane followers and decorative birds. Keep speed, gear, a local road map and a destination line close to the driving view.
4. ADAPT — roadside record gates, average speed, drift scoring, long jumps, time trials and road/dirt races. Separate scenic stops and finds. Use compact timing gates as festival landmarks.
5. ADAPT — weekly seasons and large storms become a running solar clock and five local weather presets controlling visibility and friction. Stage a still with a movable camera and independent lens controls.
6. SKIP — network seasons, social gifting, licensed assets, narrative events and multiplayer depend on live services or conflict with the solo remit.

Fetched reference material, 2026-12-13 local time

- https://www.xbox.com/en-US/games/forza-horizon-5 (regions, event structure, collectibles and season changes)
- https://store.steampowered.com/app/1551360/Forza_Horizon_5/ (world, challenges, tuning and weather)
- https://forza.net/news/forza-horizon-5-explore-the-horizon (camera, time, shooting options and pathfinding)
- https://www.gamesradar.com/forza-horizon-5-tips/ (accessibility, assist levels, road discovery and events)

Traffic and wildlife details are design interpretations. Some wiki pages refused automated access. No game content was extracted.

## Engine conclusions

VehicleBody3D is already a ray vehicle but the class manual warns about limitations. Compare with four direct terrain ray queries and independent axle grip. Use Jolt at 100 Hz. Build meshes from packed arrays. Keep the surface sampler resident even when visual chunks stream. Generate CPU arrays off the scene tree and batch repeated instances locally. Prefer distance culling on exposed land. Use directional shadows and environment fog, cap local lights, and test on a software device. Generate sound buffers in batches. Use InputMap for pad equivalence and separate collision from imported graphics. Check the actual --help, --import, --headless and export commands.

Godot 4.7 manuals consulted
- https://docs.godotengine.org/en/4.7/classes/class_vehiclebody3d.html
- https://docs.godotengine.org/en/4.7/classes/class_vehiclewheel3d.html
- https://docs.godotengine.org/en/4.7/classes/class_rigidbody3d.html
- https://docs.godotengine.org/en/4.7/classes/class_physicsdirectspacestate3d.html
- https://docs.godotengine.org/en/4.7/classes/class_arraymesh.html
- https://docs.godotengine.org/en/4.7/classes/class_surfacetool.html
- https://docs.godotengine.org/en/4.7/classes/class_heightmapshape3d.html
- https://docs.godotengine.org/en/4.7/classes/class_multimeshinstance3d.html
- https://docs.godotengine.org/en/4.7/classes/class_workerthreadpool.html
- https://docs.godotengine.org/en/4.7/classes/class_worldenvironment.html
- https://docs.godotengine.org/en/4.7/classes/class_environment.html
- https://docs.godotengine.org/en/4.7/classes/class_gpuparticles3d.html
- https://docs.godotengine.org/en/4.7/classes/class_audiostreamgenerator.html
- https://docs.godotengine.org/en/4.7/classes/class_audiostreampolyphonic.html
- https://docs.godotengine.org/en/4.7/classes/class_inputmap.html
- https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/visibility_ranges.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/occlusion_culling.html
- https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html
- https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html
