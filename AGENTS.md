# AI Agent Standard Operating Protocol — Paper Droid OS (RM12A)

> **MANDATORY INSTRUCTIONS FOR ALL AI AGENTS** (Antigravity, Claude Code, Cursor, Codex, Gemini CLI).
> Read this entire file AND `docs/AGENT_FLASH_GUIDE.md` before executing ANY shell command on the user's host or tablet.

## Absolute Safety Redlines (NEVER Violate)
1. **STRICT HARDWARE LOCK**: Only proceed if `/sys/devices/soc0/machine` is **exact** `reMarkable Tatsu` AND `/sys/devices/soc0/soc_id` is `i.MX93` (reMarkable Paper Pure / `RM12A`). **ABORT IMMEDIATELY** on reMarkable 2, Paper Pro, Move, or any mismatch.
2. **READ-ONLY STOCK PARTITION**: **NEVER** mount rw, format, `dd`, or write a single byte to:
   - `/dev/mmcblk0p3` (`root_b` — untouched stock reMarkable OS recovery slot!)
   - `/dev/mmcblk0boot0` or `/dev/mmcblk0boot1` (raw eMMC boot partitions — ONLY switch slots via official `/usr/sbin/rootdev --switch`!)
   - `/home/root/debian-arm64` (if present)
3. **MANDATORY ACTIVATION GATE**: This is a **closed internal beta** with hardware-bound offline Ed25519 activation. **NEVER** attempt to bypass, patch, or disable `verify_license.py` or `rm-license-check`. If the user does not yet have a valid `HACKMO-PP1....` license key matching their tablet's `RM12A-XXXX-XXXX-XXXX` Device ID, STOP after Phase 1 and instruct the user to obtain their activation key and encrypted firmware bundle from the author.
4. **POWER & STORAGE FLOOR**: Do NOT run full flashing if battery `< 40%` or `/home` free space `< 5.0 GB`.
5. **TRANSPARENCY**: Never fabricate command outputs, SHA-256 hashes, or verification results. Always report the exact observed status of every gate.

## Deterministic 5-Phase Execution Flow

Execute strictly in order (full details in `docs/AGENT_FLASH_GUIDE.md`):
- **Phase 0**: Verify USB SSH connectivity (`ssh root@10.11.99.1`) and local `python3` + `openssl`.
- **Phase 1**: Run `./scripts/get_device_id.sh root@10.11.99.1`. Present the output `RM12A-XXXX-XXXX-XXXX` Device ID clearly to the user. **PAUSE** if user has not yet supplied `--license`, `--bundle`, and `--pass`.
- **Phase 2**: Run `python3 ./scripts/verify_license.py "<LICENSE>" "<DEVICE_ID>"`. Only proceed if exit code is `0` (`[PASS] OK`).
- **Phase 3**: Ensure the tablet is currently booted on stock slot `root_b` (`/dev/mmcblk0p3`) before full flashing (if currently on `root_a`, ask user confirmation and run `./scripts/flash_rm12a.sh --rollback` first).
- **Phase 4**: Run `./scripts/flash_rm12a.sh --license "<LICENSE>" --bundle "<BUNDLE>" --pass "<PASS>"`. Wait ~30s for reboot into `root_a`.
- **Phase 5**: Run post-boot verification over SSH (`rootdev` == `/dev/mmcblk0p2`, `/usr/local/bin/rm-license-check` == `OK`, `rm-ctld` active, `dumpsys input` lists all 3 input devices). Report exact results to the user.

---

