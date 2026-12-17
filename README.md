<div align="center">

<img src="assets/hero-banner-v2.svg" alt="HackMo OS by HACKMO LAB" width="100%" />

<br/>

<h1>HackMo OS</h1>

<p><strong>Android Dual-Boot for reMarkable Paper Pure — keep the paper-like writing feel you love, now with the reading apps you actually use.</strong></p>

<p>
  <a href="https://www.hackmo.net"><img src="https://img.shields.io/badge/By-HACKMO%20LAB-18181b?style=flat-square" alt="HACKMO LAB" /></a>
  <a href="https://github.com/hacksmo/hackmoos/releases"><img src="https://img.shields.io/badge/Release-v1.0.1-18181b?style=flat-square" alt="Release" /></a>
  <img src="https://img.shields.io/badge/Core-Native%20C%2B%2B-3f3f46?style=flat-square" alt="Native C++" />
  <img src="https://img.shields.io/badge/Verified-Paper%20Pure%20(RM12A)-3f3f46?style=flat-square" alt="Device" />
  <img src="https://img.shields.io/badge/Switch-Cable--Free%20Dual--Boot-52525b?style=flat-square" alt="Dual-Boot" />
</p>

<p>
  <strong>English</strong> &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a> &nbsp;·&nbsp;
  <a href="README.de.md">Deutsch</a> &nbsp;·&nbsp;
  <a href="README.fr.md">Français</a> &nbsp;·&nbsp;
  <a href="README.es.md">Español</a>
</p>

</div>

---

## Why HackMo OS Exists

You bought a **reMarkable Paper Pure** for its remarkable screen and pen feel — not to carry a second device just to read your books.

Yet the original system locks you out of Kindle, Kobo, Libby, KOReader, Obsidian, Notion, and WeRead. Meanwhile, ordinary Android ports feel sluggish on E-Ink hardware or require plugging into a PC over USB just to return to Stock OS.

**HackMo OS** was engineered in **native C++** by **HACKMO LAB** to give you both without compromise:
- **Cable-free dual-boot switching** — return to your untouched original reMarkable OS right from the tablet Control Center, with no USB cable required.
- **Instant, paper-like handwriting** — native-grade ink response with natural pen pressure & tilt, plus our built-in **PaperNote** notebook and **FreeMark** global annotation.
- **Fast, clean reading apps** — Kindle, Kobo, Libby, KOReader, Notion, Obsidian, WeRead, and more via the built-in login-free App Center, with automatic AOT optimization for every app you install.
- **Hardware-level PDF enhancement & offline OCR** — real-time 256-level LUT ink darkening, background bleaching, watermark removal, scanned PDF reflow, and unlimited local offline OCR.
- **Zero-risk, completely reversible** — your original reMarkable system stays untouched on `root_b`, and your notes are backed up before installation.

> **Hardware compatibility**: Currently verified **only on reMarkable Paper Pure (`RM12A`)**. `Paper Pro`, `Paper Pro Move`, and `reMarkable 2` are planned (not yet supported). See [hackmo.net/compatibility](https://www.hackmo.net/compatibility/).

---

## Who It's Built For

| Who You Are | What Changes for You |
| :--- | :--- |
| **Avid Readers (Europe & Global)** | Read your Kindle, Kobo, Libby, and KOReader libraries directly on a 10.3" glare-free E-Ink screen, with 5 built-in languages. |
| **Chinese Readers & Researchers** | Enjoy WeRead, JD Read, Legado, dual-page academic PDFs, and an instant built-in C++ Chinese & English keyboard. |
| **Writers & Note-Takers** | Write in **PaperNote** or annotate over any app with native-grade ink response, 5 paper templates, and one-tap PDF / screenshot export. |
| **Careful Owners** | Keep your original reMarkable system intact on its own partition — switch back in one tap without USB whenever you want. |

---

## HackMo OS vs. Original System

| Experience | Original reMarkable OS | HackMo OS |
| :--- | :--- | :--- |
| **Writing Feel** | Instant, paper-like | **Instant, paper-like** (native C++ `PaperNote`, native-grade response) |
| **Reading Apps** | Closed (PDF / basic EPUB only) | **Open** — Kindle, Kobo, Libby, KOReader, Notion, Obsidian, WeRead & more |
| **System Speed** | Fast | **Fast & fluid** — core interface, refresh & keyboard written in native C++ |
| **PDF & File Transfer** | Cloud subscription centered | LUT bleach/de-watermark, dual-page PDF, offline OCR, Wi-Fi QR transfer, WebDAV / NAS |
| **Languages** | English / European | **English · 简体中文 · Deutsch · Français · Español** |
| **Updates** | Official OTA | **Ed25519-signed online OTA** inside Settings + built-in OTA guard |
| **Switch Back** | — | **Cable-free one-tap return** to your untouched original system anytime |

---

## Simple 3-Step Setup

> **Before starting**: Enabling reMarkable's official Developer Mode for the first time performs a **factory reset**. Always sync your notebooks first.
>
> **Encrypted Private Distribution**: Starting with `v1.0.1`, firmware bundles are encrypted with `AES-256-CBC` (256-bit random key, `PBKDF2-HMAC-SHA256` 600,000 iterations) + Ed25519-signed `SHA256SUMS`, and delivered via a **private 24-hour high-speed Aliyun OSS download link** together with your decryption key and hardware-bound license key after purchase. The flasher decrypts streaming directly on the tablet — the plaintext archive never touches your PC disk.

1. **Get your bundle & key** — contact **HACKMO LAB** to receive your private 24-hour download link for `hackmoos-v1.0.1-rm12a-full.tar.gz.enc` (`1.92 GiB`), decryption key, and license key (verify checksums against [`SHA256SUMS-hackmoos`](https://github.com/hacksmo/hackmoos/releases/tag/v1.0.1) · see **[Releases](https://github.com/hacksmo/hackmoos/releases)** and **[Changelog](https://www.hackmo.net/changelog/)**).
2. **Install (with automatic backup)** — connect your RM12A via USB and run:
   ```bash
   git clone https://github.com/hacksmo/hackmoos.git && cd hackmoos
   chmod +x scripts/flash_rm12a.sh scripts/apply_runtime_patch.sh scripts/get_device_id.sh
   ./scripts/flash_rm12a.sh --bundle ./hackmoos-v1.0.1-rm12a-full.tar.gz.enc --pass "<DECRYPTION_KEY>"
   ```
   *(Already on `v1.0.0`? Use `./scripts/apply_runtime_patch.sh --patch ./hackmoos-v1.0.1-runtime-patch-rm12a.tar.gz.enc --pass "<DECRYPTION_KEY>"` to apply the `27.4 MiB` self-contained runtime patch without re-downloading the full image.)*
3. **Activate & Personalize** — apply your hardware-bound license key from **HACKMO LAB**, unlock in seconds, then choose your **Language**, **Lockscreen Signature**, and **Apps**.

---

## Get Your License & Connect

- **Website**: [https://www.hackmo.net](https://www.hackmo.net) ([Compatibility](https://www.hackmo.net/compatibility/) · [Docs](https://www.hackmo.net/docs/) · [Changelog](https://www.hackmo.net/changelog/))
- **Twitter / X**: [https://x.com/XKudo91805](https://x.com/XKudo91805)
- **Email**: `contact@hackmo.net`
- **WeChat**: 硬核水墨 (`hackmolab`)
- **Xiaohongshu**: `hackmolab`

---

## Documentation

- **[Full Online Setup & Recovery Guide](https://www.hackmo.net/docs/)**
- **[AI Agent Setup Guide](docs/AGENT_FLASH_GUIDE.md)** — Let an AI Agent handle backup and installation safely
- **[Activation & Terms](docs/ACTIVATION_AND_BETA_TERMS.md)** — How offline Ed25519 activation works
- **[Architecture & Benchmarks](docs/ARCHITECTURE_BENCHMARK.md)** — Engineering deep-dive and measured performance data
- **[FAQ & Recovery](docs/FAQ_AND_RECOVERY.md)** — Restoring backups and switching back to the original system

---

<div align="center">
<sub>Crafted with precision by <strong>HACKMO LAB</strong> · <a href="https://www.hackmo.net">www.hackmo.net</a></sub>
</div>
