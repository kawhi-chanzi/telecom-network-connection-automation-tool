# Campus Wi-Fi Auto Portal（校园网连网自动弹认证页助手）

一款轻量、纯原生、无常驻后台进程的 Windows 小工具，专为**需要连接校园网 Wi-Fi 后手动打开网页/扫码认证**的场景设计（默认预设适配电信 `ChinaNet-*` 校园网，也支持自定义任意校园网 Wi-Fi）。

## ✨ 核心特性

- **事件驱动，零内存常驻**：基于 Windows 原生任务计划程序监听无线连接成功事件（`WLAN-AutoConfig EventID 8001`），平时不占任何 CPU 和内存。
- **精准匹配，不打扰日常网络**：只在连上指定前缀的 Wi-Fi（默认 `ChinaNet-`）时触发；连手机热点或家里 Wi-Fi 时直接静默退出，且通过 VBS 包装实现**零黑框闪烁**。
- **智能外网探测 + 防重复弹窗**：连网后会探测微软连通性检测地址（`connecttest.txt`），**已经认证上网的不会多余弹窗**；若指定的便携浏览器已在运行也不会重复弹出窗口。
- **支持自定义便携浏览器**：既可以直接用系统默认浏览器，也可以指定便携版浏览器路径（解决部分校园网仅兼容老版本 HTTP 跳转页的问题）。
- **防网卡节能掉线优化**：安装向导可选将当前电源方案下的无线网卡节能模式设为「最高性能」，减少离电/待机时的异常掉线重登。
- **完全透明可逆**：纯 PowerShell + VBS + BAT 脚本，无任何编译二进制，提供一键安装、演练测试与一键卸载。

## 📦 快速开始

1. 从本仓库的 **Releases** 下载最新 `.zip` 压缩包，解压到一个**固定目录**（例如 `D:\CampusWifiAutoPortal`，安装后请勿随意移动该文件夹）。
2. 双击运行 **`一键安装.bat`**，按提示完成 4 步向导（全部直接按回车即可使用默认配置）：
   - **Wi-Fi 名称前缀**：默认 `ChinaNet-`（可填写多个，用英文逗号隔开，如 `ChinaNet-,SWUST`）
   - **触发跳转的 HTTP 地址**：默认 `http://www.qq.com/`（也可以改成 `http://www.msftconnecttest.com/redirect` 或学校网关地址）
   - **专用浏览器路径**：直接回车使用系统默认浏览器；如果需要使用专用便携浏览器，把该 `chrome.exe` 拖入窗口或粘贴完整路径即可
   - **无线网卡节能优化**：输入 `Y` 将当前电源方案的插电/电池无线网卡节能设为「最高性能」
3. 双击 **`立即测试.bat`** 可在演练模式下检查当前网络匹配与探测逻辑（不会真实弹出浏览器）。

## ⚙️ 配置文件说明 (`config.json`)

安装完成后可随时直接编辑根目录下的 `config.json`（无需重新安装）：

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

| 字段 | 说明 | 默认值 |
| --- | --- | --- |
| `taskName` | Windows 计划任务名称 | `CampusWifiAutoPortal` |
| `ssidPrefixes` | 触发弹窗的 Wi-Fi 名称前缀列表（不区分大小写） | `["ChinaNet-"]` |
| `portalUrl` | 用于触发校园网强制门户重定向的纯 HTTP 地址 | `http://www.qq.com/` |
| `browserPath` | 自定义浏览器 `.exe` 完整路径；留空则使用系统默认浏览器 | `""` |
| `delaySeconds` | 连上 Wi-Fi 后等待 DHCP/网关就绪的秒数 | `2` |
| `probeTimeoutMs` | 外网连通性探测超时时间（毫秒） | `3000` |
| `enableLog` | 是否在根目录生成 `auto_portal.log` 运行日志 | `true` |

## 🗑️ 一键卸载

双击运行 **`一键卸载.bat`**，即可删除 Windows 计划任务（并可选择是否恢复电池模式下的无线网卡默认节能设置），随后直接删除整个文件夹即可。

## ❓ 常见问题

**Q：为什么连上校园网后没有弹出认证页？**
1. 检查当前 Wi-Fi 名称是否以 `config.json` 中 `ssidPrefixes` 里的前缀开头。
2. 查看根目录生成的 `auto_portal.log` 日志，确认是否被判定为“已认证外网”或浏览器路径有误。
3. 确认 Windows 日志通道 `Microsoft-Windows-WLAN-AutoConfig/Operational` 已启用（Windows 10/11 默认开启）。

**Q：电脑合盖/待机后还是会掉线怎么办？**
除了本工具调整的电源方案外，还可以检查两处系统设置：
1. 在 Windows **Wi-Fi 设置** 中关闭该校园网的 **「随机硬件地址」**。
2. 右键开始菜单 → **设备管理器** → **网络适配器** → 双击无线网卡 → 若存在「电源管理」页签，取消勾选 **「允许计算机关闭此设备以节约电源」**。

## 📄 合规与免责声明

- 本项目**不涉及也不支持**任何形式的绕过校园网认证、伪造/破解运营商授权、多端共享穿透等行为。
- 工具仅在连接指定 Wi-Fi 且未认证时自动调用浏览器打开官方认证入口，并调整 Windows 原生无线电源选项以提升日常连接体验。
- 本项目基于 [MIT License](LICENSE) 开源。
