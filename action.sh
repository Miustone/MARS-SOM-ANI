#!/system/bin/sh
# ==============================================================================
# MARS-SOM-ANI - Live Status & Verification Action (Magisk / KernelSU / APatch)
# ==============================================================================

MODDIR="${0%/*}"
LOGFILE="$MODDIR/mars_runtime.log"

echo "=================================================="
echo " MARS-SOM-ANI v26.12 - Live Runtime Diagnostics"
echo "=================================================="

if [ -f "$MODDIR/props_fill.prop" ]; then
    echo "Mode             : Smart Non-Destructive Fill"
    total_props="$(grep -c '^[^#[:space:]].*=' "$MODDIR/props_fill.prop" 2>/dev/null || echo 0)"
    echo "Configured Props : $total_props"
elif [ -f "$MODDIR/system.prop" ]; then
    echo "Mode             : Full Direct Injection (system.prop)"
    total_props="$(grep -c '^[^#[:space:]].*=' "$MODDIR/system.prop" 2>/dev/null || echo 0)"
    echo "Configured Props : $total_props"
else
    echo "Mode             : Unknown (no prop payload found)"
fi

if [ -f "$LOGFILE" ]; then
    . "$LOGFILE"
    echo "Boot Stats       : Filled=$MARS_FILLED | Stock Kept=$MARS_SKIPPED | Overrides=$MARS_OVERRIDES"
fi

echo "--------------------------------------------------"
echo "Key Active System Properties:"
echo "  af.resampler.quality          = $(getprop af.resampler.quality)"
echo "  aaudio.mmap_policy            = $(getprop aaudio.mmap_policy)"
echo "  audio.safemedia.force         = $(getprop audio.safemedia.force)"
echo "  ro.config.media_vol_steps     = $(getprop ro.config.media_vol_steps)"
echo "  debug.hwui.renderer           = $(getprop debug.hwui.renderer)"
echo "  debug.renderengine.backend    = $(getprop debug.renderengine.backend)"
echo "  ro.audio.spatializer_enabled  = $(getprop ro.audio.spatializer_enabled)"
echo "  persist.sys.fuse.passthrough  = $(getprop persist.sys.fuse.passthrough.enable)"
echo "  phantom_procs_monitor         = $(getprop sys.fflag.override.settings_enable_monitor_phantom_procs)"
echo "  persist.traced.enable         = $(getprop persist.traced.enable)"
echo "  ro.product.model (untouched)  = $(getprop ro.product.model)"
echo "=================================================="
echo "Reference archive (229 commented keys): $MODDIR/props/13_reference_commented_229.prop"
