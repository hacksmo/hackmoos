<div align="center">

<img src="assets/hero-banner-v2.svg" alt="HackMo OS Hero Banner" width="100%" />

<br/>

<h1>HackMo OS</h1>

<p><strong>Double démarrage Android 13 pour reMarkable Paper Pure (RM12A) — écriture E-Ink de niveau natif et écosystème de lecture ultra-rapide.</strong></p>

<p>
  <a href="https://www.hackmo.net"><img src="https://img.shields.io/badge/By-HACKMO%20LAB-18181b?style=flat-square" alt="HACKMO LAB" /></a>
  <a href="https://github.com/hacksmo/hackmoos/releases"><img src="https://img.shields.io/badge/Release-v1.0.1-18181b?style=flat-square" alt="Release" /></a>
  <a href="https://www.hackmo.net"><img src="https://img.shields.io/badge/Site-hackmo.net-18181b?style=flat-square" alt="Website" /></a>
  <img src="https://img.shields.io/badge/Appareil-RM12A%20(i.MX93)-3f3f46?style=flat-square" alt="Device" />
  <img src="https://img.shields.io/badge/Bascule-Dual--Boot%20sans%20USB-52525b?style=flat-square" alt="Dual-Boot" />
</p>

<p>
  <a href="README.md">English</a> &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a> &nbsp;·&nbsp;
  <a href="README.de.md">Deutsch</a> &nbsp;·&nbsp;
  <strong>Français</strong> &nbsp;·&nbsp;
  <a href="README.es.md">Español</a>
</p>

</div>

---

## Pourquoi HackMo OS ?

- **Carnet natif C++ (`PaperNote`)** : sensation de niveau natif directe sur le matériel, 5 modèles de papier, pression et inclinaison, export PDF et capture d'écran.
- **Auto-AOT & Isolation** : vos applications (KOReader, Kindle, Kobo, Libby, Obsidian…) sont précompilées en code natif ARM64 et gelées en arrière-plan.
- **Sécurité Dual-Slot** : le système reMarkable d'origine reste intact sur `root_b`, avec sauvegarde locale automatique avant le flash.

## Démarrage rapide (3 étapes)

1. Après achat, recevez votre **lien de téléchargement privé valable 24 h** pour `hackmoos-v1.0.1-rm12a-full.tar.gz.enc` (`1,92 Gio`, AES-256 + Ed25519) ainsi que votre clé de déchiffrement et licence (sommes SHA-256 & notes dans **[Releases](https://github.com/hacksmo/hackmoos/releases/tag/v1.0.1)**).
2. Connectez votre RM12A en USB (`10.11.99.1`) et lancez (déchiffrement en flux direct sur la tablette) :
   ```bash
   git clone https://github.com/hacksmo/hackmoos.git && cd hackmoos
   chmod +x scripts/flash_rm12a.sh scripts/apply_runtime_patch.sh scripts/get_device_id.sh
   ./scripts/flash_rm12a.sh --bundle ./hackmoos-v1.0.1-rm12a-full.tar.gz.enc --pass "<KEY>"
   ```
3. Obtenez votre clé de licence hors ligne sur **[www.hackmo.net](https://www.hackmo.net)** avec votre `Device ID`, puis choisissez votre langue et vos applications.

## Contact & Documentation

- **Site** : [https://www.hackmo.net](https://www.hackmo.net) · **X** : [@XKudo91805](https://x.com/XKudo91805) · **Email** : `contact@hackmo.net` · **WeChat** : 硬核水墨 (`hackmolab`) · **Xiaohongshu** : `hackmolab`
- **Docs** : [Agent Flash Guide](docs/AGENT_FLASH_GUIDE.md) · [Activation & Terms](docs/ACTIVATION_AND_BETA_TERMS.md) · [Architecture & Benchmarks](docs/ARCHITECTURE_BENCHMARK.md) · [FAQ & Recovery](docs/FAQ_AND_RECOVERY.md)

---

<div align="center">
<sub>Crafted with precision by <strong>HACKMO LAB</strong> · <a href="https://www.hackmo.net">www.hackmo.net</a></sub>
</div>
