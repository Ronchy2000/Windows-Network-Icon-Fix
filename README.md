# Windows 10/11 离线图标模式

想让电脑保持联网，同时让任务栏显示灰色地球或“无 Internet”？这个工具可以调整 Windows 对联网状态的判断。浏览器通常仍能上网，部分依赖系统判断的应用可能会显示离线。

**[点击这里下载 v2.1.0 离线图标版](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/fake-offline-icon-v2.1.0)**

> 如果你是要**修复错误的灰色地球图标**，请下载[正常联网图标修复版](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/v2.1.0)。

**从旧版升级**　如果旧版离线模式仍在使用，请保留旧版的 `backups` 文件夹，在原文件夹中以管理员身份运行 `恢复正常联网图标.bat`，重启后再使用新版。

## 下载与使用

### 启用离线图标模式

1. 点击上方下载链接，在页面下方的 **Assets（附件）** 中下载 **`Windows-Fake-Offline-Icon-v2.1.0.zip`**。
2. 右键 ZIP，选择 **“全部解压缩”**，打开解压后的文件夹，将两个 BAT 保留在一起。
3. 右键 `显示灰色地球图标.bat`，选择 **“以管理员身份运行”**，在系统提示中选择“是”。
4. 等待提示完成后，选择 Windows 菜单中的 **“重启”**，连接网络后查看任务栏图标，并用浏览器打开网页。
5. 想确认 Windows 的判断时，在同一文件夹按第 3 步再次运行。配置未变时，工具只检查联网状态。

请下载指定的 ZIP，`Source code` 是源码包。运行前先解压文件，并将文件夹放在可以保存文件的位置。

### 恢复正常联网图标

1. 在原文件夹中，右键 `恢复正常联网图标.bat`，选择 **“以管理员身份运行”**。
2. 等待提示完成后，重启 Windows，系统将重新判断网络状态。

首次启用时，工具会在脚本旁创建 `backups` 文件夹，保存原始配置。请将它与两个脚本一起保留，以便恢复时使用。重复启用会继续使用原始备份。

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
