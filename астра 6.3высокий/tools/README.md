# Reproduction

The model and terrain exports are included. A regular import needs only Godot 4.7.2. For the standalone build install the matching standard export templates in the editor and create the build directory. During development a local copy of the matching Windows release template was used. The shipped preset uses Godot's installed template path.

From the project root run the following in PowerShell with Godot's console executable on PATH as godot.

```powershell
godot --headless --import
godot --path .
New-Item -ItemType Directory -Force build
godot --headless --export-release "Windows Desktop" build/Daybreak.exe
$env:DAYBREAK_QA = "verify"
godot --headless --main-pack build/Daybreak.pck --fixed-fps 60 --quit-after 110 --log-file user://verify.txt
$env:DAYBREAK_QA = "loop"
godot --headless --main-pack build/Daybreak.pck --fixed-fps 60 --quit-after 450 --log-file user://loop.txt
Remove-Item Env:DAYBREAK_QA
python tools/validate.py "$env:APPDATA/DaybreakCostaAlba/verify.txt" "$env:APPDATA/DaybreakCostaAlba/loop.txt"
```

Use the project root for tools/data.py (profiles), tools/roads.py (splines and terrain) then tools/land.py (dressing). Requires NumPy and SciPy. Run in a working copy, since these intentionally replace generated files. Intermediate grid.npz is placed in the parent directory.

## Optional Blender regeneration

The supplied master opens independently of MCP. For regeneration use an isolated workspace with Blender 4.3.2, Python 3.12 and a display. On Linux create a sibling venv with `uv venv ../venv` and install `uv pip install --python ../venv/bin/python mcp-for-blender==2.5.2`. The official upstream Blender add-on was loaded in the Blender process from ../addon.py, downloaded from https://raw.githubusercontent.com/ahujasid/blender-mcp/main/addon.py with SHA-256 ad98efe466525b3df9bf6c296cfca6eb40e73c703ae523bae6948cbe29ee9dee. Upstream main may change. Review before enabling. This localhost plugin executes Python, so use a trusted session and close Blender when finished.

Start `blender --factory-startup -noaudio --python tools/start.py`. The script creates an empty master only if missing. From a second shell run `../venv/bin/python tools/link.py`. Verify the displayed open path, port 9882 and initial.blend backup in the parent directory. The client rechecks path and port before execution. On a disposable copy only, run `bash tools/build.sh cars` and `bash tools/build.sh kit`. They replace the named generated collections, save the master and overwrite their GLBs. Reimport in Godot. The Debian exporter logs missing optional Draco support. GLB export uses no Draco compression.

To preview with a real renderer use DAYBREAK_QA=rolling,garage,inside,bridge,high,desert,valley,rain,perf and --fixed-fps 60. PNGs are written to the parent directory. There is no need to supply any QA variable to play.
