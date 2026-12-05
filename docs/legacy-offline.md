# Original Epic War 4 offline verification

The [Armor Games release](https://armorgames.com/play/6432/epic-war-4) is the reference. The [unchanged SWF is available from Armor Games’ CDN](https://cache.armorgames.com/files/games/epic-war-4-6432.swf). Keep game and save files in a local library. The [Ruffle issue for the Kongregate edition](https://github.com/ruffle-rs/ruffle/issues/14632) records its separate source. Flashpoint’s published game master list identifies that edition as `ae32b7a4-1869-4cb9-a752-b219187e6c31`.

## Windows 64-bit

On a machine with Python 3, open PowerShell in the repository folder and prepare the game once while online.

```powershell
py -3 .\tools\legacy_offline.py prepare --windows .\build\epic-war-4-offline-windows
```

Open the prepared folder and double-click **Play Epic War 4.cmd**. Copy the whole folder to another Windows x64 PC to play there. The folder includes a Python runtime, so the destination only needs a compatible browser. The files and runtime are verified during setup. Close the launcher window to stop its local server.

## Prepare the portable folder on other systems

With Python 3 installed, run this command once while online from the repository root.

```sh
python3 tools/legacy_offline.py prepare build/epic-war-4-offline
```

The helper downloads the unmodified Armor Games release and the pinned Ruffle web runtime, verifies SHA-256 hashes, and creates a self-contained folder.

Copy the prepared folder to a machine with Python 3 and a browser that supports WebAssembly and WebGL. From that folder run `python3 play.py`, which opens [the loopback player](http://127.0.0.1:8765/). The runtime and game files are served locally. F11 enters browser fullscreen on supported desktop browsers. The player fits the original 4:3 stage inside the screen. Press Ctrl+C in the terminal to stop it.

Use the in-game **Save** button before closing. To move progress, right-click the game, open Ruffle’s **Save Manager**, and download `DEF4_SAVE.sol`. On the destination, start a campaign and save once so the same entry exists. Open Save Manager and select **Replace** for that entry, then reload and choose the existing campaign. A folder copy carries the game and runtime. The browser stores your save separately. [Ruffle Save Manager](https://ruffle.rs/blog/2023/05/29/progress-report)

## Verification checklist

1. Record the original file hash, platform, [Ruffle Desktop](https://ruffle.rs/downloads) version, and location of the runtime's save data. If Ruffle has a blocker, check for a complete entry in [Flashpoint](https://flashpointarchive.org/downloads) and verify it is provisioned before going offline.
2. Disconnect networking before starting the runtime. Play one early battle, save, close, and relaunch. Try a later battle and an extra challenge to check for missing assets. Record any stage, audio, or save failure.
3. Compare pacing in the same fight with windowed and 1080p fullscreen settings. Record visible repeated frames, audio drops, camera hitches, and battle duration. Preserve the original aspect ratio and timing.
4. Move the package and its save to another supported machine or clean profile. Repeat the launch and verify progress before marking the package portable.

| Field | Result |
|---|---|
| Original file and hash | `epic-war-4-6432.swf`, SHA-256 `c26b8def255288c3b8ca3a99c6044a988d86042ebace1fb3a220bad7c0d48158` |
| Authored stage and timeline | 700 × 525 at 22 FPS from the SWF header |
| Runtime and network isolation | Ruffle 0.8.0 web self-hosted in Chromium on Linux. The network namespace had loopback only. External requests failed and the game continued. |
| Offline battle and save | Reached the campaign map, equipped a hero, saved, relaunched offline, continued the campaign, and won Level I on Normal. Saved the victory back on the campaign map. |
| 1080p display | The packaged launcher rendered the offline game at 1920 × 1080 with its 4:3 stage centered. The authored timeline remains 22 FPS. |
| Later stages and extra challenges | Level II launched offline after importing the Level I save. The remaining campaign and extra challenges are pending. |
| Save transfer | Exported the completed Level I save with Ruffle Save Manager, replaced the save in a separate browser profile, verified the same save bytes persisted after reloading offline, and confirmed the game displayed the Level I Normal score of 11,510. A second physical device remains to be tested. |
