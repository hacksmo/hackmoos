<div align="center">

<img src="assets/hero-banner-v2.svg" alt="HackMo OS Hero Banner" width="100%" />

<br/>

<h1>HackMo OS</h1>

<p><strong>Android-13-Dual-Boot für das reMarkable Paper Pure (RM12A) — natives Schreibgefühl auf Originalniveau, kombiniert mit Ihren Lieblings-Lese-Apps.</strong></p>

<p>
  <a href="https://www.hackmo.net"><img src="https://img.shields.io/badge/By-HACKMO%20LAB-18181b?style=flat-square" alt="HACKMO LAB" /></a>
  <a href="https://github.com/hacksmo/hackmoos/releases"><img src="https://img.shields.io/badge/Release-v1.0.1-18181b?style=flat-square" alt="Release" /></a>
  <a href="https://www.hackmo.net"><img src="https://img.shields.io/badge/Website-hackmo.net-18181b?style=flat-square" alt="Website" /></a>
  <img src="https://img.shields.io/badge/Ger%C3%A4t-RM12A%20(i.MX93)-3f3f46?style=flat-square" alt="Device" />
  <img src="https://img.shields.io/badge/Wechsel-Dual--Boot%20ohne%20USB-52525b?style=flat-square" alt="Dual-Boot" />
</p>

<p>
  <a href="README.md">English</a> &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a> &nbsp;·&nbsp;
  <strong>Deutsch</strong> &nbsp;·&nbsp;
  <a href="README.fr.md">Français</a> &nbsp;·&nbsp;
  <a href="README.es.md">Español</a>
</p>

</div>

---

## Warum HackMo OS?

- **Natives C++ Notizbuch (`PaperNote`)**: Schreibgefühl auf Originalniveau über den direkten Hardware-Pfad, 5 Papiervorlagen, Neigungs- & Druck-Kalligrafie, PDF- & Screenshot-Export.
- **Automatische AOT-Optimierung**: Jede installierte Android-App (KOReader, Kindle, Kobo, Libby, Obsidian usw.) wird automatisch vorkompiliert und im Hintergrund eingefroren.
- **Dual-Slot-Sicherheit**: Das originale reMarkable OS bleibt auf `root_b` unangetastet. Vor dem Flashen werden Ihre Notizen und WLAN-Daten automatisch lokal gesichert.

## Schnellstart (3 Schritte)

1. Nach dem Kauf erhalten Sie einen **privaten 24-Stunden-Downloadlink** für `hackmoos-v1.0.1-rm12a-full.tar.gz.enc` (`1,92 GiB`, AES-256 + Ed25519) sowie den Entschlüsselungs- und Lizenzschlüssel (Prüfsummen & Changelog unter **[Releases](https://github.com/hacksmo/hackmoos/releases/tag/v1.0.1)**).
2. RM12A per USB verbinden (`10.11.99.1`) und ausführen (Streaming-Entschlüsselung direkt auf dem Tablet):
   ```bash
   git clone https://github.com/hacksmo/hackmoos.git && cd hackmoos
   chmod +x scripts/flash_rm12a.sh scripts/apply_runtime_patch.sh scripts/get_device_id.sh
   ./scripts/flash_rm12a.sh --bundle ./hackmoos-v1.0.1-rm12a-full.tar.gz.enc --pass "<KEY>"
   ```
3. Geräte-ID vom Aktivierungsbildschirm über **[www.hackmo.net](https://www.hackmo.net)** einreichen, Offline-Lizenzschlüssel einspielen und Sprache + Apps wählen.

## Kontakt & Dokumentation

- **Website**: [https://www.hackmo.net](https://www.hackmo.net) · **X**: [@XKudo91805](https://x.com/XKudo91805) · **E-Mail**: `contact@hackmo.net` · **WeChat**: 硬核水墨 (`hackmolab`) · **Xiaohongshu**: `hackmolab`
- **Docs**: [Agent Flash Guide](docs/AGENT_FLASH_GUIDE.md) · [Activation & Terms](docs/ACTIVATION_AND_BETA_TERMS.md) · [Architecture & Benchmarks](docs/ARCHITECTURE_BENCHMARK.md) · [FAQ & Recovery](docs/FAQ_AND_RECOVERY.md)

---

<div align="center">
<sub>Crafted with precision by <strong>HACKMO LAB</strong> · <a href="https://www.hackmo.net">www.hackmo.net</a></sub>
</div>
