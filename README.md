# MARS-SOM-ANI

**Miustones Android Restoration Software — Systemless on Memory — AROMA Next Installer**

A universal, bootloop-safe Android system property suite powered by **AROMA-Next-Installer (ANI)** for **Magisk, KernelSU, APatch, and Custom Recovery (TWRP / OrangeFox / AERA)**.

---

## Highlights

- **1,412 Verified Active Properties** across 12 modular categories (0 duplicates, 0 syntax errors), expanded from AOSP/Pixel (Android 13–17), LineageOS 21–24, Qualcomm CLO/QSSI, Xiaomi HyperOS, OnePlus/OPPO (Oplus), Sony Xperia, Samsung One UI, Nothing OS, ASUS ROG, Motorola, and MediaTek Dimensity firmware dumps.
- **229 Commented Reference Properties (+4 Bonus)** preserved in `props/13_reference_commented_229.prop` and at the bottom of `system.prop` with modern example values and technical explanations — cleanly disabled by default to prevent bootloops, blackscreens, hardware damage, or Play Integrity regressions.
- **Zero Device/Fingerprint Spoofing**: Never touches `ro.build.fingerprint`, `ro.product.model`, `ro.board.platform`, `ro.zygote`, or forced display resolution/DPI.
- **Smart Non-Destructive Fill Mode (Default)**: Uses `post-fs-data.sh` + `resetprop -n` to fill *only unset properties* in the target ROM while keeping stock OEM calibrations intact, plus targeted core optimizations (`af.resampler.quality=7`, `aaudio.mmap_policy=2`, FUSE Passthrough, Phantom Process Killer disable, ramdump/tracing reduction).
- **Full Interactive ANI Touch GUI**: Works in both Custom Recovery (`BOOTMODE=0`) and inside Magisk / KernelSU / APatch Manager (`BOOTMODE=1` via AniBridge / VolKey fallback), plus standalone fallback when flashed directly without ANI binaries.
- **Built-in Root Manager Action (`action.sh`)**: 1-tap live runtime status & verification directly inside Magisk / KernelSU / APatch.

---

## Module Layout

```text
MARS-SOM-ANI/
├── module.prop                              # Root manager metadata
├── system.prop                              # Complete master prop file (1,412 active + 229 reference)
├── customize.sh                             # Unified ANI (aroma-mod-lib.sh) + standalone installer
├── post-fs-data.sh                          # Smart Non-Destructive Prop Injector
├── action.sh                                # 1-tap live status & property verification
├── META-INF/com/google/android/aroma-config # Interactive ANI Studio / Edify Touch Wizard
├── props/
│   ├── 01_audio_core.prop                   # Audio Core, AAudio, Offload, Fluence & Spatial (276)
│   ├── 02_audio_dsp_volume.prop             # Volume Steps, Safe-Media & OEM DSPs (78)
│   ├── 03_bluetooth_le_audio.prop           # Bluetooth, LE Audio (Auracast/LC3) & Codecs (101)
│   ├── 04_display_surfaceflinger.prop       # Display, SurfaceFlinger, Blur & HDR (254)
│   ├── 05_media_codecs_drm.prop             # Media, Video Codecs (Codec2/AV1) & DRM (45)
│   ├── 06_camera_hal3_aux.prop              # Camera HAL3, Aux-Lens Unlock & EIS/OIS (81)
│   ├── 07_wireless_ims_esim.prop            # Wi-Fi 6E/7, 5G NR, IMS/VoLTE/VoNR & eSIM (150)
│   ├── 08_sensors_doze_power.prop           # Sensors, Doze, Ambient & Power (107)
│   ├── 09_art_memory_lmkd_fuse.prop         # ART/Dex2Oat, LMKD (PSI), ZRAM & FUSE (93)
│   ├── 10_performance_gaming_touch.prop     # Performance, Gaming, Touch & Haptics (52)
│   ├── 11_system_ux_oem.prop                # System, UX, Google, Gboard & OEM Features (110)
│   ├── 12_logging_telemetry.prop            # Logging, Telemetry & Ramdump Reduction (65)
│   └── 13_reference_commented_229.prop      # 229 Commented Reference Keys + 4 Bonus
├── modules.json                                       # ANI Online Hub / Magisk repo index manifest
├── CHANGELOG.md                                       # Release notes referenced by modules.json & CI
├── .gitattributes                                   # Enforces LF line endings for shell & prop files
├── .gitignore                                       # Ignores dist/ and local build archives
└── .github/workflows/build-and-release.yml            # Zero-bloat CI build & GitHub Release pipeline
```

---

## How to Use & Build

### Option A: Zero-Bloat GitHub Actions Release (Recommended for ANI Hub)
1. Push the contents of this archive to a GitHub repository.
2. GitHub Actions (`.github/workflows/build-and-release.yml`) automatically runs `Miustone/aroma-next-action@v1` with `template: magisk`, lints `aroma-config`, bundles the latest ARM64/ARM32 ANI Touch GUI binaries, and outputs `dist/MARS-SOM-ANI.zip`.

### Option B: Edit Visually in ANI Wizard Studio
1. Open [ANI Wizard Studio](https://miustone.github.io/AROMA-Next-Installer/studio.html).
2. Import `META-INF/com/google/android/aroma-config` to preview, customize themes/icons/pages, or test live in the WASM Simulator.

### Option C: Direct Standalone Flash
- Flash `MARS-SOM-ANI.zip` directly in **Magisk, KernelSU, or APatch**. Even without ANI binaries bundled yet, `customize.sh` automatically detects standalone mode and deploys the recommended **Smart Non-Destructive Fill** profile safely.
