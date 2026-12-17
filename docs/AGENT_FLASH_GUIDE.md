# AI Agent 自动化刷机执行手册（内部测试版）

> 本文档面向 **AI Coding Agents**（Antigravity / Claude Code / Cursor / Codex / Gemini CLI）以及希望了解每一步底层动作的高级内测用户。

---

## 0. 架构原理与无损双槽位说明

reMarkable Paper Pure (`RM12A`) 原生采用 A/B 双根分区结构：

- **`/dev/mmcblk0p3` (`root_b`)**：原厂 reMarkable OS（**全程只读保护，绝不写入任何文件**）。
- **`/dev/mmcblk0p2` (`root_a`)**：HACKMO HackMo OS（纯 C++ Wayland `swtcon` 显示/手写/输入法引擎 + Android 13 容器）。
- **`/home` (`/dev/mmcblk0p5`)**：双系统共享用户数据分区（HackMo OS 文件存放于 `/home/android/`，与原厂 xochitl 笔记隔离互不干扰）。

---

## 1. Phase 0 — 环境与连通性检查

1. 确认用户已通过 USB-C 线将平板直连电脑，并已在原厂系统设置中开启 **Developer Mode**。
2. 检查 SSH 连通性（首次连接需用户输入原厂设置页显示的 root 密码，或提前配置免密公钥）：
   ```bash
   ssh -o ConnectTimeout=5 root@10.11.99.1 'echo SSH_OK'
   ```
3. 检查宿主机具备 `python3`、`ssh`、`scp`、`shasum` 与 `openssl`（用于解密 `.enc` 固件包）。

---

## 2. Phase 1 — 机型防误刷校验 & 读取唯一设备码

执行仓库自带脚本：
```bash
./scripts/get_device_id.sh root@10.11.99.1
```

Agent 必须核对并向用户汇报以下四项真实输出：
- **硬件型号**：必须为 `reMarkable Tatsu (i.MX93)`，否则 **立即中止**。
- **当前启动槽位**：`/dev/mmcblk0p3`（原厂）或 `/dev/mmcblk0p2`（HackMo OS）。
- **电量与空间**：电量 `>= 40%`，`/home` 可用空间 `>= 5.0 GB`。
- **本机唯一设备码**：格式 `RM12A-XXXX-XXXX-XXXX`。

> **强制暂停点**：若用户尚未提供该设备码对应的 `HACKMO-PP1....` 离线激活码与私有内测固件包（`.tar.gz.enc` + 解密口令），Agent **必须暂停**，提示用户将设备码发给作者获取授权后再继续。

---

## 3. Phase 2 — 离线 Ed25519 授权预校验

在向平板写入任何数据之前，先在本地验证激活码签名与设备绑定关系：
```bash
python3 ./scripts/verify_license.py "<LICENSE_KEY>" "<DEVICE_ID>"
```
- 仅当返回码为 `0` 且输出 `[PASS] OK` 时才允许进入下一阶段。
- 若返回 `DEVICE_MISMATCH`、`INVALID_SIGNATURE` 或 `EXPIRED`，立即停止并如实告知用户原因。

---

## 4. Phase 3 & 4 — 无损部署至 Slot A 并切槽重启

### 情况 A：完整刷机（首次安装或大版本更新）
确保当前平板运行在原厂系统 `/dev/mmcblk0p3`（如当前在 `/dev/mmcblk0p2`，先告知用户并执行 `./scripts/flash_rm12a.sh --rollback` 重启回 `root_b`），随后运行：
```bash
./scripts/flash_rm12a.sh \
  --license "<LICENSE_KEY_OR_FILE>" \
  --bundle "/path/to/hackmoos-v1.0.1-rm12a-full.tar.gz.enc" \
  --pass "<DECRYPTION_KEY>"
```
> 若用户已刷入 `v1.0.0`，无需重新下载 `1.92 GiB` 完整包，直接执行 `./scripts/apply_runtime_patch.sh --patch "/path/to/hackmoos-v1.0.1-runtime-patch-rm12a.tar.gz.enc" --pass "<DECRYPTION_KEY>"`。

### 情况 B：仅写入或续期激活码（平板已装好 HackMo OS）
```bash
./scripts/flash_rm12a.sh --activate-only --license "<LICENSE_KEY>"
```

---

## 5. Phase 5 — 首次冷启自检（等待 ~30 秒后执行）

平板切槽重启约 30 秒后，Agent 通过 SSH 连回 `root@10.11.99.1` 执行只读验收检查：
```bash
ssh root@10.11.99.1 '
  echo "ROOTDEV=$(/usr/sbin/rootdev)"
  /usr/local/bin/rm-license-check /home/android/license.key
  /usr/local/bin/rm-android-display --send /run/rm-ipc/rm-ctl.sock STATUS
  /usr/local/bin/rm-android-display --send /run/rm-ipc/rm-ctl.sock FG
'
```
验收通过标准：
1. `ROOTDEV=/dev/mmcblk0p2`
2. `rm-license-check` 输出 `OK dev=RM12A-...` 且退出码为 `0`
3. `rm-ctl.sock` 正常返回 `DPI=300` 与前台包名 `com.hackmo.paperboard`

---

## 6. 故障回滚（100% 保留原厂系统）

若任何阶段出现异常或用户希望切回原厂系统，直接执行：
```bash
./scripts/flash_rm12a.sh --rollback
```
或在平板顶部下滑控制中心点击 **「切回原生 reMarkable OS」**。若极端情况下屏幕无响应，长按电源键 12 秒强制重启，或 USB SSH 连入执行 `/usr/sbin/rootdev --switch && sync && reboot` 即可回到完好无损的原厂 `root_b`。
