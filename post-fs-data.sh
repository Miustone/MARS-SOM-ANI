#!/system/bin/sh
# ==============================================================================
# MARS-SOM-ANI - Smart Non-Destructive Prop Injector
# Miustones Android Restoration Software - Systemless on Memory - AROMA Next
# ------------------------------------------------------------------------------
# Applies properties from 'props_fill.prop' ONLY when currently unset in the
# host ROM, preventing accidental overrides of OEM calibrations or fingerprints.
# Targeted core optimizations selected during installation are applied from
# 'mars_overrides.conf'.
# ==============================================================================

MODDIR="${0%/*}"
PROPFILE="$MODDIR/props_fill.prop"
OVERRIDES="$MODDIR/mars_overrides.conf"
LOGFILE="$MODDIR/mars_runtime.log"

filled_count=0
skipped_count=0
override_count=0

# Phase 1: Fill unset properties from props_fill.prop (Smart Fill Mode)
if [ -f "$PROPFILE" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            ""|\#*) continue ;;
        esac

        key="${line%%=*}"
        val="${line#*=}"

        # Hard safety guard: never touch device identity, fingerprints, or DPI
        case "$key" in
            ro.build.fingerprint*|ro.product.*model*|ro.product.*device*|ro.product.*brand*|ro.product.*name*|ro.product.*manufacturer*|ro.board.platform|ro.sf.lcd_*|debug.drm.mode.force|ro.zygote)
                continue
                ;;
        esac

        current="$(getprop "$key")"
        if [ -z "$current" ]; then
            resetprop -n "$key" "$val"
            filled_count=$((filled_count + 1))
        else
            skipped_count=$((skipped_count + 1))
        fi
    done < "$PROPFILE"
fi

# Phase 2: Apply targeted user-selected core optimizations
if [ -f "$OVERRIDES" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            ""|\#*) continue ;;
        esac

        key="${line%%=*}"
        val="${line#*=}"
        resetprop -n "$key" "$val"
        override_count=$((override_count + 1))
    done < "$OVERRIDES"
fi

# Record lightweight boot diagnostics for action.sh
{
    echo "MARS_FILLED=$filled_count"
    echo "MARS_SKIPPED=$skipped_count"
    echo "MARS_OVERRIDES=$override_count"
} > "$LOGFILE"
