# Ashline

Ashline is an original offline siege-strategy prototype in the EpicWar4Remake project. The first battle takes place at the West Pass. Recruit a frontline, time your abilities around enemy reinforcements, and take the eastern keep. Your first victory equips your commander with stronger armor for the rematch.

## Play

Open `project.godot` in Godot **4.7.2 stable** and press F6 from the battle scene or F5 from the project. The game runs locally and saves victories in Godot's `user://progress.cfg`.

- Enter begins a battle or rematch. F11 toggles fullscreen.
- 1, 2, and 3 recruit a Vanguard, Skirmisher, and Longbow.
- Space switches between advancing and holding the west pass.
- Q rallies and heals your troops. E fires a volley around the frontline.
- The on-screen buttons perform the same actions.

## Windows downloads

Open [Desktop build and smoke tests](https://github.com/Markav911/EpicWar4Remake/actions/workflows/windows.yml) and select the latest successful run. Sign in to GitHub and download **Ashline-Windows-x64** from its artifacts. Extract the ZIP and open **Ashline.exe**. For the original game, use the [Windows offline launcher](docs/legacy-offline.md#windows-64-bit).

## 1080p benchmark

With the Windows export in the current folder, run from PowerShell.

```powershell
.\Ashline.exe --resolution 1920x1080 --disable-vsync -- --benchmark
```

The battle benchmark pans across 120 active units and 40 visual projectiles. After a 30-second warm-up it records three minutes of frame intervals, then writes `benchmark.json` to the Ashline user data folder and exits. Pass `--benchmark-out=C:/path/benchmark.json` after the `--` separator to choose a different output. The benchmark follows a fixed workload and leaves campaign progress untouched.

GitHub verifies the benchmark in the exported Windows executable in headless mode. Its Linux job renders the same workload at 720p, 800p, and 1080p with software OpenGL. Use the full run on the target GPU to evaluate the release FPS target.

## Build and verify

Install the [Godot 4.7.2 standard editor and matching export templates](https://godotengine.org/download/archive/4.7.2-stable/). Run from the repository root.

```sh
godot --headless --editor --import --quit
for fps in 30 60 120; do
  godot --headless --fixed-fps "$fps" --script tests/smoke.gd || exit 1
done
mkdir -p build/linux build/windows
godot --headless --export-release "Linux x86_64" build/linux/Ashline.x86_64
godot --headless --export-release "Windows x86_64" build/windows/Ashline.exe
```

Each export embeds the game data. The Linux and Windows executables are platform-specific. On Linux you can verify a headless cold launch with network access removed and an isolated save directory.

```sh
profile="$(mktemp -d)"
unshare -Urn env XDG_DATA_HOME="$profile" ./build/linux/Ashline.x86_64 --headless --quit-after 60
```

See [the progression checklist](docs/roadmap.md) and [the original-game offline test plan](docs/legacy-offline.md).
