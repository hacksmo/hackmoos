#!/usr/bin/env bash
# HackMo OS (RM12A) — Fast Standalone Runtime Patch Installer (v1.0.0 -> v1.0.1)
# Fixes missing Weston/Wayland/swtcon/seatd runtime on retail Codex OS (e.g. 3.27.2.2 / 3.28.0.172)
# without re-downloading the 2 GB full image, and preserves /home/android, license.key, and stock root_b!
#
# Usage:
#   ./scripts/apply_runtime_patch.sh --patch ./hackmoos-v1.0.1-runtime-patch-rm12a.tar.gz.enc --pass "<KEY>" [--host 10.11.99.1]
set -euo pipefail

HOST="10.11.99.1"
PATCH_FILE=""
PASS_VAL=""
PASS_FILE=""
NO_REBOOT=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --host) HOST="$2"; shift 2 ;;
        --patch) PATCH_FILE="$2"; shift 2 ;;
        --pass) PASS_VAL="$2"; shift 2 ;;
        --pass-file) PASS_FILE="$2"; shift 2 ;;
        --no-reboot) NO_REBOOT=1; shift ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
done

[[ -n "$PATCH_FILE" && -f "$PATCH_FILE" ]] || { echo "ERROR: Specify --patch <hackmoos-v1.0.1-runtime-patch-rm12a.tar.gz.enc>" >&2; exit 2; }

IS_ENC=0
[[ "$PATCH_FILE" == *.enc || -n "$PASS_VAL" || -n "$PASS_FILE" ]] && IS_ENC=1
if [[ "$IS_ENC" == "1" ]]; then
    if [[ -n "$PASS_FILE" ]]; then
        PASS_VAL="$(tr -d '\r\n' < "$PASS_FILE")"
    elif [[ -z "$PASS_VAL" ]]; then
        read -r -s -p "Enter HackMo OS v1.0.1 decryption key: " PASS_VAL
        echo
    fi
    [[ -n "$PASS_VAL" ]] || { echo "ERROR: Encrypted patch requires --pass or --pass-file" >&2; exit 2; }
fi

echo "=== [1/4] Checking RM12A connectivity & hardware lock ==="
HW_INFO="$(ssh -o ConnectTimeout=8 "root@${HOST}" 'printf "MACH=%s\nROOT=%s\n" "$(cat /sys/devices/soc0/machine 2>/dev/null || echo UNKNOWN)" "$(/usr/sbin/rootdev 2>/dev/null || echo UNKNOWN)"')"
MACH="$(printf '%s\n' "$HW_INFO" | awk -F= '/^MACH=/{print $2}')"
ROOTDEV="$(printf '%s\n' "$HW_INFO" | awk -F= '/^ROOT=/{print $2}')"
echo "Machine: $MACH | Active root: $ROOTDEV"
[[ "$MACH" == "reMarkable Tatsu" ]] || { echo "SAFETY ABORT: Not RM12A ($MACH)" >&2; exit 1; }
[[ "$ROOTDEV" == "/dev/mmcblk0p2" || "$ROOTDEV" == "/dev/mmcblk0p3" ]] || { echo "SAFETY ABORT: Unexpected root ($ROOTDEV)" >&2; exit 1; }

echo "=== [2/4] Mounting root_a (/dev/mmcblk0p2) cleanly (root_b untouched) ==="
if [[ "$ROOTDEV" == "/dev/mmcblk0p3" ]]; then
    ssh "root@${HOST}" '
        set -e
        mkdir -p /mnt/paperdroid_a
        umount /mnt/paperdroid_a 2>/dev/null || true
        mount /dev/mmcblk0p2 /mnt/paperdroid_a
        [ -f /mnt/paperdroid_a/boot/fitImage.ahab ] || { echo "ERROR: root_a does not contain HackMo OS fitImage.ahab; use full image with flash_rm12a.sh." >&2; umount /mnt/paperdroid_a; exit 1; }
        AVAIL_MB="$(df -Pm /mnt/paperdroid_a | awk "NR==2{print \$4}")"
        echo "root_a free space: ${AVAIL_MB} MB"
        [ "${AVAIL_MB:-0}" -ge 100 ] || { echo "ERROR: Need >= 100 MB free on root_a (have ${AVAIL_MB} MB)." >&2; umount /mnt/paperdroid_a; exit 1; }
        rm -rf /mnt/paperdroid_a/usr/local/paperdroid-rt
    '
else
    ssh "root@${HOST}" '
        set -e
        systemctl stop rm-android.service 2>/dev/null || true
        killall weston seatd rm-android-display rm-touch-relay rm-android-hotkeyd 2>/dev/null || true
        sleep 1
        mount -o remount,rw /
        mkdir -p /mnt/paperdroid_a
        umount /mnt/paperdroid_a 2>/dev/null || true
        mount --bind / /mnt/paperdroid_a
        rm -rf /mnt/paperdroid_a/usr/local/paperdroid-rt
    '
fi

echo "=== [3/4] Streaming & decrypting runtime patch directly onto root_a ==="
if [[ "$IS_ENC" == "1" ]]; then
    printf '%s' "$PASS_VAL" | ssh "root@${HOST}" 'umask 077; cat > /tmp/.hm_rk'
    ssh "root@${HOST}" '
        set -e
        trap "rm -f /tmp/.hm_rk /tmp/.hm_dec_rc" EXIT
        rm -f /tmp/.hm_dec_rc
        ( openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -md sha256 -pass file:/tmp/.hm_rk; echo $? > /tmp/.hm_dec_rc ) \
            | tar -C /mnt/paperdroid_a -xzf -
        [ "$(cat /tmp/.hm_dec_rc 2>/dev/null || echo 1)" = "0" ] || { echo "ERROR: Wrong decryption key or corrupt patch!" >&2; exit 1; }
    ' < "$PATCH_FILE"
else
    ssh "root@${HOST}" 'tar -C /mnt/paperdroid_a -xzf -' < "$PATCH_FILE"
fi

echo "=== [4/4] Verifying runtime ELF closure & finalizing root_a ==="
ssh "root@${HOST}" 'sh -s' <<'EOF'
set -eu
R=/mnt/paperdroid_a
RT="$R/usr/local/paperdroid-rt"
for p in \
    usr/local/paperdroid-rt/bin/weston \
    usr/local/paperdroid-rt/bin/seatd \
    usr/local/paperdroid-rt/lib/ld-linux-aarch64.so.1 \
    usr/local/paperdroid-rt/lib/libwayland-client.so.0 \
    usr/local/paperdroid-rt/lib/libweston-15.so.0 \
    usr/local/paperdroid-rt/lib/libweston-15/swtcon-backend.so \
    usr/local/paperdroid-rt/lib/weston/kiosk-shell.so \
    usr/local/paperdroid-rt/lib/libcrypto.so.3 \
    usr/local/bin/rm-android-display \
    usr/local/bin/rm-android-start.sh \
    usr/local/bin/rm-license-check \
    etc/udev/rules.d/99-rm-no-weston-stylus.rules \
    etc/udev/rules.d/99-rm-android-uinput.rules \
    etc/paperdroid-version; do
    [ -e "$R/$p" ] || { echo "ERROR: Missing /$p" >&2; exit 1; }
done
for t in "$RT/bin/weston" "$RT/bin/seatd" "$R/usr/local/bin/rm-android-display" "$R/usr/local/bin/rm-license-check" "$R/usr/local/bin/rm-android-launch"; do
    OUT="$(LD_TRACE_LOADED_OBJECTS=1 "$RT/lib/ld-linux-aarch64.so.1" --inhibit-cache --library-path "$RT/lib" --inhibit-rpath "" "$t" 2>&1)"
    if echo "$OUT" | grep -q "not found"; then
        echo "ERROR: Missing lib in $t:" >&2; echo "$OUT" >&2; exit 1
    fi
done
chmod 755 "$R/usr/local/bin/"* "$RT/bin/"* "$RT/lib/ld-linux-aarch64.so.1" "$R/usr/local/lib/nft/nft" 2>/dev/null || true
if [ -f "$R/etc/group" ] && ! grep -q '^seat:' "$R/etc/group"; then
    SG=999; while cut -d: -f3 "$R/etc/group" | grep -qx "$SG"; do SG=$((SG-1)); done
    echo "seat:x:${SG}:weston" >> "$R/etc/group"
fi
if [ -f "$R/etc/group" ] && ! grep -q '^weston:' "$R/etc/group"; then
    WG=1000; while cut -d: -f3 "$R/etc/group" | grep -qx "$WG"; do WG=$((WG+1)); done
    echo "weston:x:${WG}:" >> "$R/etc/group"
else
    WG="$(awk -F: '$1=="weston"{print $3; exit}' "$R/etc/group" 2>/dev/null || echo 1000)"
fi
if [ -f "$R/etc/passwd" ] && ! grep -q '^weston:' "$R/etc/passwd"; then
    WU=1000; while cut -d: -f3 "$R/etc/passwd" | grep -qx "$WU"; do WU=$((WU+1)); done
    echo "weston:x:${WU}:${WG:-1000}::/home/weston:/bin/sh" >> "$R/etc/passwd"
fi
mkdir -p "$R/etc/systemd/system/multi-user.target.wants"
rm -f "$R/etc/systemd/system/multi-user.target.wants/xochitl.service"
ln -sf /etc/systemd/system/rm-android.service "$R/etc/systemd/system/multi-user.target.wants/rm-android.service"
for u in xochitl.service swupdate.service swupdate.socket update-engine.service memfaultd.service; do
    ln -sf /dev/null "$R/etc/systemd/system/$u"
done
echo "Installed version: $(cat "$R/etc/paperdroid-version")"
sync
umount "$R" && rmdir "$R" 2>/dev/null || true
echo "PATCH_VERIFIED_OK"
EOF

if [[ "$NO_REBOOT" == "0" ]]; then
    if [[ "$ROOTDEV" == "/dev/mmcblk0p3" ]]; then
        echo "Switching boot slot to root_a and rebooting..."
        ssh "root@${HOST}" '/usr/sbin/rootdev --switch && sync && reboot' || true
    else
        echo "Rebooting root_a..."
        ssh "root@${HOST}" 'mount -o remount,ro / 2>/dev/null || true; sync && reboot' || true
    fi
fi
echo "Done! Stock root_b was NOT modified."
