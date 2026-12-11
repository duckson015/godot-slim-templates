# Slim Godot export templates

Builds smaller Godot export templates on GitHub, per project.

## Build
Actions → **Build slim export templates** → **Run workflow**:
- **Godot version**: must match your editor exactly (e.g. `4.7.2-stable`).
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
- `generic-3d`: safe starting point for any 3D Compatibility-renderer game. No class list.

### Known issue: `simplefps-speed` (4.7.2-stable build)
Engine-made signal connections (`callable_mp`) can't be disconnected in this build: the log fills with
"Attempt to disconnect a nonexistent connection from ..." (in simplefps: BoneAttachment3D on enemy
skeletons, `skeleton_updated`, 150-180 per benchmark run), and binding again says "already connected".
The `simplefps` (size) build and the editor don't do it; the two profiles differ only in
`optimize = "speed"` vs `"size"` (both `lto = "full"`). Harmless in simplefps so far (the connections go
when the node is freed). Next to try: the same profile with `optimize = "speed_trace"`, Linux only first,
and the export test from asimplefpsgame's CLAUDE.md ("Known template bug"). Found 2026-12-11.

### New project
1. Copy `profiles/generic-3d` to `profiles/<your-project>`.
2. Optionally add that project's detected `.gdbuild` file.
3. Run the workflow with the new profile name.
4. Test every export. If something is missing, re-enable it in the profile and build again.

Templates only work with the exact Godot version they were built from.
Rebuild after updating Godot, or after adding node types the profile removed.
