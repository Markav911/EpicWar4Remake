# Progression checklist

## Baseline

- [x] Verify the original release listing and initialize the empty repository.
- [x] Pin the Godot 4.7.2 editor and templates. Use GDScript and the Compatibility renderer.
- [ ] Confirm the supported device list. Windows and Linux/Steam Deck are the first candidates.
- [ ] Record CPU, GPU, OS, refresh rate, and power mode on a reference PC and a lower-power device.
- [ ] Capture the original game baseline using the [offline test plan](legacy-offline.md).

## Original offline package

- [x] Verify the original Armor Games release in Ruffle’s local web runtime and prepare an offline launcher.
- [x] Launch offline, reload a saved campaign, complete Level I on Normal, and save the victory.
- [ ] Verify later-stage assets and audio in offline play.
- [ ] Move the game and progress to a second supported machine and repeat the test.

## Native vertical slice

- [x] Implement an original battle with a commander, three recruit roles, two abilities, periodic counterattacks, victory, defeat, an armor upgrade, and a rematch.
- [x] Decouple 60 Hz combat from display drawing. Interpolate movement between ticks.
- [x] Verify the same seeded victory at simulated 30/60/120 FPS. Exercise win/loss, save, upgrade, and recovery paths.
- [x] Export Linux and Windows executables. Verify a clean headless Linux launch in a network-isolated namespace.
- [ ] Playtest the battle outside the editor. Check counterwave readability, input feel, and the save after a real restart.
- [ ] Test Windows and Steam Deck on the target hardware.

## 1080p and performance

- [x] Add a reproducible stress battle with 120 units, 40 visual projectiles, and a camera pan.
- [ ] Reconcile the stress workload with the heaviest full-campaign encounter once content is complete.
- [ ] Run three three-minute captures after warm-up. Target at least 59 FPS average at native 1080p on the reference machine, p95 frame time at or below 18 ms and p99 at or below 25 ms. Investigate frames over 50 ms.
- [ ] Verify the actual framebuffer and input alignment at 720p, 800p, and 1080p. Keep combat timing stable across the quality settings.
- [ ] Validate one final-quality battlefield and representative unit set before expanding the art workload.

### 1080p software-renderer baseline

Three 8-second captures per build used the same 120-unit workload, 40 visual projectiles, and Linux llvmpipe renderer. The median average frame rate rose from 17.54 to 23.93 FPS after Godot began drawing the static terrain into a reusable texture. The median 95th-percentile frame interval went from 74.46 to 52.42 ms. These short tests establish a software-renderer baseline. The longer reference-GPU captures remain pending.

In a separate 2,200-tick replay, grouping target candidates by faction lowered the 95th-percentile simulation step from 2.19 to 1.30 ms. The serialized battle state matched at every tick.

A follow-up comparison against the baked-terrain build used the same three 8-second captures per build. Caching unit poses in a shared atlas raised the median average from 23.93 to 27.42 FPS and reduced the median p99 frame interval from 84.29 to 58.19 ms. The median p95 interval increased from 51.70 to 53.75 ms. Walking, attacks, and hit flashes still animate, and movement is still interpolated between simulation ticks.

## Portability and release

- [ ] Verify a clean offline first launch and full campaign on each supported platform. Test controller navigation and suspend/resume on Steam Deck.
- [ ] Add and verify save export/import across platforms, migrations, and recovery after interrupted writes.
- [ ] Run the one-hour battle soak, restart and update verification, and end-to-end campaign checks before a release tag.

## Agent assignments

Use Sol Extra High for lead decisions and integration, Sol Medium for bounded implementation, and Sol Low for evidence gathering and routine verification. Start with one worker. Add a second only for independent files or verification work. Each assignment needs a base commit, an owned path, an acceptance command, and a stop condition. Return the changed files, pass/fail, and the smallest relevant evidence. Keep logs and captures in the workspace.
