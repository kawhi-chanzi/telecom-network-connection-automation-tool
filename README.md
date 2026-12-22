<div align="center">

# Campus Wi-Fi Auto Portal

**Windows 校园网连网自动弹认证页 + 防网卡节能掉线助手**

*连上目标 Wi-Fi 秒级静默探测 · 仅未认证时自动出码 · 0 黑框闪烁 · 0 后台常驻*

<p>
  <a href="https://github.com/kawhi-chanzi/telecom-network-connection-automation-tool/releases">
    <img src="https://img.shields.io/badge/Release-v1.0.0-0ea5e9?style=flat-square" alt="Release v1.0.0" />
  </a>
  <img src="https://img.shields.io/badge/Platform-Windows%2010%20%2F%2011-0284c7?style=flat-square&logo=windows" alt="Windows 10/11" />
  <img src="https://img.shields.io/badge/Runtime-PowerShell%20Native-10b981?style=flat-square" alt="PowerShell Native" />
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-f59e0b?style=flat-square" alt="MIT License" />
  </a>
  <a href="https://github.com/kawhi-chanzi/telecom-network-connection-automation-tool/stargazers">
    <img src="https://img.shields.io/github/stars/kawhi-chanzi/telecom-network-connection-automation-tool?style=flat-square&color=38bdf8" alt="GitHub Stars" />
  </a>
</p>

<p>
  <a href="https://github.com/kawhi-chanzi/telecom-network-connection-automation-tool/releases"><strong>📥 下载最新版 (v1.0.0)</strong></a>
  &nbsp;·&nbsp;
  <a href="#-30-秒极速上手">⚡ 30 秒安装</a>
  &nbsp;·&nbsp;
  <a href="#-工作原理">🔄 工作原理</a>
  &nbsp;·&nbsp;
  <a href="#-进阶配置与目录结构">⚙️ 配置参考</a>
  &nbsp;·&nbsp;
  <a href="#-常见问题">❓ 常见问题</a>
</p>

<br />

<img src="assets/demo.gif" alt="Campus Wi-Fi Auto Portal Demo" width="88%" />

<sub>🎬 想看更清晰的版本？点击查看 <a href="assets/promo.mp4"><strong>1080p 高清宣传视频 (promo.mp4)</strong></a></sub>

</div>

---

## ⚡ 30 秒极速上手

> 无需配置开发环境，无需管理员权限（纯原生 Windows 脚本，默认开箱即适配 `ChinaNet-*` 电信校园网）。

1. 前往 [**Releases 页面**](https://github.com/kawhi-chanzi/telecom-network-connection-automation-tool/releases) 下载 `campus-wifi-auto-portal-v1.0.0.zip`，解压到一个**固定目录**（如 `D:\CampusWifiAutoPortal`）。
2. 双击 **`一键安装.bat`**，按回车确认默认项（可自填 Wi-Fi 前缀、自定义便携浏览器路径、一键关闭无线网卡节能）。
3. 双击 **`立即测试.bat`** 验证匹配逻辑，此后每次连上校园网即可自动弹出认证页。

> 如需移除，双击 **`一键卸载.bat`** 即可彻底清理计划任务并恢复设置。

---

## 🎯 痛点对比

| 场景 | 过去（手动操作） | 现在（本工具） |
| --- | --- | --- |
| **连上校园网 Wi-Fi** | 网页打不开、手动翻文件夹找旧版浏览器 | **2 秒内自动静默探测**，仅未认证时弹出认证页 |
| **连手机热点 / 家里 Wi-Fi** | 容易误触或需要手动开关软件 | **前缀精准过滤 + VBS 隐身启动**，0 黑框、0 打扰 |
| **已经扫码认证过** | 重复弹窗影响干活 | 自动检测外网连通性 & 浏览器防重，**已联网直接跳过** |
| **笔记本离电 / 息屏** | 网卡进入中等节能导致掉线重扫 | 一键调至**无线网卡最高性能**，减少无故断网 |
| **后台资源占用** | 常驻托盘软件吃内存 | **事件驱动（EventID 8001）**，平时 **0% CPU / 0 MB 内存** |

---

## 🔄 工作原理

```mermaid
flowchart LR
    A["连上 Wi-Fi<br/>WLAN EventID 8001"] --> B{"匹配目标前缀?<br/>默认 ChinaNet-*"}
    B -- 否 --> Z["静默退出"]
    B -- 是 --> C{"已认证外网 或<br/>浏览器已运行?"}
    C -- 是 --> Z
    C -- 否 --> D["启动指定/默认浏览器<br/>打开 HTTP 触发认证页"]
```

---

## ⚙️ 进阶配置与目录结构

<details>
<summary><strong>点击展开：<code>config.json</code> 配置字段说明（随时修改，无需重装）</strong></summary>

```json
{
  "taskName": "CampusWifiAutoPortal",
  "ssidPrefixes": [
    "ChinaNet-"
  ],
  "portalUrl": "http://www.qq.com/",
  "browserPath": "",
  "delaySeconds": 2,
  "probeTimeoutMs": 3000,
  "enableLog": true
}
```

| 字段 | 作用 | 默认值 |
| --- | --- | --- |
| `taskName` | Windows 任务计划名称 | `CampusWifiAutoPortal` |
| `ssidPrefixes` | 触发弹窗的 Wi-Fi 名称前缀数组（不区分大小写） | `["ChinaNet-"]` |
| `portalUrl` | 触发校园网强制门户跳转的纯 HTTP 地址 | `http://www.qq.com/` |
| `browserPath` | 自定义便携浏览器 `.exe` 路径；留空则用系统默认浏览器 | `""` |
| `delaySeconds` | 连上 Wi-Fi 后等待 DHCP 就绪的延迟秒数 | `2` |
| `probeTimeoutMs` | 外网探测超时时间（毫秒） | `3000` |
| `enableLog` | 是否在根目录输出 `auto_portal.log` 排错日志 | `true` |

</details>

<details>
<summary><strong>点击展开：项目文件结构</strong></summary>

```text
.
├── 一键安装.bat          # 交互式安装向导（配置 + 注册事件任务 + 网卡电源优化）
├── 一键卸载.bat          # 移除计划任务并可选恢复电池节能设置
├── 立即测试.bat          # 演练模式（DryRun），快速验证当前 Wi-Fi 匹配逻辑
├── config.json          # 用户配置文件
├── scripts/
│   ├── auto_portal.ps1  # 核心检测与防重复拉起逻辑
│   ├── install.ps1      # 安装向导实现
│   ├── uninstall.ps1    # 卸载清理实现
│   └── launch_hidden.vbs# 静默启动包装（消除 PowerShell 黑框闪烁）
└── assets/
    ├── demo.gif         # README 演示动图
    └── promo.mp4        # 1080p 宣传视频
```

</details>

---

## ❓ 常见问题

<details>
<summary><strong>连上校园网后没有弹出认证页怎么排查？</strong></summary>

1. 双击 `立即测试.bat` 查看当前 Wi-Fi 名称是否命中 `config.json` 中的 `ssidPrefixes`。
2. 打开根目录生成的 `auto_portal.log`，确认是否被判定为“已连通外网”或自定义浏览器路径无效。
3. 确认未在安装后移动本工具目录（若已移动，重新双击一次 `一键安装.bat` 更新路径即可）。

</details>

<details>
<summary><strong>电脑合盖 / 待机后还是偶尔掉线重扫怎么办？</strong></summary>

除了本工具已关闭的电源方案无线节能外，可顺手检查两项系统设置：
1. Windows **Wi-Fi 设置**中关闭该校园网的 **「随机硬件地址」**。
2. 右键开始菜单 → **设备管理器** → **网络适配器** → 双击无线网卡 → 若有「电源管理」页签，取消勾选 **「允许计算机关闭此设备以节约电源」**。

</details>

---

> [!NOTE]
> **合规说明**：本项目**不涉及也不支持**任何形式的绕过校园网认证、破解/伪造运营商授权或防共享穿透；仅通过 Windows 原生事件机制自动打开官方认证页面并优化无线电源策略。

<div align="center">
  <sub>Released under the <a href="LICENSE">MIT License</a> · Copyright © 2026 <a href="https://github.com/kawhi-chanzi">kawhi-chanzi</a></sub>
</div>
