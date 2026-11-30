# Generic, safe slim settings for a 3D game using the Compatibility renderer.
# No class list (.gdbuild), so every node type still works.
# Only removes things very few games need. Copy this folder to start a new
# project's profile, then tighten it for that project.

production = "yes"
optimize = "size"
lto = "full"
debug_symbols = "no"

# Graphics: Compatibility (OpenGL) renderer only.
# Delete these 7 lines if the project uses Forward+ or Mobile.
opengl3 = "yes"
vulkan = "no"
d3d12 = "no"
metal = "no"
rendering_device = "no"
forward_plus_renderer = "no"
forward_mobile_renderer = "no"

# VR / AR
disable_xr = "yes"
module_openxr_enabled = "no"
module_mobile_vr_enabled = "no"
module_webxr_enabled = "no"

# Rarely used at runtime
module_camera_enabled = "no"
module_theora_enabled = "no"
module_webrtc_enabled = "no"
module_upnp_enabled = "no"
module_jsonrpc_enabled = "no"
module_lightmapper_rd_enabled = "no"
module_xatlas_unwrap_enabled = "no"
module_denoise_enabled = "no"
module_astcenc_enabled = "no"
module_etcpak_enabled = "no"
module_cvtt_enabled = "no"
module_betsy_enabled = "no"
module_tinyexr_enabled = "no"
module_vhacd_enabled = "no"
module_meshoptimizer_enabled = "no"
module_fbx_enabled = "no"
