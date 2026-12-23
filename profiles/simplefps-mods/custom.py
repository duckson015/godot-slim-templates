# simplefps-mods = simplefps-speedtrace plus what mods need (2026-12-23, a test: is mod support possible):
# - module gltf, the GLTF* and ImporterMesh* classes: a mod's .glb loaded while the game runs. SpotLight3D:
#   a .glb can hold one.
# - GDExtension: the Lua extension (gilzoide/lua-gdextension) loads as one.
# - CodeEdit, SyntaxHighlighter: that extension makes its own versions of them at start; without them
#   it works, but the log gets ~14 errors at every launch.
# simplefps-speed with optimize = "speed_trace" (-O2 instead of -O3): the -O3 build mishandles engine
# signal disconnects (README "Known issue"). The desktop builds use this one since 2026-12-11.
# Build settings for simplefps: slim Godot export templates, built for speed.
# The same as profiles/simplefps (modules and class list dropped), but optimize = "speed".
# Measured on the Steam Deck (simplefps benchmark): 155 FPS against 115 with the "size" build, the
# physics step about half as long; the template is ~46 MB instead of ~32 MB.
# Used together with profile.gdbuild in this folder.
# KNOWN ISSUE (2026-12-11): this build can't disconnect engine-made (callable_mp) signal connections -
# see README "Known issue". The size build doesn't have it.

production = "yes"
optimize = "speed_trace"
lto = "full"
debug_symbols = "no"

# Graphics: Compatibility (OpenGL) renderer only.
opengl3 = "yes"
vulkan = "no"
d3d12 = "no"
metal = "no"
rendering_device = "no"
forward_plus_renderer = "no"
forward_mobile_renderer = "no"

# Features the game doesn't use.
disable_xr = "yes"
disable_navigation_2d = "yes"
disable_navigation_3d = "yes"
# disable_physics_2d left on: TouchScreenButton needs 2D shapes

# Simple text renderer (fine for English/Hungarian; drops Arabic/Hindi-style shaping).
module_text_server_adv_enabled = "no"
module_text_server_fb_enabled = "yes"

# Modules not needed at runtime. KEPT on purpose: gdscript, jolt_physics,
# noise (FastNoiseLite), ogg, vorbis, png, webp, jpg, svg (default UI icons),
# freetype, mbedtls, squish.
module_godot_physics_3d_enabled = "no"
module_openxr_enabled = "no"
module_mobile_vr_enabled = "no"
module_webxr_enabled = "no"
module_camera_enabled = "no"
module_csg_enabled = "no"
module_gridmap_enabled = "no"
module_gltf_enabled = "yes"
module_fbx_enabled = "no"
module_theora_enabled = "no"
module_webrtc_enabled = "no"
module_websocket_enabled = "no"
module_multiplayer_enabled = "no"
module_enet_enabled = "no"
module_upnp_enabled = "no"
module_jsonrpc_enabled = "no"
module_lightmapper_rd_enabled = "no"
module_raycast_enabled = "no"
module_xatlas_unwrap_enabled = "no"
module_denoise_enabled = "no"
module_msdfgen_enabled = "no"
module_minimp3_enabled = "no"
module_interactive_music_enabled = "no"
# astcenc kept (2026-12-21): the Windows build links ANGLE (the opengl3_angle driver), which needs it
# (LNK2019 astcenc_* without it).
module_astcenc_enabled = "yes"
module_etcpak_enabled = "no"
module_cvtt_enabled = "no"
module_betsy_enabled = "no"
module_basis_universal_enabled = "no"
module_ktx_enabled = "no"
module_dds_enabled = "no"
module_tga_enabled = "no"
module_bmp_enabled = "no"
module_hdr_enabled = "no"
module_tinyexr_enabled = "no"
module_vhacd_enabled = "no"
module_meshoptimizer_enabled = "no"
module_navigation_2d_enabled = "no"
module_navigation_3d_enabled = "no"
module_zip_enabled = "no"
module_regex_enabled = "no"
