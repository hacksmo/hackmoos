#!/usr/bin/env bash
# HACKMO PaperPure OS — Read Immutable RM12A Hardware Device ID & Pre-Flight Check
# Usage: ./scripts/get_device_id.sh [root@10.11.99.1]

set -euo pipefail

HOST="${1:-root@10.11.99.1}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== HACKMO PaperPure OS · 设备硬件核验与设备码读取 ==="
echo "目标设备: ${HOST}"

RAW="$(ssh -o ConnectTimeout=6 -o BatchMode=no "${HOST}" '
set -e
MACHINE="$(cat /sys/devices/soc0/machine 2>/dev/null || true)"
SOC_ID="$(cat /sys/devices/soc0/soc_id 2>/dev/null || true)"
SOC_SER="$(cat /sys/devices/soc0/serial_number 2>/dev/null || true)"
EMMC_CID="$(cat /sys/block/mmcblk0/device/cid 2>/dev/null || true)"
ROOTDEV="$(/usr/sbin/rootdev 2>/dev/null || true)"
BAT="$(cat /sys/class/power_supply/max77818_battery/capacity 2>/dev/null || echo -1)"
HOME_FREE_KB="$(df -Pk /home 2>/dev/null | awk "NR==2{print \$4}" || echo 0)"
printf "MACHINE=%s\nSOC_ID=%s\nSOC_SER=%s\nEMMC_CID=%s\nROOTDEV=%s\nBAT=%s\nHOME_FREE_KB=%s\n" \
    "$MACHINE" "$SOC_ID" "$SOC_SER" "$EMMC_CID" "$ROOTDEV" "$BAT" "$HOME_FREE_KB"
')"

MACHINE="$(printf '%s\n' "$RAW" | awk -F= '$1=="MACHINE"{print $2}')"
SOC_ID="$(printf '%s\n' "$RAW" | awk -F= '$1=="SOC_ID"{print $2}')"
SOC_SER="$(printf '%s\n' "$RAW" | awk -F= '$1=="SOC_SER"{print $2}')"
EMMC_CID="$(printf '%s\n' "$RAW" | awk -F= '$1=="EMMC_CID"{print $2}')"
ROOTDEV="$(printf '%s\n' "$RAW" | awk -F= '$1=="ROOTDEV"{print $2}')"
BAT="$(printf '%s\n' "$RAW" | awk -F= '$1=="BAT"{print $2}')"
HOME_FREE_KB="$(printf '%s\n' "$RAW" | awk -F= '$1=="HOME_FREE_KB"{print $2}')"

if [ "${MACHINE}" != "reMarkable Tatsu" ] || [ "${SOC_ID}" != "i.MX93" ]; then
    echo ""
    echo "[ABORT] 机型不匹配！本刷机包仅支持 reMarkable Paper Pure (RM12A / reMarkable Tatsu / i.MX93)。" >&2
    echo "        检测到: machine='${MACHINE}', soc_id='${SOC_ID}'" >&2
    echo "        严禁继续刷机，以防设备变砖！" >&2
    exit 10
fi

if [ -z "${SOC_SER}" ] || [ -z "${EMMC_CID}" ]; then
    echo "[ABORT] 无法读取 SoC / eMMC 硬件序列号，请确认已以 root 权限通过 USB SSH 连接。" >&2
    exit 11
fi

DEVICE_ID="$(python3 -c '
import sys
sys.path.insert(0, sys.argv[1])
import verify_license
print(verify_license.compute_device_id(sys.argv[2], sys.argv[3]))
' "${SCRIPT_DIR}" "${SOC_SER}" "${EMMC_CID}")"

HOME_FREE_GB="$(python3 -c "print(f'{int(${HOME_FREE_KB:-0}) / (1024*1024):.1f}')")"

echo ""
echo "--------------------------------------------------------"
echo "硬件型号   : ${MACHINE} (${SOC_ID})  [PASS]"
echo "当前启动槽 : ${ROOTDEV}"
echo "当前电量   : ${BAT}%"
echo "/home 可用 : ${HOME_FREE_GB} GB"
echo "--------------------------------------------------------"
echo "本机唯一设备码（请复制发给作者获取一机一码激活码）："
echo ""
echo "    ${DEVICE_ID}"
echo ""
echo "--------------------------------------------------------"
if [ "${BAT}" -ge 0 ] && [ "${BAT}" -lt 40 ]; then
    echo "[WARN] 当前电量低于 40%，正式刷机前请先充电至 40% 以上。"
fi
