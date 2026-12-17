<div align="center">

<img src="assets/hero-banner-v2.svg" alt="HackMo OS Hero Banner" width="100%" />

<br/>

<h1>HackMo OS</h1>

<p><strong>Arranque dual Android 13 para reMarkable Paper Pure (RM12A) — escritura E-Ink de nivel nativo junto con un ecosistema de lectura ultrarrápido.</strong></p>

<p>
  <a href="https://www.hackmo.net"><img src="https://img.shields.io/badge/By-HACKMO%20LAB-18181b?style=flat-square" alt="HACKMO LAB" /></a>
  <a href="https://github.com/hacksmo/hackmoos/releases"><img src="https://img.shields.io/badge/Release-v1.0.1-18181b?style=flat-square" alt="Release" /></a>
  <a href="https://www.hackmo.net"><img src="https://img.shields.io/badge/Web-hackmo.net-18181b?style=flat-square" alt="Website" /></a>
  <img src="https://img.shields.io/badge/Dispositivo-RM12A%20(i.MX93)-3f3f46?style=flat-square" alt="Device" />
  <img src="https://img.shields.io/badge/Cambio-Dual--Boot%20sin%20USB-52525b?style=flat-square" alt="Dual-Boot" />
</p>

<p>
  <a href="README.md">English</a> &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a> &nbsp;·&nbsp;
  <a href="README.de.md">Deutsch</a> &nbsp;·&nbsp;
  <a href="README.fr.md">Français</a> &nbsp;·&nbsp;
  <strong>Español</strong>
</p>

</div>

---

## ¿Por qué HackMo OS?

- **Cuaderno nativo en C++ (`PaperNote`)**: respuesta de nivel nativo directa al hardware, 5 plantillas de papel, presión e inclinación, exportación a PDF y captura de pantalla.
- **Auto-AOT y Congelación en Segundo Plano**: las apps instaladas (KOReader, Kindle, Kobo, Libby, Obsidian…) se compilan automáticamente a ARM64 nativo.
- **Seguridad Dual-Slot**: el sistema original de reMarkable permanece intacto en `root_b` con copia de seguridad local automática antes de flashear.

## Inicio rápido (3 pasos)

1. Tras la compra, recibirás tu **enlace privado válido por 24 h** para descargar `hackmoos-v1.0.1-rm12a-full.tar.gz.enc` (`1,92 GiB`, AES-256 + Ed25519) junto con tu clave de descifrado y licencia (sumas SHA-256 y cambios en **[Releases](https://github.com/hacksmo/hackmoos/releases/tag/v1.0.1)**).
2. Conecta tu RM12A por USB (`10.11.99.1`) y ejecuta (descifrado en flujo directo en la tableta):
   ```bash
   git clone https://github.com/hacksmo/hackmoos.git && cd hackmoos
   chmod +x scripts/flash_rm12a.sh scripts/apply_runtime_patch.sh scripts/get_device_id.sh
   ./scripts/flash_rm12a.sh --bundle ./hackmoos-v1.0.1-rm12a-full.tar.gz.enc --pass "<KEY>"
   ```
3. Solicita tu licencia offline en **[www.hackmo.net](https://www.hackmo.net)** con tu `Device ID`, activa la tableta y elige tu idioma y aplicaciones.

## Contacto y Documentación

- **Web**: [https://www.hackmo.net](https://www.hackmo.net) · **X**: [@XKudo91805](https://x.com/XKudo91805) · **Email**: `contact@hackmo.net` · **WeChat**: 硬核水墨 (`hackmolab`) · **Xiaohongshu**: `hackmolab`
- **Docs**: [Agent Flash Guide](docs/AGENT_FLASH_GUIDE.md) · [Activation & Terms](docs/ACTIVATION_AND_BETA_TERMS.md) · [Architecture & Benchmarks](docs/ARCHITECTURE_BENCHMARK.md) · [FAQ & Recovery](docs/FAQ_AND_RECOVERY.md)

---

<div align="center">
<sub>Crafted with precision by <strong>HACKMO LAB</strong> · <a href="https://www.hackmo.net">www.hackmo.net</a></sub>
</div>
