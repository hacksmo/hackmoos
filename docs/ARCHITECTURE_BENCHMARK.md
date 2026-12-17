# HACKMO HackMo OS — 混合微内核-安卓容器架构与实机基准报告

> 本文档记录 **HACKMO HackMo OS** 在 **reMarkable Paper Pure（RM12A，双核 Cortex-A55 @ 1.7GHz + 2GB LPDDR4X + 10.3" 1404×1872 Carta 1300）** 上的四层系统优化架构与真实硬件实测数据。所有数据均可使用仓库内 [`tools/benchmark_rm12a.sh`](../tools/benchmark_rm12a.sh) 在真机上直接复现。

---

## 1. 核心范式：混合微内核-安卓容器架构（Hybrid Microkernel-Container）

在双核 2GB 墨水屏设备上直接运行完整 Android 面临四大瓶颈：**跨进程 Binder 链长、2GB 内存页缓存颠簸、ART 运行期 JIT/GC 抢占双核、60Hz 动画模型与墨水屏波形错配**。

HackMo OS 将系统彻底拆分为两层：

1. **宿主机纯 C/C++ 原生交互微内核（Host Native Fast-Path）**
   - `rm-android-display`（单进程统一承载：HWC NEON 帧合成 + 动态波形调度 + 控制中心 + 系统设置 + 电磁笔直写 + 6 轴毛笔 + 6 万词纯 C++ 输入法 + 全局批注 FreeMark + 离线 OCR 入口）。
   - `rm-touch-relay`（`1.5 MB` 内存：独占 `evdev` 物理触控、边缘手势、LIS2DW12 硬件重力旋转、uinput 虚拟触控与导航键转发）。
   - 高频系统交互（下拉控制中心、弹键盘打字、手写笔落笔、全局批注、锁屏休眠）**100% 旁路 Android 框架层**，直接走 Linux `evdev` → C++ 直绘 → 原厂 `swtcon` 局部刷新。
2. **按需服务的 Android 13 轻量应用运行时（Containerized App Runtime）**
   - 仅作为第三方阅读/笔记生态（微信读书、KOReader、阅读、Saber、概念画板、EinkBro）的应用容器；通过 AOT 全量预编译、动画归零与 `cgroup v2 cached_apps_freezer` 消除后台抢占。

---

## 2. 四层深度优化落地清单

| 优化层级 | 关键工程措施 | 解决的底层痛点 |
| :--- | :--- | :--- |
| **内核与内存层** | `1.5GB LZ4 ZRAM` + `vm.swappiness=100` + `vm.page-cluster=0` + `dirty_ratio=15` + Android 13 `cached_apps_freezer=enabled` | 积极压缩冷匿名页，把宝贵物理内存留给可执行代码页，消除 1–2s 切换卡顿 |
| **ART 运行时层** | 对 6 款核心阅读/手写 App 执行 `cmd package compile -m speed` 全量 ARM64 AOT 预编译；全局窗口/过渡动画归零 | 消除双核运行期 JIT 峰值与 60Hz 插值帧拖影 |
| **显示与波形层** | ARM64 NEON 灰度量化 + 脏矩形裁剪；滚动帧突发自动切换 `RM_MODE_ANIMATION (A2/DU)`，停顿 `320ms` 自动补 `RM_MODE_CONTENT` 高清去残影；手写走 `rm_pen_direct_v1` 直写 + ≥68% 原子像素比对交接 | 兼顾极速跟手滑动与高清纸感排版，消除手写抬笔闪烁 |
| **电源与安全层** | 启动及锁屏自动关闭 `mwiphy0` WoWLAN；内核 `CLOCK_BOOTTIME_ALARM` 锁屏超时静默断网；离线 Ed25519 硬件熔丝一机一码门禁 | 彻底消除待机 2 分钟 Wi-Fi 频繁唤醒，保护原厂 `root_b` 零改动 |

---

## 3. 真机冷启量化实测数据（2026-12-13 实测）

通过 `./tools/benchmark_rm12a.sh root@10.11.99.1` 在冷启完成后的 RM12A 实机上直接采集：

| 指标项 | 优化前 / 常规方案 | HackMo OS 实测值 | 提升幅度 / 备注 |
| :--- | :--- | :--- | :--- |
| **整机冷启后可用物理内存** | ~450–650 MB | **1,273 MB / 1,959 MB（65% 空闲）** | 极低常驻开销，多任务切书不杀后台 |
| **宿主机原生 Shell 内存占用** | ~135 MB（双 Qt6 进程） | **`rm-android-display` 39.7 MB + `rm-touch-relay` 1.5 MB** | 内存直降 **~70%** |
| **控制中心弹出耗时** | 600–1,100 ms（Qt6 冷启） | **42.6 ms（热）/ 145 ms（冷）** | 提速 **8× – 15×** |
| **中文输入法弹出耗时** | > 5,000 ms（Android 软键盘） | **28.6 ms（热）/ 78 ms（冷）** | 提速 **60× 以上**，内置 6 万词库与双拼 |
| **HWC 1404×1872 NEON 帧处理** | ~45–80 ms（标量全帧） | **4.7–8.5 ms（热）/ 12.3–24.8 ms（冷）** | ARM64 NEON + 脏矩形直算 |
| **398 页扫描 PDF 横屏双栏秒开** | 3–6 秒（外部阅读器冷启） | **696 ms（含双页解码与自动切边）** | 原生 C++ PDFium 同进程直渲 |
| **待机 WoWLAN 唤醒抑制** | `wowlan enable any`（2 分钟高频唤醒） | **`WoWLAN is disabled` + `CLOCK_BOOTTIME_ALARM` 断网** | 彻底消除息屏待机偷跑电 |
| **核心阅读/手写 App 编译模式** | 运行期 JIT | **6 款核心 App 100% AOT `speed` 原生机器码** | 消除冷启与翻页 JIT 卡顿 |

---

## 4. 一键复现基准测试

连接已刷入 HackMo OS 的 RM12A 后，在宿主机执行：

```bash
./tools/benchmark_rm12a.sh root@10.11.99.1
```
