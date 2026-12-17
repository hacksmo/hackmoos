# FAQ, Backup Restoration & Stock OS Recovery

## 1. How do I switch back to stock reMarkable OS?
HackMo OS never modifies `root_b` (`/dev/mmcblk0p3`). You can return to stock OS anytime:
- **From Control Center**: Pull down from the top bar → Settings → **Switch to Stock OS**.
- **From Activation Screen**: Tap **Switch to Stock reMarkable OS** at the bottom-right corner.
- **Via SSH**:
  ```bash
  ssh root@10.11.99.1 '/usr/sbin/rootdev --switch && sync && reboot'
  ```

## 2. Where is my pre-flash backup stored?
Before writing to `root_a`, `scripts/flash_rm12a.sh` saves your stock `xochitl` notes, Wi-Fi config, SSH keys, and `machine-id` to:
```text
~/hackmoos-backup-<DEVICE_ID>-<TIMESTAMP>/stock-user-data-backup.tar.gz
```
To restore onto your tablet:
```bash
scp ~/hackmoos-backup-*/stock-user-data-backup.tar.gz root@10.11.99.1:/tmp/
ssh root@10.11.99.1 'tar -C / -xzf /tmp/stock-user-data-backup.tar.gz && rm -f /tmp/stock-user-data-backup.tar.gz && sync'
```

## 3. How does automatic optimization work for apps I install myself?
Whenever you install any third-party APK:
1. **0 ms immediate isolation**: `rm-ctld` applies `RUN_ANY_IN_BACKGROUND ignore` so the app cannot steal dual-core CPU while in the background.
2. **Idle AOT compilation**: During lockscreen idle, `rm-ctld` compiles the app to native ARM64 machine code (`nice -n 19 cmd package compile -m speed <pkg>`).

## 4. What settings persist across reboots?
All system preferences are stored persistently under `/home/android/`:
- Language (`lang.conf`)
- Custom lockscreen signature (`lockscreen_msg.txt`)
- Auto-rotate lock (`autorotate.conf`)
- Display contrast / de-watermark LUT & auto-deghost (`display_fx.conf`)
- Wi-Fi power state & deep-sleep radio timer (`wifi_sleep_delay.conf`)
- Stylus & IME scheme (`stylus.conf`, `ime.conf`)

## 5. Support & Licensing
- **Website**: [https://www.hackmo.net](https://www.hackmo.net)
- **Twitter / X**: [https://x.com/XKudo91805](https://x.com/XKudo91805)
- **Email**: `contact@hackmo.net`
- **WeChat**: 硬核水墨（微信号 `hackmolab`）
- **Xiaohongshu**: `hackmolab`
