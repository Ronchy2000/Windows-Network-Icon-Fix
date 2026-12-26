@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title Windows Network Icon Mode - Restore
echo ============================================================
echo   Windows 10/11 网络图标工具  v2.1.1
echo   本次操作    从原始备份恢复正常联网图标
echo   运行方式    右键脚本，选择“以管理员身份运行”
echo ============================================================
echo.
set "NCSI_FIX_SCRIPT=%~f0"
set "NCSI_ICON_MODE=Restore"
set "NCSI_FIX_LOG_DIR=%TEMP%\Windows-Network-Icon-Fix"
if not defined TEMP set "NCSI_FIX_LOG_DIR=%SystemRoot%\Temp\Windows-Network-Icon-Fix"
if not exist "%NCSI_FIX_LOG_DIR%\" mkdir "%NCSI_FIX_LOG_DIR%"
if not exist "%NCSI_FIX_LOG_DIR%\" goto log_failed
set "NCSI_FIX_LOG=%NCSI_FIX_LOG_DIR%\diagnostic-%RANDOM%-%RANDOM%.log"
> "%NCSI_FIX_LOG%" echo Windows Network Icon Mode 2.1.1 - Restore
if errorlevel 1 goto log_failed
echo 正在启动，请稍候...
set "NCSI_FIX_POWERSHELL=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "NCSI_FIX_POWERSHELL=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
"%NCSI_FIX_POWERSHELL%" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; try { [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false); $source = [IO.File]::ReadAllText($env:NCSI_FIX_SCRIPT, [Text.Encoding]::UTF8); $marker = ':__NCSI_POWERSHELL__'; $offset = $source.LastIndexOf($marker); if ($offset -lt 0) { throw 'Embedded script not found.' }; & ([ScriptBlock]::Create($source.Substring($offset + $marker.Length))); exit $global:NcsiFixExitCode } catch { $message = '[ERROR] ' + $_.Exception.Message; Write-Host $message; Add-Content -LiteralPath $env:NCSI_FIX_LOG -Value $message -Encoding UTF8; exit 1 }" 2> "%NCSI_FIX_LOG%.stderr"
set "NCSI_FIX_EXIT=%ERRORLEVEL%"
if not exist "%NCSI_FIX_LOG%.stderr" goto result
if not "%NCSI_FIX_EXIT%"=="0" type "%NCSI_FIX_LOG%.stderr"
type "%NCSI_FIX_LOG%.stderr" >> "%NCSI_FIX_LOG%"
del "%NCSI_FIX_LOG%.stderr" >nul 2>&1
:result
echo.
echo ============================================================
if "%NCSI_FIX_EXIT%"=="0" echo 【已完成】请按上方提示操作。
if "%NCSI_FIX_EXIT%"=="2" echo 【请注意】请查看上方的原因和下一步操作。
if not "%NCSI_FIX_EXIT%"=="0" if not "%NCSI_FIX_EXIT%"=="2" echo 【未完成】请保留上方提示。若未开始检查，请确认 Windows PowerShell 可用。
echo 运行记录已保存到 "%NCSI_FIX_LOG%"
goto finish

:log_failed
set "NCSI_FIX_EXIT=1"
echo 【未完成】无法保存运行记录，尚未修改设置。请检查临时文件夹权限和磁盘空间。
echo "%NCSI_FIX_LOG_DIR%"

:finish
echo ============================================================
echo 请先阅读上方结果，按回车键关闭窗口。 Press Enter to close.
set /p "NCSI_CLOSE=" >nul
exit /b %NCSI_FIX_EXIT%

:__NCSI_POWERSHELL__
function Write-Status {
    param([string]$Message)
    $line = '[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'), $Message
    Write-Host $line
    try {
        Add-Content -LiteralPath $env:NCSI_FIX_LOG -Value $line -Encoding UTF8 -ErrorAction Stop
    } catch {
        # Logging failure must not interrupt registry rollback.
        Write-Host ('[WARN] 无法写入日志，请保留窗口报错: ' + $_.Exception.Message)
    }
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } finally {
        $identity.Dispose()
    }
}

function Open-NcsiKey {
    param([string]$SubKey, [bool]$Writable = $false)
    $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey(
        [Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Registry64)
    try {
        return $base.OpenSubKey($SubKey, $Writable)
    } finally {
        $base.Dispose()
    }
}

$script:InternetPath = 'SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet'
$script:PolicyPath = 'SOFTWARE\Policies\Microsoft\Windows\NetworkConnectivityStatusIndicator'
$script:OldTargets = @(
    @{ SubKey = $script:InternetPath; Name = 'EnableActiveProbing' },
    @{ SubKey = $script:PolicyPath; Name = 'NoActiveProbe' },
    @{ SubKey = $script:PolicyPath; Name = 'DisablePassivePolling' }
)

# Only NCSI's probe hosts change. Leave adapter DNS, routes and firewall alone.
$script:ProbeHost = 'ncsi-offline.invalid'
$script:Targets = @(
    @{ SubKey = $script:InternetPath; Name = 'ActiveWebProbeHost'; Value = $script:ProbeHost; Kind = 'String' },
    @{ SubKey = $script:InternetPath; Name = 'ActiveWebProbeHostV6'; Value = $script:ProbeHost; Kind = 'String' },
    @{ SubKey = $script:InternetPath; Name = 'ActiveDnsProbeHost'; Value = $script:ProbeHost; Kind = 'String' },
    @{ SubKey = $script:InternetPath; Name = 'ActiveDnsProbeHostV6'; Value = $script:ProbeHost; Kind = 'String' },
    @{ SubKey = $script:PolicyPath; Name = 'DisablePassivePolling'; Value = 1; Kind = 'DWord' },
    @{ SubKey = $script:InternetPath; Name = 'EnableActiveProbing'; Value = 1; Kind = 'DWord' }
)

function Get-IconSetting {
    param([string]$SubKey, [string]$Name)
    $key = Open-NcsiKey $SubKey
    if ($null -eq $key) { return $null }
    try {
        return $key.GetValue($Name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    } finally { $key.Dispose() }
}

function Get-IconSnapshot {
    param([array]$Targets = $script:Targets)
    foreach ($target in $Targets) {
        $key = Open-NcsiKey $target.SubKey
        try {
            $state = [pscustomobject]@{ SubKey = $target.SubKey; Name = $target.Name; Exists = $false; Kind = $null; Value = $null }
            if ($null -ne $key -and $key.GetValueNames() -contains $target.Name) {
                $state.Exists = $true
                $state.Kind = $key.GetValueKind($target.Name).ToString()
                $state.Value = $key.GetValue($target.Name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            }
            $state
        } finally {
            if ($null -ne $key) { $key.Dispose() }
        }
    }
}

function New-IconKey {
    param([string]$SubKey)
    $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey(
        [Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Registry64)
    try { return $base.CreateSubKey($SubKey) } finally { $base.Dispose() }
}

function Convert-IconValue {
    param($State)
    if ($null -eq $State.Value) { throw ('备份缺少数据: ' + $State.Name) }
    $kind = [Microsoft.Win32.RegistryValueKind][Enum]::Parse([Microsoft.Win32.RegistryValueKind], $State.Kind)
    $value = $State.Value
    switch ($kind.ToString()) {
        'String'       { $value = [string]$value }
        'ExpandString' { $value = [string]$value }
        'DWord'        { $value = [int]$value }
        'QWord'        { $value = [long]$value }
        'MultiString'  { $value = [string[]]$value }
        'Binary'       { $value = [byte[]]$value }
        'None'         { $value = [byte[]]$value }
    }
    return [pscustomobject]@{ Kind = $kind; Value = $value }
}

function Set-IconValue {
    param($State)
    $key = Open-NcsiKey $State.SubKey $true
    try {
        if ($State.Exists) {
            if ($null -eq $key) {
                $key = New-IconKey $State.SubKey
            }
            $prepared = Convert-IconValue $State
            $kind = $prepared.Kind
            $value = $prepared.Value
            $key.SetValue($State.Name, $value, $kind)
            $key.Flush()
            $actual = $key.GetValue($State.Name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            $actualJson = ConvertTo-Json -InputObject $actual -Compress
            $expectedJson = ConvertTo-Json -InputObject $value -Compress
            if ($actualJson -cne $expectedJson -or $key.GetValueKind($State.Name) -ne $kind) {
                throw ('写入校验失败: ' + $State.Name)
            }
        } elseif ($null -ne $key) {
            $key.DeleteValue($State.Name, $false)
            $key.Flush()
            if ($key.GetValueNames() -contains $State.Name) { throw ('删除校验失败: ' + $State.Name) }
        }
        if ($State.Exists) {
            Write-Status ('[OK] 已核对 {0} = {1}' -f $State.Name, $State.Value)
        } else {
            Write-Status ('[OK] 已核对，原先没有此设置，现已移除 ' + $State.Name)
        }
    } finally {
        if ($null -ne $key) { $key.Dispose() }
    }
}

function Set-IconState {
    param([array]$Desired)
    $before = @(Get-IconSnapshot $Desired)
    try {
        foreach ($state in $Desired) { Set-IconValue $state }
    } catch {
        $failure = $_.Exception.Message
        Write-Status ('[ERROR] ' + $failure + '；正在回滚本次操作。')
        $failed = $false
        foreach ($state in $before) {
            try { Set-IconValue $state } catch {
                $failed = $true
                Write-Status ('[ERROR] 回滚失败 {0}: {1}' -f $state.Name, $_.Exception.Message)
            }
        }
        if ($failed) {
            Write-Status '[ERROR] 自动回滚不完整，请保留 backups 和日志，使用原始 .reg 备份手动恢复。'
        } else {
            Write-Status '[OK] 已回滚到本次操作前的值。'
        }
        throw $failure
    }
}

function Export-IconRegistry {
    param([string]$SubKey, [string]$Path)
    $ErrorActionPreference = 'Continue'
    $output = & "$env:SystemRoot\System32\reg.exe" export "HKLM\$SubKey" $Path 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    foreach ($line in $output) { Write-Status ([string]$line) }
    if ($code -ne 0 -or -not (Test-Path -LiteralPath $Path) -or (Get-Item -LiteralPath $Path).Length -eq 0) {
        throw ('注册表备份失败，未修改任何配置: ' + $Path)
    }
}

function Read-LegacyIconValue {
    param([string]$Path, [string]$SubKey, [string]$Name)
    $text = [IO.File]::ReadAllText($Path)
    $inSection = $false
    $foundSection = $false
    $state = [pscustomobject]@{ SubKey = $SubKey; Name = $Name; Exists = $false; Kind = $null; Value = $null }
    foreach ($line in ($text -split '\r?\n')) {
        if ($line -match '^\[(.+)\]$') {
            $inSection = $Matches[1] -ieq ('HKEY_LOCAL_MACHINE\' + $SubKey)
            if ($inSection) { $foundSection = $true }
        } elseif ($inSection -and $line -match ('^"' + [regex]::Escape($Name) + '"=(.+)$')) {
            $data = $Matches[1]
            if ($data -notmatch '^dword:([0-9a-fA-F]{8})$') {
                throw ('旧版备份中存在不支持自动恢复的值类型，请保留备份手动恢复: ' + $Name)
            }
            $state.Exists = $true
            $state.Kind = 'DWord'
            $state.Value = [Convert]::ToInt32($Matches[1], 16)
        }
    }
    if (-not $foundSection) { throw ('旧版备份缺少预期注册表项: ' + $Path) }
    return $state
}

function Read-IconBackup {
    param([string]$Directory)
    $jsonPath = Join-Path $Directory 'state.json'
    if (Test-Path -LiteralPath $jsonPath) {
        $document = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($jsonPath, [Text.Encoding]::UTF8))
        if ($document.Version -isnot [int] -and $document.Version -isnot [long]) { throw '备份版本无效。' }
        if ($document.Version -eq 3) { $targets = $script:Targets }
        elseif ($document.Version -eq 2) { $targets = $script:OldTargets }
        else { throw '备份版本不受支持。' }
        $states = @($document.Values)
        if ($states.Count -ne $targets.Count) { throw '备份条目数量不正确。' }
        for ($i = 0; $i -lt $targets.Count; $i++) {
            $state = $states[$i]
            if ($state.SubKey -isnot [string] -or $state.Name -isnot [string] -or
                $state.SubKey -ine $targets[$i].SubKey -or $state.Name -ine $targets[$i].Name -or
                $state.Exists -isnot [bool]) { throw '备份包含无效条目，未修改注册表。' }
            if ($state.Exists -and ($state.Kind -isnot [string] -or $state.Kind -cnotin @('String', 'ExpandString', 'DWord', 'QWord', 'MultiString', 'Binary', 'None'))) {
                throw '备份的注册表类型无效。'
            }
            if ($state.Exists) { $null = Convert-IconValue $state }
        }
        return $states
    }
    # Only the original BAT version used timestamp-only names without a snapshot.
    if ([IO.Path]::GetFileName($Directory) -notmatch '^\d{8}-\d{6}$') {
        throw '缺少 state.json，请保留完整备份并检查原文件夹。'
    }
    $internetFile = Join-Path $Directory 'Internet.reg'
    $policyFile = Join-Path $Directory 'Policy.reg'
    $absentFile = Join-Path $Directory 'policy-key-absent.flag'
    if (-not (Test-Path -LiteralPath $internetFile)) { throw '原始备份 Internet.reg 缺失，未修改注册表。' }
    if ((Test-Path -LiteralPath $policyFile) -eq (Test-Path -LiteralPath $absentFile)) {
        throw '原始策略备份缺失或标记冲突，未修改注册表。'
    }
    foreach ($target in $script:OldTargets) {
        if ($target.SubKey -eq $script:InternetPath) {
            Read-LegacyIconValue $internetFile $target.SubKey $target.Name
        } elseif (Test-Path -LiteralPath $policyFile) {
            Read-LegacyIconValue $policyFile $target.SubKey $target.Name
        } else {
            [pscustomobject]@{ SubKey = $target.SubKey; Name = $target.Name; Exists = $false; Kind = $null; Value = $null }
        }
    }
}

function Get-IconBackupDirectory {
    param([string]$Root)
    $latest = Join-Path $Root 'latest.txt'
    if (-not (Test-Path -LiteralPath $latest)) { return $null }
    $name = [IO.File]::ReadAllText($latest).Trim()
    if ($name -notmatch '^\d{8}-\d{6}(?:-[a-fA-F0-9]{32})?$') {
        throw 'backups\latest.txt 无效，请保留备份并检查；未修改注册表。'
    }
    $directory = Join-Path $Root $name
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) { throw '备份指针指向的目录不存在，未修改注册表。' }
    return $directory
}

function New-IconBackup {
    param([string]$Root)
    [void][IO.Directory]::CreateDirectory($Root)
    $name = '{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), [Guid]::NewGuid().ToString('N')
    $directory = Join-Path $Root $name
    [void][IO.Directory]::CreateDirectory($directory)
    $snapshot = @(Get-IconSnapshot)
    Export-IconRegistry $script:InternetPath (Join-Path $directory 'Internet.reg')
    $policy = Open-NcsiKey $script:PolicyPath
    if ($null -ne $policy) {
        $policy.Dispose()
        Export-IconRegistry $script:PolicyPath (Join-Path $directory 'Policy.reg')
    } else {
        [IO.File]::WriteAllText((Join-Path $directory 'policy-key-absent.flag'), 'Policy key was absent.')
    }
    $json = ConvertTo-Json -InputObject @{ Version = 3; Values = $snapshot } -Depth 8
    [IO.File]::WriteAllText((Join-Path $directory 'state.json'), $json, [Text.UTF8Encoding]::new($false))
    $null = @(Read-IconBackup $directory)
    $pending = Join-Path $Root ('latest-' + [Guid]::NewGuid().ToString('N') + '.tmp')
    [IO.File]::WriteAllText($pending, $name, [Text.UTF8Encoding]::new($false))
    [IO.File]::Move($pending, (Join-Path $Root 'latest.txt'))
    return $directory
}

function Get-IconConnectivity {
    try {
        $profiles = @(Get-NetConnectionProfile -ErrorAction Stop)
        $online = $false
        $local = $false
        $unknown = $false
        foreach ($profile in $profiles) {
            Write-Status ('网卡 {0}  IPv4={1}  IPv6={2}' -f $profile.InterfaceAlias,
                $profile.IPv4Connectivity, $profile.IPv6Connectivity)
            foreach ($level in @($profile.IPv4Connectivity, $profile.IPv6Connectivity)) {
                switch ([string]$level) {
                    'Internet'     { $online = $true }
                    'LocalNetwork' { $local = $true }
                    'Subnet'       { $local = $true }
                    'Disconnected' {}
                    'NoTraffic'    {}
                    default        { $unknown = $true }
                }
            }
        }
        if ($online) { return 'Internet' }
        if ($local -and -not $unknown) { return 'Local' }
    } catch {
        Write-Status ('[WARN] 无法读取 Windows 联网状态。' + $_.Exception.Message)
    }
    return 'Unknown'
}

function Test-IconSettings {
    param([array]$Current)
    for ($i = 0; $i -lt $script:Targets.Count; $i++) {
        $target = $script:Targets[$i]
        $state = $Current[$i]
        if (-not $state.Exists -or $state.Kind -ne $target.Kind -or $state.Value -cne $target.Value) {
            return $false
        }
    }
    return $true
}

function Invoke-IconMode {
    param([ValidateSet('Enable', 'Restore')][string]$Mode)
    try {
        Write-Status ('Windows Network Icon Mode 2.1.1; mode={0}; OS={1}; PowerShell={2}' -f
            $Mode, [Environment]::OSVersion.Version, $PSVersionTable.PSVersion)
        Write-Status '[1/4] 正在检查管理员权限...'
        if (-not (Test-IsAdministrator)) { throw '没有管理员权限，尚未修改设置。请按键关闭窗口，右键刚才的脚本，选择“以管理员身份运行”，再点“是”。' }
        Write-Status '[OK] 管理员权限检查通过。'
        Write-Status '[2/4] 正在检查联网设置和脚本旁的 backups 文件夹...'
        $internet = Open-NcsiKey $script:InternetPath
        if ($null -eq $internet) { throw '找不到 NCSI Internet 注册表项。' }
        $internet.Dispose()
        $root = Join-Path ([IO.Path]::GetDirectoryName($env:NCSI_FIX_SCRIPT)) 'backups'
        $directory = Get-IconBackupDirectory $root
        if ($null -ne $directory) {
            Write-Status '[3/4] 找到原始备份，正在检查备份是否完整...'
            $original = @(Read-IconBackup $directory)
            Write-Status ('原始备份目录 ' + $directory)
        }
        if ($Mode -eq 'Restore') {
            if ($null -eq $directory) {
                throw '没有找到待恢复的备份。请在启用时的原文件夹中运行恢复脚本，并保留 backups 文件夹。未更改任何设置。'
            }
            Write-Status '[4/4] 正在还原联网设置并逐项核对...'
            Set-IconState $original
            try {
                Remove-Item -LiteralPath (Join-Path $root 'latest.txt') -ErrorAction Stop
            } catch {
                throw '配置已恢复，但无法清除 backups\latest.txt。请检查文件夹写入权限并重新运行恢复脚本。'
            }
            Write-Status '[OK] 已恢复并校验原始配置。请重启 Windows，让系统重新判断联网状态。'
            return 0
        }

        if ($null -ne $directory -and $original.Count -eq $script:OldTargets.Count) {
            throw '检测到旧版备份。请使用旧版恢复脚本还原。在旧版原文件夹中右键“恢复正常联网图标.bat”，选择“以管理员身份运行”。恢复成功后重启，再启用新版。'
        }
        $iconPolicy = Get-IconSetting 'SOFTWARE\Policies\Microsoft\Windows\Network Connections' 'NC_DoNotShowLocalOnlyIcon'
        if ($iconPolicy -eq 1) {
            Write-Status '[BLOCKED] 系统策略 NC_DoNotShowLocalOnlyIcon 强制显示联网图标。请联系设备管理员确认此策略。'
            return 2
        }
        if ((Get-IconSetting $script:PolicyPath 'NoActiveProbe') -eq 1) {
            Write-Status '[BLOCKED] 主动检测已被策略 NoActiveProbe 禁用。如仍在使用旧版离线模式，请使用旧版恢复脚本还原。在旧版原文件夹中以管理员身份运行“恢复正常联网图标.bat”并重启。未用过旧版请联系设备管理员。'
            return 2
        }
        $current = @(Get-IconSnapshot)
        if ($null -eq $directory) {
            if ($current.Value -contains $script:ProbeHost) {
                throw '检测到离线模式，但未找到原始备份。请回到上次启用的文件夹恢复，避免重复备份离线配置。'
            }
            Write-Status '[3/4] 正在保存首次启用前的联网设置，请保留 backups 文件夹。'
            $directory = New-IconBackup $root
            Write-Status ('已保存原始备份 ' + $directory)
        } elseif (Test-IconSettings $current) {
            Write-Status '[4/4] 离线配置已存在，正在查看 Windows 判断的联网状态。'
            switch (Get-IconConnectivity) {
                'Local' {
                    Write-Status '[OK] Windows 当前报告仅本地连接。请查看任务栏图标，并用浏览器确认能否正常上网。'
                    return 0
                }
                'Internet' {
                    Write-Status '[WARN] Windows 仍报告 Internet。若已重启，请查看上方仍联网的网卡（包括 VPN）。若图标仍无变化，可运行恢复脚本。'
                }
                default { Write-Status '[WARN] 暂时无法确认效果，请连接网络并等待网络稳定后再检查。' }
            }
            return 2
        } else {
            Write-Status '[WARN] 当前配置与离线模式不同，将重新应用并保留原始备份。'
        }

        $desired = @(foreach ($target in $script:Targets) {
            [pscustomobject]@{ SubKey = $target.SubKey; Name = $target.Name;
                Exists = $true; Kind = $target.Kind; Value = $target.Value }
        })
        Write-Status '[4/4] 正在应用离线图标设置并逐项核对，网卡将保持启用。'
        Set-IconState $desired
        Write-Status '[OK] 已保存并校验离线配置。请重启 Windows，连接网络后再次运行本脚本检查状态。'
        Write-Status '[INFO] 网卡保持启用。部分应用可能显示离线，如有影响请运行“恢复正常联网图标.bat”。'
        return 0
    } catch {
        Write-Status ('[ERROR] ' + $_.Exception.Message)
        return 1
    }
}

$global:NcsiFixExitCode = Invoke-IconMode -Mode $env:NCSI_ICON_MODE
