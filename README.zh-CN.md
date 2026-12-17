<div align="center">

<img src="assets/hero-banner-v2.svg" alt="极墨OS (HackMo OS) by HACKMO LAB" width="100%" />

<br/>

<h1>极墨OS (HackMo OS)</h1>

<p><strong>reMarkable Paper Pure 安卓双系统 — 留住纸的纯粹，同时装进你真正每天在用的阅读与知识软件。</strong></p>

<p>
  <a href="https://www.hackmo.net/zh/"><img src="https://img.shields.io/badge/出品-HACKMO%20LAB-18181b?style=flat-square" alt="HACKMO LAB" /></a>
  <a href="https://github.com/hacksmo/hackmoos/releases"><img src="https://img.shields.io/badge/Release-v1.0.1-18181b?style=flat-square" alt="Release" /></a>
  <img src="https://img.shields.io/badge/核心引擎-纯%20C%2B%2B%20原生编写-3f3f46?style=flat-square" alt="Native C++" />
  <img src="https://img.shields.io/badge/已验证机型-Paper%20Pure%20(RM12A)-3f3f46?style=flat-square" alt="Device" />
  <img src="https://img.shields.io/badge/切换方式-免插线一键双系统-52525b?style=flat-square" alt="Dual-Boot" />
</p>

<p>
  <a href="README.md">English</a> &nbsp;·&nbsp;
  <strong>简体中文</strong> &nbsp;·&nbsp;
  <a href="README.de.md">Deutsch</a> &nbsp;·&nbsp;
  <a href="README.fr.md">Français</a> &nbsp;·&nbsp;
  <a href="README.es.md">Español</a>
</p>

</div>

---

## 为什么做 极墨OS？

你买 **reMarkable Paper Pure**，看中的是市面上最好的墨水屏与手写手感——但你一定不想为了看微信读书、京东读书、Kindle、Kobo 或 Obsidian，出门再多带一台设备。

原厂系统足够纯净，却几乎装不了任何外部应用；而普通安卓直接搬上墨水屏，又会卡顿、残影、手写延迟，甚至每次切回原厂还要插 USB 连电脑。

**极墨OS（HackMo OS）** 由 **HACKMO LAB** 使用**纯 C++ 原生编写**核心交互层，把「极速流畅」与「开放阅读生态」做成了一件事：
- **免插线一键切换双系统**：在平板下拉控制中心即可直接切回未改动的原厂 reMarkable 系统，无需插线连电脑。
- **落笔即墨，跟手如纸**：内置纯 C++ 打造的「原笔笔记」与全局批注（FreeMark），原生级跟手出墨、不闪不抖，支持压感与倾角笔锋。
- **常用软件装完就快**：内置免登录应用中心，支持微信读书、京东读书、阅读、KOReader、Kindle、Kobo、Libby、Notion、Obsidian 等，且你后续自己安装的软件也会在后台自动 AOT 优化提速。
- **扫描 PDF 漂白重排与离线 OCR**：硬件级 256 级 LUT 实时加黑字迹、漂白灰底、去水印，支持扫描版重排、横屏双页自动切边与无限次本地离线 OCR。
- **完整保留原厂系统，随时无损回滚**：安装前自动把原厂笔记和配置备份到你的电脑，原厂 `root_b` 全程不改动，随时一键退回原厂。

> **机型兼容性**：目前**仅 reMarkable Paper Pure（`RM12A`）**已完成全面验证与支持。`Paper Pro`、`Paper Pro Move` 与 `reMarkable 2` 处于适配规划中（暂未支持），详见 [官网兼容性页面](https://www.hackmo.net/zh/compatibility/)。

---

## 为谁而生？

| 如果你是 | 极墨OS 能帮你解决什么 |
| :--- | :--- |
| **中文深度阅读与学术用户** | 直接畅读微信读书、京东读书、阅读、KOReader 与双栏 PDF，自带极速 C++ 中英文输入法（支持全拼与小鹤等双拼）。 |
| **欧美与全球 reMarkable 用户** | 把 Kindle、Kobo、Libby、Obsidian 装进一块 10.3 寸无反光墨水屏，开机内置 5 国语言自由切换。 |
| **重度手写与笔记创作者** | 用纯 C++「原笔笔记」享受原生级直写手感，内置 5 种纸张底纹、毛笔/钢笔切换与一键导出 PDF / 导出截图。 |
| **在意数据安全的稳健玩家** | 原厂系统原封不动保留在独立分区，安装前自动备份原机数据，任何时候都能免插线切换或一键回到原厂。 |

---

## 与原厂系统对比

| 体验维度 | 原厂 reMarkable 系统 | 极墨OS (HackMo OS) |
| :--- | :--- | :--- |
| **手写手感** | 极速跟手 | **同样原生级跟手**（纯 C++ 原生「原笔笔记」，不闪不抖） |
| **阅读软件生态** | 封闭（仅本地 PDF / 基础 EPUB） | **开放** — 微信读书、京东读书、KOReader、Kindle、Notion、Obsidian 等 |
| **整机流畅度** | 流畅 | **同样轻快流畅** — 桌面、控制中心、输入法与笔记核心均为纯 C++ 编写 |
| **PDF 与传书** | 依赖原厂云订阅 | LUT 漂白去水印、双栏横屏 PDF、离线 OCR、扫码免流量传书、WebDAV / NAS |
| **多语言支持** | 以英文/欧洲语言为主 | **简体中文 · English · Deutsch · Français · Español** |
| **系统更新** | 官方 OTA | **Ed25519 签名在线 OTA**（设置内一键升级）+ OTA 防误覆盖 |
| **随时回退** | — | **平板端免插线一键切回原厂系统**，随时无损还原 |

---

## 极简 3 步开始

> **开始前注意**：首次开启 reMarkable 官方开发者模式会**自动恢复出厂设置**，请务必先完成官方云同步与备份。
>
> **加密私有分发说明**：自 `v1.0.1` 起，刷机包与运行时补丁包采用 **256 位随机密钥 `AES-256-CBC`（`PBKDF2-HMAC-SHA256` 60 万次迭代）+ Ed25519 签名校验**，不再公开明文直链。购买后将为你单独签发 **24 小时有效的阿里云 OSS 私有高速下载链接**、解密密钥与绑定本机硬件的激活码；刷机脚本会在平板端**流式边解密边写入**，明文压缩包不落电脑硬盘。

1. **获取加密安装包与密钥**：联系 **HACKMO LAB** 获取 `hackmoos-v1.0.1-rm12a-full.tar.gz.enc`（约 `1.92 GiB`）的 24 小时专属高速链接、解密密钥与激活码（校验文件与签名见 **[Releases](https://github.com/hacksmo/hackmoos/releases/tag/v1.0.1)** · 完整更新日志见 **[官网更新日志](https://www.hackmo.net/zh/changelog/)**）。
2. **自动备份并安装**（USB 连接 RM12A 后执行，或直接交给你的 AI Agent 执行）：
   ```bash
   git clone https://github.com/hacksmo/hackmoos.git && cd hackmoos
   chmod +x scripts/flash_rm12a.sh scripts/apply_runtime_patch.sh scripts/get_device_id.sh
   ./scripts/flash_rm12a.sh --bundle ./hackmoos-v1.0.1-rm12a-full.tar.gz.enc --pass "<解密密钥>"
   ```
   > 已刷入 `v1.0.0` 的用户无需重下 `1.92 GiB` 完整包，直接用 `27.4 MiB` 运行时补丁包即可：`./scripts/apply_runtime_patch.sh --patch ./hackmoos-v1.0.1-runtime-patch-rm12a.tar.gz.enc --pass "<解密密钥>"`。
3. **激活并完成个性化设置**：写入绑定本机设备 ID 的激活码解锁，随后按开机引导选好你的 **语言 → 锁屏署名 → 常用软件** 即可开始使用。后续升级在 **下拉控制中心 → 设置 → 系统在线更新（OTA）** 一键完成。

---

## 官网与获取激活码

- **中文官网**：[https://www.hackmo.net/zh/](https://www.hackmo.net/zh/)（[兼容性](https://www.hackmo.net/zh/compatibility/) · [安装文档](https://www.hackmo.net/zh/docs/) · [更新日志](https://www.hackmo.net/zh/changelog/)）
- **微信客服**：硬核水墨（微信号：`hackmolab`）
- **小红书号**：`hackmolab`
- **Twitter / X**：[https://x.com/XKudo91805](https://x.com/XKudo91805)
- **邮箱**：`contact@hackmo.net`

---

## 进阶文档

- **[在线完整安装与恢复文档](https://www.hackmo.net/zh/docs/)**
- **[AI Agent 自动安装指南](docs/AGENT_FLASH_GUIDE.md)** — 让 AI Agent 自动完成安全检查、备份与安装
- **[激活说明与条款](docs/ACTIVATION_AND_BETA_TERMS.md)** — 离线 Ed25519 激活机制说明
- **[系统架构与实测数据](docs/ARCHITECTURE_BENCHMARK.md)** — 底层工程设计与实测性能对比
- **[常见问题与原厂恢复](docs/FAQ_AND_RECOVERY.md)** — 备份还原与一键切回原厂系统

---

<div align="center">
<sub>由 <strong>HACKMO LAB</strong> 独立打造 · <a href="https://www.hackmo.net/zh/">www.hackmo.net/zh/</a></sub>
</div>
