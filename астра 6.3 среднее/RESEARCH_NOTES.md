# Research and priorities
1. ADOPT immediate driving, long scenic road loops, distinct regional terrain, accessible steering, a chase view and a speed / gear display. Traversal itself should be enjoyable.
2. ADAPT the eleven-biome seasonal world into four local landscapes with selectable weather and sun angle. Fog shortens visibility and rain reduces traction. ADAPT class-based upgrades to ten purpose-built profiles and live tuning.
3. ADOPT civilian traffic, route map and road challenges. ADAPT speed gates, drift scores and timed checkpoints to solo personal bests. SKIP online play, campaign, festival crowds and wildlife to prioritize driving.
4. ADAPT photography to an orbit camera with hidden UI. SKIP branded content.
The overview describes changing local weather, customization and events. The photo update describes camera and environment controls. HUD and assist choices are design interpretations. No dedicated search tool was available. Direct fetches included the following pages.
https://forza.net/news/forza-horizon-5-explore-the-horizon
https://docs.godotengine.org/en/stable/classes/class_vehiclebody3d.html
https://docs.godotengine.org/en/stable/classes/class_audiostreamgenerator.html
https://docs.godotengine.org/en/stable/classes/class_multimesh.html
https://docs.godotengine.org/en/stable/classes/class_environment.html
https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html
https://en.wikipedia.org/wiki/Forza_Horizon_5
Godot documents limitations of the built-in vehicle model. Use sampled road contact for predictable motion and MultiMesh batches grouped spatially to bound visible geometry. Prefer procedural sample loops to filling audio buffers every frame. Use compatibility rendering for the available software OpenGL driver.
