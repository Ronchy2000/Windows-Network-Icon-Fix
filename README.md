# Windows 10/11 离线图标模式

想让电脑保持联网，同时让任务栏显示灰色地球或“无 Internet”？这个工具可以调整 Windows 对联网状态的判断。浏览器通常仍能上网，部分依赖系统判断的应用可能会显示离线。

**[下载离线图标版 ZIP · v2.1.1](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/download/fake-offline-icon-v2.1.1/Windows-Fake-Offline-Icon-v2.1.1.zip)**　[打开 GitHub 下载页](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/fake-offline-icon-v2.1.1)

如果你要修复误报的灰色地球，请用[联网图标修复版](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/v2.1.1)。

> [!IMPORTANT]
> **先解压 ZIP，再右键脚本 → 以管理员身份运行 → 是。**
>
> 不要在压缩包内运行。Windows 可能隐藏文件名末尾的 `.bat` 和 `.txt`，例如 `latest.txt` 可能显示为 `latest`。

> [!WARNING]
> **旧版离线模式仍在使用？请使用旧版恢复脚本还原。** 首次使用可跳过这一步。
>
> 1. 回到当初启用离线模式的**旧版文件夹**，确认 `backups` 里还有 `latest.txt`。找不到时请先找回原备份，切勿直接在新解压的空目录运行旧版恢复脚本。
> 2. 返回上一层，右键旧版的 **`恢复正常联网图标.bat`**，选择 **“以管理员身份运行”**，在系统提示中点 **“是”**。
> 3. 看到恢复成功后，关闭窗口并**重启电脑**，再使用新版。
>
> 只丢了脚本、备份还在？[下载恢复脚本补包](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/download/fake-offline-icon-v2.1.1/Restore-Only-v2.1.1.zip)，解压后将 `恢复正常联网图标.bat` 复制到旧版原文件夹，与 `backups` 并排，再按上面的步骤运行。补包兼容旧版备份。

[查看 v2.0.0 原版下载页](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/fake-offline-icon-v2.0.0)

## 启用离线图标

1. 点击上方下载链接，或在下载页的 **Assets（附件）** 中选择 **`Windows-Fake-Offline-Icon-v2.1.1.zip`**。右键 ZIP，选择 **“全部解压缩”**，打开解压后的文件夹。
2. 右键 **`显示灰色地球图标.bat`**，选择 **“以管理员身份运行”**，再点 **“是”**。
3. 看到 **【已完成】** 后，按回车键关闭窗口并重启电脑。联网后查看图标，再打开网页确认能正常上网。
4. **保留整个文件夹**，包括自动生成的 `backups`。再次运行同一脚本时，若配置未变，窗口会显示 Windows 当前判断的联网状态。

运行时可以看到管理员权限检查、备份位置和操作结果。**窗口会等待你按回车键关闭**。看到 **【请注意】** 或 **【未完成】** 时，请先阅读上方原因和下一步提示。

## 如何恢复正常联网图标

在启用时的文件夹里，右键 **`恢复正常联网图标.bat`**，选择 **“以管理员身份运行”**，再点 **“是”**。看到 **“已恢复并校验原始配置”** 后，按回车键关闭窗口并重启电脑。

## 功能特性

- **适配 Windows 10/11**　支持 Wi-Fi 和以太网，与电脑品牌和网卡名称无关。
- **检查联网状态**　可查看各个网络连接的 IPv4 和 IPv6 状态，确认是否还有网卡被判定为联网。
- **自动保存原始配置**　恢复时还原本工具修改的设置，保留其他网络配置。
- **自动校验与回滚**　核对修改结果，执行失败时尝试恢复到操作前的状态。
- **保留网络连接**　保持网卡启用，完成后由用户自行重启电脑。

## 工作原理

Windows 使用 NCSI（网络连接状态指示器）判断网络是否具备 Internet 访问能力。它会通过主动请求检测地址，以及被动观察网络活动，向任务栏和应用提供联网状态。

工具把 Windows 专用的 IPv4 和 IPv6 联网检测地址改成预留的 `.invalid` 域名，让检测无法通过，同时关闭被动探测。这样，Windows 就可能将当前连接判为“仅本地访问”。网卡、DNS 服务器和路由设置保持原样。

恢复脚本会使用备份还原原始配置，让 Windows 恢复正常的联网状态检测。

## 使用须知

- Microsoft Store、Outlook、Teams、Windows Update 等软件可能依据系统状态判断为离线。需要这些软件正常识别网络时，请运行恢复脚本。
- 图标样式和显示效果取决于 Windows 版本、主题、缓存及组织策略，部分设备可能仍显示联网状态。
- 如果设备策略强制显示联网图标或禁止主动检测，工具会提示原因并停止启用。

## 参考资料

- [Microsoft NCSI 工作原理](https://learn.microsoft.com/en-us/windows-server/networking/ncsi/ncsi-overview)
- [Microsoft NCSI 主动与被动探测设置](https://learn.microsoft.com/en-us/troubleshoot/windows-client/networking/internet-explorer-edge-open-connect-corporate-public-network)
- [Microsoft 关于联网检测与图标的常见问题](https://learn.microsoft.com/en-us/windows-server/networking/ncsi/ncsi-frequently-asked-questions)
- [Microsoft 关于仅本地访问图标的策略说明](https://learn.microsoft.com/zh-cn/windows/client-management/mdm/policy-csp-admx-networkconnections#nc_donotshowlocalonlyicon)
