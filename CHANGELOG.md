# Changelog

## v26.12 (2026-12-13)

- **1,412 Verified Active Properties** merged and deduplicated across 12 modular categories (Audio Core/Spatial, Audio DSP/Volume, Bluetooth/LE Audio/Auracast, Display/SurfaceFlinger/Vulkan, Media/Codecs/DRM, Camera HAL3/Aux, Wi-Fi 6E/7 & 5G/IMS/eSIM, Sensors/Doze/Power, ART/Dex2Oat/LMKD/FUSE, Gaming/Touch/Haptics, System/UX/OEM, and Logging/Telemetry Reduction).
- **229 Commented Reference Properties (+4 Bonus)** preserved in `props/13_reference_commented_229.prop` and at the bottom of `system.prop` with modern example values and detailed technical notes.
- **Zero Device/Fingerprint Spoofing**: Leaves `ro.build.fingerprint`, `ro.product.model`, `ro.board.platform`, `ro.zygote`, and display resolution/DPI untouched.
- **Interactive ANI Touch GUI (`aroma-config`)**: Supports Smart Non-Destructive Fill (`post-fs-data.sh`), Full Direct `system.prop` Injection, Custom 12-Category Builder, GPU Renderer selector (`skiavk` vs. `skiagl`), Media Volume Steps selector, and built-in ANF Filemanager rescue shortcut.
- **Root Manager Action (`action.sh`)**: Live runtime diagnostics and `getprop` verification inside Magisk, KernelSU, and APatch.
