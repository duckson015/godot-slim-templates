# Slim Godot export templates

Builds smaller Godot export templates on GitHub, per project.

## Build
Actions → **Build slim export templates** → **Run workflow**:
- **Godot version**: must match your editor exactly (e.g. `4.8-stable`).
- **Profile**: the folder name inside `profiles/`.
- Tick the platforms you want.
- If macOS sits in the queue, cancel and pick another Mac machine.

Downloads appear under **Artifacts** at the bottom of the run page.
Unzip once. For Web, keep the inner `.zip` as it is.
In Godot: Export → preset → Options → Custom Template → Release → pick the file.

## Profiles
Each folder in `profiles/` is one set of settings:
- `custom.py` (required): build options and modules to drop.
- `*.gdbuild` (optional): list of unused classes, made by Godot
  (Project → Tools → Engine Compilation Configuration Editor → Detect from Project).

Included:
- `simplefps`: tuned for simplefps (Compatibility renderer, Jolt physics). Optimized for size.
- `simplefps-speed`: the same, optimized for speed (bigger, faster: for desktop builds; `simplefps`
  stays the choice for Web, where download size matters most).
- simplefps / simplefps-speedtrace keep `SubViewport` (2026-12-13): the game's Plain 3D (alapok_stereo)
  draws each eye's picture into one. They also keep `FlowContainer` (the menu's choice rows use
  HFlowContainer) and `CameraAttributes` (a Camera3D property's type, used by alapok_stereo): exports
  had failed on them since the alapok menu came in.
- simplefps / simplefps-speedtrace keep `AudioStreamPlayer3D` (2026-12-14): the game's enemy steps,
  throws, fuses and explosions are heard from where they are (left / right). `AudioListener3D` stays
  out: the camera is the listener.
- `simplefps-mods` (2026-12-23, a test): simplefps-speedtrace plus runtime .glb loading and what the Lua
  extension (gilzoide/lua-gdextension) needs. Desktop only so far.
- `generic-3d`: safe starting point for any 3D Compatibility-renderer game. No class list.

### Known issue: `simplefps-speed` (4.7.2-stable build) - use `simplefps-speedtrace` instead
Engine-made signal connections (`callable_mp`) can't be disconnected in the `optimize = "speed"` (-O3)
build: the log fills with "Attempt to disconnect a nonexistent connection from ..." (in simplefps:
BoneAttachment3D on enemy skeletons, `skeleton_updated`, 150-180 per benchmark run), and binding again
says "already connected". Found and tested 2026-12-11:
- `optimize = "speed_trace"` (-O2, profile `simplefps-speedtrace`): 0 errors; on the Steam Deck the same
  average frame time as -O3, about 0.8 ms more on the slowest 1% of frames. The desktop builds use it.
- `lto` makes no difference here: a build with `lto = "none"` came out byte for byte the same as the
  `lto = "full"` one (so LTO wasn't in effect either way).
- The size build (`simplefps`, web) and the editor never had it.

## Patches
Every build applies `patches/*.patch` to the Godot source first (all of them, every platform and
profile). A patch has to apply to the Godot version built: check them when moving to a new version.
- `gles3-no-default-specializations.patch` (2026-12-21): the Compatibility renderer compiled 4 programs
  (one per variant, with every light kind and lightmaps on) for each shader the first time it was used,
  and drew with none of them - draws ask for their own specializations, compiled on the spot. In
  simplefps's first launch (no shader cache) that was 100 of 226 programs, the heaviest ones: on a Ryzen
  3 3250U laptop through ANGLE a lit material's first use took up to 6 s. With the patch only the programs
  draws ask for are compiled (and cached). Exported games only: the editor (and a game run from it) is
  the official Godot. Measured (2026-12-21, that laptop, exports of the same game build, a first launch
  in an emptied user folder, 2 runs each): 33.5-34.5 s to the main menu without it, 20.1 s with it (the
  engine's own start 6.3-7.1 -> 3.7 s; the game's warm-up 23.5 -> 12.9 s, 198 -> 113 programs); a launch
  with the cache 5.0 -> 4.8 s; a 90 s play benchmark afterwards: no frame over 20 ms. In
  `simplefps-speedtrace-4.8-stable` (Linux, Windows) and `simplefps-4.8-stable` (web: no shader cache
  there, so it helps every launch).

### New project
1. Copy `profiles/generic-3d` to `profiles/<your-project>`.
2. Optionally add that project's detected `.gdbuild` file.
3. Run the workflow with the new profile name.
4. Test every export. If something is missing, re-enable it in the profile and build again.

Godot 4.8's build needs the Python `zstandard` module (installed next to scons in the workflow,
2026-12-20: the first 4.8 builds stopped on it). The simplefps profiles' class lists carry over to 4.8
as they are (every class in them still exists in 4.8; classes new in 4.8 are kept).

Templates only work with the exact Godot version they were built from.
Rebuild after updating Godot, or after adding node types the profile removed.
