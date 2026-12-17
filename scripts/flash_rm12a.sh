#!/usr/bin/env bash
# HackMo OS (RM12A) — Safe Dual-Slot Flasher with Mandatory Pre-Flash Native Backup
# Supports encrypted (.tar.gz.enc, AES-256-CBC + PBKDF2-HMAC-SHA256 600k, Encrypt-then-Sign)
# decrypted streaming directly on RM12A (plaintext 2 GB archive NEVER touches the PC disk,
# and works natively on macOS/LibreSSL, Windows Git Bash, and Linux with zero extra deps).
# Stock root_b (/dev/mmcblk0p3) is STRICTLY READ-ONLY and NEVER modified!
#
# Usage:
#   ./scripts/flash_rm12a.sh --bundle ./hackmoos-v1.0.1-rm12a-full.tar.gz.enc --pass "<KEY>" [--host 10.11.99.1] [--license ./license.key]
#   ./scripts/flash_rm12a.sh --rollback [--host 10.11.99.1]
set -euo pipefail

HOST="10.11.99.1"
BUNDLE_FILE=""
BUNDLE_DIR=""
LICENSE_FILE=""
PASS_VAL=""
PASS_FILE=""
SUMS_FILE=""
DRY_RUN=0
ROLLBACK=0
ACTIVATE_ONLY=0
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PUB_KEY="$REPO_ROOT/keys/paperpure-ed25519-public.pem"

sha256_file() {
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    elif command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    else
        python3 -c 'import hashlib,sys; h=hashlib.sha256(); f=open(sys.argv[1],"rb"); [h.update(c) for c in iter(lambda:f.read(1048576),b"")]; print(h.hexdigest())' "$1"
    fi
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --host) HOST="$2"; shift 2 ;;
        --bundle) BUNDLE_FILE="$2"; shift 2 ;;
        --bundle-dir) BUNDLE_DIR="$2"; shift 2 ;;
        --license) LICENSE_FILE="$2"; shift 2 ;;
        --pass) PASS_VAL="$2"; shift 2 ;;
        --pass-file) PASS_FILE="$2"; shift 2 ;;
        --sums) SUMS_FILE="$2"; shift 2 ;;
        --dry-run) DRY_RUN=1; shift ;;
        --rollback) ROLLBACK=1; shift ;;
        --activate-only) ACTIVATE_ONLY=1; shift ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
done

if [[ "$ROLLBACK" == "1" ]]; then
    echo "=== Rolling back to stock reMarkable OS (root_b /dev/mmcblk0p3) ==="
    ROOTDEV="$(ssh -o ConnectTimeout=8 "root@${HOST}" '/usr/sbin/rootdev')"
    if [[ "$ROOTDEV" == "/dev/mmcblk0p3" ]]; then
        echo "Already booted on stock root_b (/dev/mmcblk0p3)."
        exit 0
    fi
    ssh "root@${HOST}" '/usr/sbin/rootdev --switch && sync && reboot' || true
    echo "Switched back to stock root_b (/dev/mmcblk0p3) and rebooting."
    exit 0
fi

if [[ "$ACTIVATE_ONLY" == "1" ]]; then
    [[ -n "$LICENSE_FILE" ]] || { echo "ERROR: --activate-only requires --license <key-or-file>" >&2; exit 2; }
    if [[ -f "$LICENSE_FILE" ]]; then
        scp -q "$LICENSE_FILE" "root@${HOST}:/home/android/license.key"
    else
        printf '%s\n' "$LICENSE_FILE" | ssh "root@${HOST}" 'mkdir -p /home/android && cat > /home/android/license.key'
    fi
    ssh "root@${HOST}" '/usr/local/bin/rm-license-check /home/android/license.key && /usr/local/bin/rm-android-display --check-license /home/android/license.key'
    echo "OK: License activated!"
    exit 0
fi

MERGED_TAR=""
if [[ -n "$BUNDLE_FILE" ]]; then
    [[ -f "$BUNDLE_FILE" ]] || { echo "ERROR: Bundle file not found: $BUNDLE_FILE" >&2; exit 2; }
    MERGED_TAR="$BUNDLE_FILE"
    echo "=== [1/6] Checking HackMo OS bundle: $MERGED_TAR ==="
elif [[ -n "$BUNDLE_DIR" && -d "$BUNDLE_DIR" ]]; then
    echo "=== [1/6] Verifying split volumes & merging HackMo OS bundle ==="
    MERGED_TAR="/tmp/hackmoos-merged-$$.tar.gz"
    trap 'rm -f "$MERGED_TAR"' EXIT
    cat "$BUNDLE_DIR"/*.tar.gz.part* > "$MERGED_TAR"
else
    echo "ERROR: Please specify --bundle <hackmoos-*.tar.gz.enc> (or --bundle-dir <dir>)" >&2
    exit 2
fi

BUNDLE_BASE="$(basename "$MERGED_TAR")"
ACTUAL_SHA="$(sha256_file "$MERGED_TAR")"
echo "SHA-256 ($BUNDLE_BASE): $ACTUAL_SHA"

# Auto-discover sibling SHA256SUMS-hackmoos if not supplied
if [[ -z "$SUMS_FILE" ]]; then
    CAND="$(dirname "$MERGED_TAR")/SHA256SUMS-hackmoos"
    [[ -f "$CAND" ]] && SUMS_FILE="$CAND"
fi

IS_ENCRYPTED=0
if [[ "$MERGED_TAR" == *.enc ]] || [[ -n "$PASS_VAL" ]] || [[ -n "$PASS_FILE" ]]; then
    IS_ENCRYPTED=1
fi

if [[ "$IS_ENCRYPTED" == "1" ]]; then
    if [[ -n "$PASS_FILE" ]]; then
        [[ -f "$PASS_FILE" ]] || { echo "ERROR: Passphrase file not found: $PASS_FILE" >&2; exit 2; }
        PASS_VAL="$(tr -d '\r\n' < "$PASS_FILE")"
    elif [[ -z "$PASS_VAL" ]]; then
        read -r -s -p "Enter HackMo OS release decryption key: " PASS_VAL
        echo
    fi
    [[ -n "$PASS_VAL" ]] || { echo "ERROR: Encrypted bundle requires --pass or --pass-file" >&2; exit 2; }
fi

echo "=== [2/6] Checking RM12A SSH connectivity, hardware lock & A/B slot safety ==="
HW_INFO="$(ssh -o ConnectTimeout=8 "root@${HOST}" 'printf "MACH=%s\nROOT=%s\n" "$(cat /sys/devices/soc0/machine 2>/dev/null || echo UNKNOWN)" "$(/usr/sbin/rootdev 2>/dev/null || echo UNKNOWN)"')"
MACH="$(printf '%s\n' "$HW_INFO" | awk -F= '/^MACH=/{print $2}')"
ROOTDEV="$(printf '%s\n' "$HW_INFO" | awk -F= '/^ROOT=/{print $2}')"
echo "Machine: $MACH | Active root: $ROOTDEV"
if [[ "$MACH" != "reMarkable Tatsu" ]]; then
    echo "SAFETY ABORT: Hardware lock failed! Expected 'reMarkable Tatsu' (RM12A), got '$MACH'." >&2
    exit 1
fi
if [[ "$ROOTDEV" != "/dev/mmcblk0p2" && "$ROOTDEV" != "/dev/mmcblk0p3" ]]; then
    echo "SAFETY ABORT: Unexpected root partition '$ROOTDEV'!" >&2
    exit 1
fi

# Verify Encrypt-then-Sign SHA256SUMS + Ed25519 signature (via RM12A OpenSSL 3) when present
if [[ -n "$SUMS_FILE" && -f "$SUMS_FILE" ]]; then
    EXPECTED_SHA="$(awk -v f="$BUNDLE_BASE" '$2==f || $2=="*"f {print $1; exit}' "$SUMS_FILE")"
    if [[ -n "$EXPECTED_SHA" && "$EXPECTED_SHA" != "$ACTUAL_SHA" ]]; then
        echo "SAFETY ABORT: SHA-256 mismatch! expected=$EXPECTED_SHA actual=$ACTUAL_SHA" >&2
        exit 1
    fi
    if [[ -f "${SUMS_FILE}.sig" && -f "$PUB_KEY" ]]; then
        scp -q "$SUMS_FILE" "${SUMS_FILE}.sig" "$PUB_KEY" "root@${HOST}:/tmp/"
        ssh "root@${HOST}" '
            set -e
            OBIN=/usr/local/paperdroid-rt/bin/openssl; [ -x "$OBIN" ] || OBIN=openssl
            "$OBIN" pkeyutl -verify -pubin -inkey "/tmp/'"$(basename "$PUB_KEY")"'" -rawin \
                -in "/tmp/'"$(basename "$SUMS_FILE")"'" -sigfile "/tmp/'"$(basename "$SUMS_FILE")'.sig" >/dev/null
            rm -f "/tmp/'"$(basename "$PUB_KEY")"'" "/tmp/'"$(basename "$SUMS_FILE")"'" "/tmp/'"$(basename "$SUMS_FILE")'.sig"
        '
        echo "OK: SHA-256 + Ed25519 bundle signature verified!"
    else
        echo "OK: SHA-256 matched $SUMS_FILE"
    fi
fi

DEVICE_ID="$("$SCRIPT_DIR/get_device_id.sh" "root@${HOST}" | awk -F= '/^DEVICE_ID=/{print $2}')"
echo "Target Hardware Device ID: ${DEVICE_ID:-UNKNOWN}"

echo "=== [3/6] Mandatory Pre-Flash Native OS Backup (to local computer) ==="
BACKUP_DIR="$HOME/hackmoos-backup-${DEVICE_ID:-RM12A}-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
ssh "root@${HOST}" 'tar -czf - \
    /etc/machine-id \
    /etc/wpa_supplicant* \
    /home/root/.ssh \
    /home/root/.config/remarkable \
    /home/root/.local/share/remarkable/xochitl 2>/dev/null || true' \
    > "$BACKUP_DIR/stock-user-data-backup.tar.gz"
printf '%s  stock-user-data-backup.tar.gz\n' "$(sha256_file "$BACKUP_DIR/stock-user-data-backup.tar.gz")" > "$BACKUP_DIR/SHA256SUMS"
echo "OK: Stock user notes & system configs backed up to: $BACKUP_DIR"

if [[ "$DRY_RUN" == "1" ]]; then
    echo "DRY-RUN complete. No files were written to the tablet."
    exit 0
fi

stream_extract_to() {
    local target_dir="$1"
    if [[ "$IS_ENCRYPTED" == "1" ]]; then
        printf '%s' "$PASS_VAL" | ssh "root@${HOST}" 'umask 077; cat > /tmp/.hm_rk'
        ssh "root@${HOST}" '
            set -e
            trap "rm -f /tmp/.hm_rk /tmp/.hm_dec_rc" EXIT
            rm -f /tmp/.hm_dec_rc
            OBIN=/usr/local/paperdroid-rt/bin/openssl; [ -x "$OBIN" ] || OBIN=openssl
            ( "$OBIN" enc -d -aes-256-cbc -pbkdf2 -iter 600000 -md sha256 -pass file:/tmp/.hm_rk; echo $? > /tmp/.hm_dec_rc ) \
                | tar -C "'"$target_dir"'" -xzf -
            RC="$(cat /tmp/.hm_dec_rc 2>/dev/null || echo 1)"
            if [ "$RC" != "0" ]; then
                echo "ERROR: Decryption failed (wrong key or corrupted .enc bundle, rc=$RC)!" >&2
                exit 1
            fi
        ' < "$MERGED_TAR"
    else
        ssh "root@${HOST}" 'tar -C "'"$target_dir"'" -xzf -' < "$MERGED_TAR"
    fi
}

echo "=== [4/6] Streaming HackMo OS onto root_a (/dev/mmcblk0p2) ==="
if [[ "$ROOTDEV" == "/dev/mmcblk0p3" ]]; then
    echo "Booted on stock root_b (/dev/mmcblk0p3). Mounting inactive slot root_a (/dev/mmcblk0p2)..."
    ssh "root@${HOST}" '
        set -e
        mkdir -p /mnt/paperdroid_a
        umount /mnt/paperdroid_a/home 2>/dev/null || true
        umount /mnt/paperdroid_a 2>/dev/null || true
        mount /dev/mmcblk0p2 /mnt/paperdroid_a
        AVAIL_MB="$(df -Pm /mnt/paperdroid_a | awk "NR==2{print \$4}")"
        echo "root_a free space: ${AVAIL_MB} MB"
        if [ "${AVAIL_MB:-0}" -lt 220 ]; then
            echo "SAFETY ABORT: root_a has only ${AVAIL_MB} MB free (need >= 220 MB)." >&2
            umount /mnt/paperdroid_a; exit 1
        fi
        mkdir -p /mnt/paperdroid_a/home
        mount --bind /home /mnt/paperdroid_a/home
        rm -f /mnt/paperdroid_a/boot/fitImage.ahab
        rm -rf /mnt/paperdroid_a/usr/local/paperdroid-rt
    '
    stream_extract_to "/mnt/paperdroid_a"
    ssh "root@${HOST}" 'sh -s' <<'REMOTE_VERIFY'
set -eu
R=/mnt/paperdroid_a
RT="$R/usr/local/paperdroid-rt"
# Mandatory pre-switch integrity assertions (kernel + isolated Wayland/Weston runtime + udev + binaries)
[ -f "$R/boot/fitImage.ahab" ] && [ ! -L "$R/boot/fitImage.ahab" ]
for p in \
    lib/modules/6.12.49-tatsu-android/kernel/drivers/usb/chipidea/ci_hdrc_imx.ko.zst \
    lib/modules/6.12.49-tatsu-android/kernel/3rdparty/nxp-iw61x-driver/drivers/net/wireless/nxp/iw61x/wlan_src/iw61x_sdw61x.ko.zst \
    usr/local/paperdroid-rt/bin/weston \
    usr/local/paperdroid-rt/bin/seatd \
    usr/local/paperdroid-rt/bin/openssl \
    usr/local/paperdroid-rt/lib/ld-linux-aarch64.so.1 \
    usr/local/paperdroid-rt/lib/libc.so.6 \
    usr/local/paperdroid-rt/lib/libwayland-client.so.0 \
    usr/local/paperdroid-rt/lib/libcairo.so.2 \
    usr/local/paperdroid-rt/lib/libweston-15.so.0 \
    usr/local/paperdroid-rt/lib/libweston-15/swtcon-backend.so \
    usr/local/paperdroid-rt/lib/weston/kiosk-shell.so \
    usr/local/paperdroid-rt/lib/libcrypto.so.3 \
    usr/local/paperdroid-rt/lib/libQt6Core.so.6 \
    usr/local/paperdroid-rt/lib/libQt6Gui.so.6 \
    usr/local/paperdroid-rt/etc/xdg/weston/weston.ini \
    usr/local/paperdroid-rt/share/xkeyboard-config-2/rules/evdev \
    usr/local/bin/rm-android-display \
    usr/local/bin/rm-android-start.sh \
    usr/local/bin/rm-android-launch \
    usr/local/bin/rm-touch-relay \
    usr/local/bin/rm-android-hotkeyd \
    usr/local/bin/rm-license-check \
    usr/local/bin/rm-paperstore-watch.sh \
    usr/local/bin/rm-ota-update.sh \
    etc/udev/rules.d/99-rm-no-weston-stylus.rules \
    etc/udev/rules.d/99-rm-android-uinput.rules \
    etc/paperdroid-ota-pub.pem \
    etc/paperdroid-version; do
    if [ ! -e "$R/$p" ] && [ ! -L "$R/$p" ]; then
        echo "SAFETY ABORT: Missing required file on root_a: /$p" >&2
        exit 1
    fi
done
[ -f /home/root/.fonts/HarmonyOS_SansSC_Regular.ttf ]
[ -d /home/android/rootfs/system ]

# On-device dynamic linker closure check (zero missing shared libs before switching boot slot!)
for t in "$RT/bin/weston" "$RT/bin/seatd" "$R/usr/local/bin/rm-android-display" "$R/usr/local/bin/rm-license-check" "$R/usr/local/bin/rm-android-launch" "$R/usr/local/bin/rm-touch-relay"; do
    OUT="$(LD_TRACE_LOADED_OBJECTS=1 "$RT/lib/ld-linux-aarch64.so.1" --inhibit-cache --library-path "$RT/lib" --inhibit-rpath "" "$t" 2>&1)"
    if echo "$OUT" | grep -q "not found"; then
        echo "SAFETY ABORT: Unresolved library in $t:" >&2
        echo "$OUT" >&2
        exit 1
    fi
done
echo "OK: All critical files and isolated runtime ELF dependencies verified!"

chmod 755 "$R/usr/local/bin/"* "$RT/bin/"* "$RT/lib/ld-linux-aarch64.so.1" "$R/usr/local/lib/nft/nft" 2>/dev/null || true
mkdir -p /home/android/data /home/android/logs

# Ensure seat/weston group & user exist on root_a (append ONLY if missing; avoid GID/UID collision; never overwrite shadow/passwd!)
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

# Disable & mask stock xochitl + stock OTA daemons on root_a ONLY (root_b remains 100% untouched!)
rm -f "$R/etc/systemd/system/multi-user.target.wants/xochitl.service" \
      "$R/etc/systemd/system/multi-user.target.wants/memfaultd.service" \
      "$R/etc/systemd/system/multi-user.target.wants/swupdate.service" \
      "$R/etc/systemd/system/multi-user.target.wants/update-engine.service"
mkdir -p "$R/etc/systemd/system/multi-user.target.wants"
ln -sf /etc/systemd/system/rm-android.service "$R/etc/systemd/system/multi-user.target.wants/rm-android.service"
for u in xochitl.service swupdate.service swupdate.socket update-engine.service memfaultd.service; do
    ln -sf /dev/null "$R/etc/systemd/system/$u"
done
rm -f /home/android/.setup_done
sync
umount "$R/home"
umount "$R"
rmdir "$R" 2>/dev/null || true
REMOTE_VERIFY
else
    echo "Booted on root_a (/dev/mmcblk0p2). Updating via raw bind-mount (persists /etc past overlayfs)..."
    ssh "root@${HOST}" '
        set -e
        [ "$(/usr/sbin/rootdev)" = "/dev/mmcblk0p2" ] || exit 1
        systemctl stop rm-android.service 2>/dev/null || true
        killall weston seatd rm-android-display rm-touch-relay rm-android-hotkeyd 2>/dev/null || true
        sleep 1
        mount -o remount,rw /
        mkdir -p /mnt/paperdroid_raw
        umount /mnt/paperdroid_raw/home 2>/dev/null || true
        umount /mnt/paperdroid_raw 2>/dev/null || true
        mount --bind / /mnt/paperdroid_raw
        mount --bind /home /mnt/paperdroid_raw/home
        [ -L /mnt/paperdroid_raw/boot/fitImage.ahab ] && rm -f /mnt/paperdroid_raw/boot/fitImage.ahab || true
        rm -rf /mnt/paperdroid_raw/usr/local/paperdroid-rt
    '
    stream_extract_to "/mnt/paperdroid_raw"
    ssh "root@${HOST}" '
        set -eu
        R=/mnt/paperdroid_raw
        chmod 755 "$R/usr/local/bin/"* "$R/usr/local/paperdroid-rt/bin/"* "$R/usr/local/paperdroid-rt/lib/ld-linux-aarch64.so.1" "$R/usr/local/lib/nft/nft" 2>/dev/null || true
        mkdir -p "$R/etc/systemd/system/multi-user.target.wants"
        ln -sf /etc/systemd/system/rm-android.service "$R/etc/systemd/system/multi-user.target.wants/rm-android.service"
        for u in xochitl.service swupdate.service swupdate.socket update-engine.service memfaultd.service; do
            ln -sf /dev/null "$R/etc/systemd/system/$u"
        done
        rm -f /home/android/.setup_done
        sync
        umount "$R/home"
        umount "$R"
        rmdir "$R" 2>/dev/null || true
        mount -o remount,ro / 2>/dev/null || true
    '
fi

if [[ -n "$LICENSE_FILE" ]]; then
    echo "=== [5/6] Installing hardware-bound license key ==="
    if [[ -f "$LICENSE_FILE" ]]; then
        scp -q "$LICENSE_FILE" "root@${HOST}:/home/android/license.key"
    else
        printf '%s\n' "$LICENSE_FILE" | ssh "root@${HOST}" 'mkdir -p /home/android && cat > /home/android/license.key'
    fi
    if [[ "$ROOTDEV" == "/dev/mmcblk0p3" ]]; then
        ssh "root@${HOST}" '
            set -e
            mkdir -p /mnt/paperdroid_a
            mount -o ro /dev/mmcblk0p2 /mnt/paperdroid_a
            RT=/mnt/paperdroid_a/usr/local/paperdroid-rt
            "$RT/lib/ld-linux-aarch64.so.1" --inhibit-cache --library-path "$RT/lib" --inhibit-rpath "" /mnt/paperdroid_a/usr/local/bin/rm-license-check /home/android/license.key
            umount /mnt/paperdroid_a && rmdir /mnt/paperdroid_a
        '
    else
        ssh "root@${HOST}" '/usr/local/bin/rm-license-check /home/android/license.key'
    fi
else
    echo "=== [5/6] No --license provided: tablet will boot into HackMo OS Activation Screen ==="
    echo "    Send your Device ID (${DEVICE_ID:-UNKNOWN}) via https://www.hackmo.net or WeChat (hackmolab / shuimo5918) to obtain your license key."
fi

echo "=== [6/6] Switching boot slot (if needed) & rebooting into HackMo OS ==="
if [[ "$ROOTDEV" == "/dev/mmcblk0p3" ]]; then
    ssh "root@${HOST}" '/usr/sbin/rootdev --switch && sync && reboot' || true
else
    ssh "root@${HOST}" 'sync && reboot' || true
fi
echo "Done! Stock OS remains untouched on root_b (/dev/mmcblk0p3) and stock notes are backed up in $BACKUP_DIR."
