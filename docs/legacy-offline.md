# Original Epic War 4 offline verification

The [Armor Games release](https://armorgames.com/play/6432/epic-war-4) is the reference. The [unchanged SWF is available from Armor Games’ CDN](https://cache.armorgames.com/files/games/epic-war-4-6432.swf). Keep game and save files in a local library. The [Ruffle issue for the Kongregate edition](https://github.com/ruffle-rs/ruffle/issues/14632) records its separate source. Flashpoint’s published game master list identifies that edition as `ae32b7a4-1869-4cb9-a752-b219187e6c31`.

1. Record the original file hash, platform, [Ruffle Desktop](https://ruffle.rs/downloads) version, and location of the runtime's save data. If Ruffle has a blocker, check for a complete entry in [Flashpoint](https://flashpointarchive.org/downloads) and verify it is provisioned before going offline.
2. Disconnect networking before starting the runtime. Play one early battle, save, close, and relaunch. Try a later battle and an extra challenge to check for missing assets. Record any stage, audio, or save failure.
3. Compare pacing in the same fight with windowed and 1080p fullscreen settings. Record visible repeated frames, audio drops, camera hitches, and battle duration. Preserve the original aspect ratio and timing.
4. Move the package and its save to another supported machine or clean profile. Repeat the launch and verify progress before marking the package portable.

| Field | Result |
|---|---|
| Original file and hash | `epic-war-4-6432.swf`, SHA-256 `c26b8def255288c3b8ca3a99c6044a988d86042ebace1fb3a220bad7c0d48158` |
| Authored stage and timeline | 700 × 525 at 22 FPS from the SWF header |
| Runtime and network isolation | Ruffle 0.8.0 web self-hosted in Chromium on Linux. The network namespace had loopback only. External requests failed and the game continued. |
| Offline battle and save | Reached the campaign map, equipped a hero, wrote a save, and entered Level I on Normal. |
| Full battle, in-game reload, and later stages | Pending |
| Second-machine transfer | Pending |
