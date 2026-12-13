#!/system/bin/sh
# ==============================================================================
# MARS-SOM-ANI - Unified Module Installer (Recovery & BOOTMODE=1)
# Miustones Android Restoration Software - Systemless on Memory - AROMA Next
# ==============================================================================

SKIPUNZIP=0

# Helper: read a key from an AROMA .prop file safely
read_aroma_prop() {
    _file="$1"
    _key="$2"
    _default="$3"
    if [ -f "$_file" ]; then
        _val="$(grep "^${_key}=" "$_file" 2>/dev/null | tail -n 1 | cut -d'=' -f2- | tr -d '\r')"
        if [ -n "$_val" ]; then
            echo "$_val"
            return
        fi
    fi
    echo "$_default"
}

ui_print "=================================================="
ui_print " MARS-SOM-ANI v26.12"
ui_print " Miustones Android Restoration Software"
ui_print " Systemless on Memory - AROMA Next Installer"
ui_print "=================================================="

# ------------------------------------------------------------------------------
# 1. Initialize AROMA-Next-Installer Helper Library (if bundled via ANI / CI)
# ------------------------------------------------------------------------------
ANI_ACTIVE=0
MODLIB_PATH=""
for _cand in \
    "$MODPATH/META-INF/com/google/android/aroma-mod-lib.sh" \
    "$TMPDIR/META-INF/com/google/android/aroma-mod-lib.sh" \
    "$MODPATH/aroma-mod-lib.sh"; do
    if [ -f "$_cand" ]; then
        MODLIB_PATH="$_cand"
        break
    fi
done
if [ -z "$MODLIB_PATH" ] && [ -n "$ZIPFILE" ]; then
    unzip -oq "$ZIPFILE" "META-INF/com/google/android/aroma-mod-lib.sh" -d "$TMPDIR" 2>/dev/null
    [ -f "$TMPDIR/META-INF/com/google/android/aroma-mod-lib.sh" ] && \
        MODLIB_PATH="$TMPDIR/META-INF/com/google/android/aroma-mod-lib.sh"
fi

if [ -n "$MODLIB_PATH" ] && [ -f "$MODLIB_PATH" ]; then
    . "$MODLIB_PATH"
    aroma_run_config_if_needed
    REQ_MODE="${REQ_MODE:-auto}"
    aroma_mod_init "$REQ_MODE" "$MODPATH" 1
    ANI_ACTIVE=1
else
    ui_print "- Standalone Root Manager install detected (no ANI binary bundled)."
    ui_print "- Applying recommended Smart Non-Destructive Fill profile..."
fi

# Locate AROMA temp selection directory
AROMA_DIR="${AROMA_TMP:-/tmp/aroma}"
[ -d "/tmp/aroma-data" ] && [ ! -d "$AROMA_DIR" ] && AROMA_DIR="/tmp/aroma-data"

# ------------------------------------------------------------------------------
# 2. Read User Selections (with Safe Defaults for Standalone / Unattended)
# ------------------------------------------------------------------------------
MODE="$(read_aroma_prop "$AROMA_DIR/mode.prop" "selected.1" "")"
[ -z "$MODE" ] && MODE="$(read_aroma_prop "$AROMA_DIR/mode.prop" "selected.0" "1")"

CUSTOM_METHOD="$(read_aroma_prop "$AROMA_DIR/custom_method.prop" "selected.1" "")"
[ -z "$CUSTOM_METHOD" ] && CUSTOM_METHOD="$(read_aroma_prop "$AROMA_DIR/custom_method.prop" "selected.0" "1")"

RENDERER="$(read_aroma_prop "$AROMA_DIR/renderer.prop" "selected.1" "")"
[ -z "$RENDERER" ] && RENDERER="$(read_aroma_prop "$AROMA_DIR/renderer.prop" "selected.0" "1")"

VOL_CHOICE="$(read_aroma_prop "$AROMA_DIR/volume.prop" "selected.1" "")"
[ -z "$VOL_CHOICE" ] && VOL_CHOICE="$(read_aroma_prop "$AROMA_DIR/volume.prop" "selected.0" "1")"

OPT_SAFEMEDIA="$(read_aroma_prop "$AROMA_DIR/extras.prop" "item.1.1" "1")"
OPT_PHANTOM="$(read_aroma_prop "$AROMA_DIR/extras.prop" "item.1.2" "1")"
OPT_NOBOOTANIM="$(read_aroma_prop "$AROMA_DIR/extras.prop" "item.1.3" "0")"
OPT_FORCEDARK="$(read_aroma_prop "$AROMA_DIR/extras.prop" "item.1.4" "0")"

# Determine injection backend: "smart" (post-fs-data.sh) vs "direct" (system.prop)
INJECT_MODE="smart"
if [ "$MODE" = "2" ]; then
    INJECT_MODE="direct"
elif [ "$MODE" = "3" ] && [ "$CUSTOM_METHOD" = "2" ]; then
    INJECT_MODE="direct"
fi

# Category toggles (all enabled by default for Mode 1 & Mode 2)
CAT_01=1; CAT_02=1; CAT_03=1; CAT_04=1; CAT_05=1; CAT_06=1
CAT_07=1; CAT_08=1; CAT_09=1; CAT_10=1; CAT_11=1; CAT_12=1

if [ "$MODE" = "3" ]; then
    CAT_01="$(read_aroma_prop "$AROMA_DIR/categories_a.prop" "item.1.1" "1")"
    CAT_02="$(read_aroma_prop "$AROMA_DIR/categories_a.prop" "item.1.2" "1")"
    CAT_03="$(read_aroma_prop "$AROMA_DIR/categories_a.prop" "item.1.3" "1")"
    CAT_04="$(read_aroma_prop "$AROMA_DIR/categories_a.prop" "item.1.4" "1")"
    CAT_05="$(read_aroma_prop "$AROMA_DIR/categories_a.prop" "item.1.5" "1")"
    CAT_06="$(read_aroma_prop "$AROMA_DIR/categories_a.prop" "item.1.6" "1")"
    CAT_07="$(read_aroma_prop "$AROMA_DIR/categories_b.prop" "item.1.1" "1")"
    CAT_08="$(read_aroma_prop "$AROMA_DIR/categories_b.prop" "item.1.2" "1")"
    CAT_09="$(read_aroma_prop "$AROMA_DIR/categories_b.prop" "item.1.3" "1")"
    CAT_10="$(read_aroma_prop "$AROMA_DIR/categories_b.prop" "item.1.4" "1")"
    CAT_11="$(read_aroma_prop "$AROMA_DIR/categories_b.prop" "item.1.5" "1")"
    CAT_12="$(read_aroma_prop "$AROMA_DIR/categories_b.prop" "item.1.6" "1")"
fi

# ------------------------------------------------------------------------------
# 3. Assemble Selected Modular Prop Packs
# ------------------------------------------------------------------------------
ui_print "- Assembling selected MARS-SOM-ANI property packs..."

# Preserve complete master system.prop as a reference backup
[ -f "$MODPATH/system.prop" ] && cp -f "$MODPATH/system.prop" "$MODPATH/system.prop.master"

BUILT_PROP="$MODPATH/assembled.prop"
{
    echo "# =============================================================================="
    echo "# MARS-SOM-ANI v26.12 - Generated Active Configuration"
    echo "# Injection Backend: $INJECT_MODE"
    echo "# =============================================================================="
    echo ""
} > "$BUILT_PROP"

append_pack() {
    _flag="$1"
    _file="$2"
    _label="$3"
    if [ "$_flag" = "1" ] && [ -f "$MODPATH/props/$_file" ]; then
        cat "$MODPATH/props/$_file" >> "$BUILT_PROP"
        echo "" >> "$BUILT_PROP"
        ui_print "  [+] Included: $_label"
    fi
}

append_pack "$CAT_01" "01_audio_core.prop"           "01. Audio Core & Spatial"
append_pack "$CAT_02" "02_audio_dsp_volume.prop"     "02. Audio DSP & Volume"
append_pack "$CAT_03" "03_bluetooth_le_audio.prop"   "03. Bluetooth & LE Audio"
append_pack "$CAT_04" "04_display_surfaceflinger.prop" "04. Display, Blur & HDR"
append_pack "$CAT_05" "05_media_codecs_drm.prop"     "05. Media, Codecs & DRM"
append_pack "$CAT_06" "06_camera_hal3_aux.prop"      "06. Camera HAL3 & Aux"
append_pack "$CAT_07" "07_wireless_ims_esim.prop"    "07. Wi-Fi, 5G, IMS & eSIM"
append_pack "$CAT_08" "08_sensors_doze_power.prop"   "08. Sensors, Doze & Power"
append_pack "$CAT_09" "09_art_memory_lmkd_fuse.prop" "09. ART, LMKD & FUSE"
append_pack "$CAT_10" "10_performance_gaming_touch.prop" "10. Performance & Gaming"
append_pack "$CAT_11" "11_system_ux_oem.prop"        "11. System, UX & OEM"
append_pack "$CAT_12" "12_logging_telemetry.prop"    "12. Logging & Telemetry"

# ------------------------------------------------------------------------------
# 4. Build Targeted Overrides & Adjust Assembled Props for Renderer / Volume / Extras
# ------------------------------------------------------------------------------
OVERRIDES="$MODPATH/mars_overrides.conf"
{
    echo "# MARS-SOM-ANI v26.12 - Core Active Overrides"
    echo "af.resampler.quality=7"
    echo "persist.af.resampler.quality=7"
    echo "aaudio.mmap_policy=2"
    echo "aaudio.mmap_exclusive_policy=2"
    echo "persist.sys.fuse.passthrough.enable=true"
    echo "persist.traced.enable=0"
    echo "persist.sys.ssr.enable_ramdumps=0"
    echo "persist.vendor.sys.ssr.enable_ramdumps=0"
} > "$OVERRIDES"

# Helper to update or remove a prop in $BUILT_PROP cleanly
set_prop_in_file() {
    _k="$1"
    _v="$2"
    sed -i "/^${_k}=/d" "$BUILT_PROP"
    echo "${_k}=${_v}" >> "$BUILT_PROP"
}

remove_prop_in_file() {
    _k="$1"
    sed -i "/^${_k}=/d" "$BUILT_PROP"
}

# Renderer choice
case "$RENDERER" in
    1)
        ui_print "- Renderer: Vulkan (skiavk + skiavkthreaded)"
        set_prop_in_file "debug.hwui.renderer" "skiavk"
        set_prop_in_file "debug.renderengine.backend" "skiavkthreaded"
        echo "debug.hwui.renderer=skiavk" >> "$OVERRIDES"
        echo "debug.renderengine.backend=skiavkthreaded" >> "$OVERRIDES"
        ;;
    2)
        ui_print "- Renderer: OpenGL ES (skiagl + skiaglthreaded)"
        set_prop_in_file "debug.hwui.renderer" "skiagl"
        set_prop_in_file "debug.renderengine.backend" "skiaglthreaded"
        echo "debug.hwui.renderer=skiagl" >> "$OVERRIDES"
        echo "debug.renderengine.backend=skiaglthreaded" >> "$OVERRIDES"
        ;;
    3)
        ui_print "- Renderer: Keep ROM Default"
        remove_prop_in_file "debug.hwui.renderer"
        remove_prop_in_file "debug.renderengine.backend"
        ;;
esac

# Volume steps choice
case "$VOL_CHOICE" in
    1)
        ui_print "- Media Volume Steps: 30 (Default: 10)"
        set_prop_in_file "ro.config.media_vol_steps" "30"
        set_prop_in_file "ro.config.media_vol_default" "10"
        echo "ro.config.media_vol_steps=30" >> "$OVERRIDES"
        ;;
    2)
        ui_print "- Media Volume Steps: 50 (Default: 15)"
        set_prop_in_file "ro.config.media_vol_steps" "50"
        set_prop_in_file "ro.config.media_vol_default" "15"
        echo "ro.config.media_vol_steps=50" >> "$OVERRIDES"
        ;;
    3)
        ui_print "- Media Volume Steps: Keep ROM Default"
        remove_prop_in_file "ro.config.media_vol_steps"
        remove_prop_in_file "ro.config.media_vol_default"
        ;;
esac

# Optional extra tweaks
if [ "$OPT_SAFEMEDIA" = "1" ]; then
    echo "audio.safemedia.force=false" >> "$OVERRIDES"
    echo "audio.safemedia.csd.force=false" >> "$OVERRIDES"
else
    remove_prop_in_file "audio.safemedia.force"
    remove_prop_in_file "audio.safemedia.csd.force"
fi

if [ "$OPT_PHANTOM" = "1" ]; then
    echo "sys.fflag.override.settings_enable_monitor_phantom_procs=false" >> "$OVERRIDES"
    echo "persist.sys.fflag.override.settings_enable_monitor_phantom_procs=false" >> "$OVERRIDES"
else
    remove_prop_in_file "sys.fflag.override.settings_enable_monitor_phantom_procs"
    remove_prop_in_file "persist.sys.fflag.override.settings_enable_monitor_phantom_procs"
fi

if [ "$OPT_NOBOOTANIM" = "1" ]; then
    ui_print "  [+] Extra: Bootanimation disabled"
    set_prop_in_file "debug.sf.nobootanimation" "1"
    echo "debug.sf.nobootanimation=1" >> "$OVERRIDES"
fi

if [ "$OPT_FORCEDARK" = "1" ]; then
    ui_print "  [+] Extra: Global Force-Dark enabled"
    set_prop_in_file "debug.hwui.force_dark" "true"
    echo "debug.hwui.force_dark=true" >> "$OVERRIDES"
fi

# Append the 229 commented reference props at the bottom for easy user reference
if [ -f "$MODPATH/props/13_reference_commented_229.prop" ]; then
    cat "$MODPATH/props/13_reference_commented_229.prop" >> "$BUILT_PROP"
fi

ACTIVE_COUNT="$(grep -c '^[^#[:space:]].*=' "$BUILT_PROP" 2>/dev/null || echo 0)"

# ------------------------------------------------------------------------------
# 5. Finalize Deployment Mode
# ------------------------------------------------------------------------------
if [ "$INJECT_MODE" = "smart" ]; then
    mv -f "$BUILT_PROP" "$MODPATH/props_fill.prop"
    rm -f "$MODPATH/system.prop"
    MODE_LABEL="Smart Fill"
    ui_print "- Deployed in SMART NON-DESTRUCTIVE FILL mode ($ACTIVE_COUNT active props)."
    ui_print "- Stock OEM props remain untouched; unset gaps + core overrides apply on boot."
else
    mv -f "$BUILT_PROP" "$MODPATH/system.prop"
    rm -f "$MODPATH/props_fill.prop"
    rm -f "$OVERRIDES"
    MODE_LABEL="Direct system.prop"
    ui_print "- Deployed in FULL DIRECT INJECTION mode ($ACTIVE_COUNT active props)."
fi

# Update module.prop description with live install summary
sed -i "s|^description=.*|description=Miustones Android Restoration Software - Systemless on Memory - ANI [${MODE_LABEL}: ${ACTIVE_COUNT} active props]|" "$MODPATH/module.prop"

# Set clean executable permissions
chmod 0755 "$MODPATH/post-fs-data.sh" "$MODPATH/action.sh" 2>/dev/null

# Clean up repository / CI artifacts from installed module folder
rm -rf "$MODPATH/.github" "$MODPATH/META-INF" "$MODPATH/modules.json" "$MODPATH/CHANGELOG.md" "$MODPATH/.gitattributes" "$MODPATH/.gitignore" 2>/dev/null

ui_print "=================================================="
ui_print " MARS-SOM-ANI installation complete! Reboot now."
ui_print "=================================================="
