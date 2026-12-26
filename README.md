[🇨🇳 中文文档](#chinese) | [🇺🇸 English](#english)

<a id="chinese"></a>
# Windows 10/11 网络图标修复工具

用于解决电脑可以正常上网，但任务栏仍显示灰色地球或“无 Internet 访问权限”的问题。本工具通过调整 Windows 的联网检测配置，帮助系统正确识别网络状态。

**[下载修复版 ZIP · v2.1.1](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/download/v2.1.1/Windows-Network-Icon-Fix-v2.1.1.zip)**　[打开 GitHub 下载页](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/v2.1.1)

想让能上网的电脑显示灰色地球？请使用[离线图标版](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/fake-offline-icon-v2.1.1)。

> [!IMPORTANT]
> **先解压 ZIP，再右键脚本 → 以管理员身份运行 → 是。**
>
> 不要在压缩包内运行。Windows 可能隐藏文件名末尾的 `.bat` 和 `.txt`，例如 `latest.txt` 可能显示为 `latest`。

> [!WARNING]
> **如果仍在使用旧版离线模式，请使用旧版恢复脚本还原。**
>
> 回到旧版原文件夹，确认 `backups` 中有 `latest.txt`。在原文件夹右键 **`恢复正常联网图标.bat`**，选择 **“以管理员身份运行”**，恢复成功后重启。图标正常就无需再运行修复版。
>
> 如果脚本丢了但备份还在，可[下载恢复脚本补包](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/download/fake-offline-icon-v2.1.1/Restore-Only-v2.1.1.zip)，把里面的 BAT 复制到旧版原文件夹，与 `backups` 并排。请勿在没有备份的文件夹运行旧版恢复脚本。

## 修复步骤

1. 点击上方下载链接，或在下载页的 **Assets（附件）** 中选择 **`Windows-Network-Icon-Fix-v2.1.1.zip`**。右键 ZIP，选择 **“全部解压缩”**，打开解压后的文件夹。
2. 右键 **`modifyRegistryAndRestart.bat`**，选择 **“以管理员身份运行”**，再点 **“是”**。
3. 看到 **【已完成】** 后，记下备份位置，按回车键关闭窗口。重启电脑或重新连接网络，再看任务栏图标。

运行时可以看到管理员权限检查、备份位置和操作结果。**窗口会等待你按回车键关闭**。看到 **【请注意】** 或 **【未完成】** 时，请先阅读上方原因和下一步提示。

## 功能特性

- **适配 Windows 10/11**　支持 Wi-Fi 和以太网，无需根据网卡名称修改脚本。
- **无需安装**　解压后即可运行，使用 Windows 自带组件。
- **自动选择检测地址**　检查微软的联网检测服务，使用当前网络可访问的地址。
- **自动备份与校验**　修改前保存原配置，修改后核对结果，执行失败时尝试回滚。
- **保留网络连接**　执行过程中保持网卡启用，由用户在完成后重新连接或重启电脑。

## 工作原理

Windows 使用 NCSI（网络连接状态指示器）判断网络是否具备 Internet 访问能力。其中，主动探测会访问指定网址，并检查返回的内容。当检测地址无法访问、响应被改写或探测配置异常时，即使浏览器可以上网，系统也可能显示“无 Internet”。

工具优先尝试 Microsoft Connect Test，必要时再尝试 Microsoft NCSI。普通地址和 IPv6 专用地址分别验证，只有返回预期内容的那组配置才会更新。所有地址都无法验证时，工具会保留原配置。

| 普通检测地址 | IPv6 专用地址 | 预期内容 |
| --- | --- | --- |
| `www.msftconnecttest.com/connecttest.txt` | `ipv6.msftconnecttest.com/connecttest.txt` | `Microsoft Connect Test` |
| `www.msftncsi.com/ncsi.txt` | `ipv6.msftncsi.com/ncsi.txt` | `Microsoft NCSI` |

工具只调整联网检测配置。组织策略、代理和网络环境仍可能影响系统判断。本工具适用于实际能上网、但图标显示异常的情况。

## 备份与恢复

每次修改前都会生成 `.reg` 备份，保存位置会显示在运行窗口中。建议将备份另存一份，以便日后使用。

如需恢复备份中的设置，双击该 `.reg` 文件，按 Windows 提示允许导入，然后重启电脑。

## 参考资料

- [Windows 10 网络图标显示问题解决方案](https://blog.csdn.net/Ronchy_2000/article/details/142069148)
- [Microsoft NCSI 工作原理](https://learn.microsoft.com/en-us/windows-server/networking/ncsi/ncsi-overview)

---

<a id="english"></a>
# Windows 10/11 Network Icon Fix

For computers that can browse the Internet while Windows shows a gray globe or “No Internet”. This tool adjusts Windows connectivity detection settings to help the system recognize the connection correctly.

**[Download the repair ZIP · v2.1.1](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/download/v2.1.1/Windows-Network-Icon-Fix-v2.1.1.zip)** · [Release page](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/v2.1.1)

To stay connected while showing a gray globe, use [offline icon mode](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/tag/fake-offline-icon-v2.1.1).

> [!IMPORTANT]
> **Extract the ZIP first. Right-click the BAT file and choose Run as administrator.**

> [!WARNING]
> **If an earlier version of offline icon mode is active, use that version’s restore script first.**
>
> In the original folder, check that `backups` still contains `latest.txt`. Right-click `恢复正常联网图标.bat`, select **Run as administrator** and restart Windows after a successful restore. If the icon looks right, you’re done.
>
> If only the script is missing, [download the restore package](https://github.com/Ronchy2000/Windows-Network-Icon-Fix/releases/download/fake-offline-icon-v2.1.1/Restore-Only-v2.1.1.zip) and copy the BAT next to the original `backups` folder. Never run the old restore script without its backup.

## Download and use

1. Download `Windows-Network-Icon-Fix-v2.1.1.zip`. Right-click the ZIP, choose **Extract All**, and open the extracted folder.
2. Right-click **`modifyRegistryAndRestart.bat`**, choose **Run as administrator**, and click **Yes**.
3. Read the result and save the backup location. Press **Enter** to close the window. After a successful repair, restart Windows or reconnect and check the taskbar icon.

## Features

- **Windows 10/11 support** works with Wi-Fi and Ethernet without changing adapter names in the script.
- **No installation** uses built-in Windows components.
- **Automatic probe selection** checks Microsoft connectivity endpoints and selects a reachable one.
- **Backup and verification** saves the original configuration, verifies changes, and attempts rollback if an operation fails.
- **Keeps adapters enabled** reconnect or restart when you are ready after the script finishes.

## How it works

Windows uses NCSI (Network Connection Status Indicator) to determine Internet connectivity. Its active probe requests a specific URL and checks the response. An unreachable endpoint, an altered response, or incorrect probe settings can cause a “No Internet” status while browsing still works.

The tool tries Microsoft Connect Test first, then Microsoft NCSI if needed. It checks the standard and IPv6 endpoints separately and updates only the settings for a verified endpoint. If no probe returns the expected content, the tool leaves your configuration unchanged.

Organization policies, proxies, and network conditions can still affect Windows connectivity detection. This tool is intended for a working Internet connection with an incorrect network icon.

## Backup and restore

Before making changes, the tool creates a `.reg` backup and displays its location. Keep a separate copy for later use.

To restore the settings in the backup, double-click the `.reg` file, allow Windows to import it, and restart your computer.

## Further reading

- [Microsoft NCSI overview](https://learn.microsoft.com/en-us/windows-server/networking/ncsi/ncsi-overview)
