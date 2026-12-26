# Dot source in Windows launcher tests. Read the prompt before supplying input.
function Wait-ForLauncherPrompt {
    param([Diagnostics.ProcessStartInfo]$StartInfo, [int]$ExpectedCode)
    $StartInfo.StandardOutputEncoding = [Text.Encoding]::UTF8
    # Windows PowerShell may pre-fill the input pipe with an encoding preamble.
    $previousEncoding = [Console]::InputEncoding
    try {
        [Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
        $process = [Diagnostics.Process]::Start($StartInfo)
    } finally {
        [Console]::InputEncoding = $previousEncoding
    }
    try {
        $stderr = $process.StandardError.ReadToEndAsync()
        $lines = [Collections.Generic.List[string]]::new()
        $timeout = [Diagnostics.Stopwatch]::StartNew()
        while ($true) {
            $read = $process.StandardOutput.ReadLineAsync()
            if (-not $read.Wait([Math]::Max(1, [int](30000 - $timeout.ElapsedMilliseconds)))) {
                throw ('Timed out reading launcher: ' + ($lines -join ' '))
            }
            $line = $read.Result
            if ($null -eq $line) { throw ('Launcher exited without a prompt: ' + ($lines -join ' ') + $stderr.Result) }
            $lines.Add($line)
            if ($line -match 'Press Enter') { break }
        }
        if ($process.WaitForExit(350)) { throw ('Launcher exited before Enter. Output: ' + ($lines -join ' ') + $stderr.Result) }
        $process.StandardInput.WriteLine('')
        $process.StandardInput.Close()
        if (-not $process.WaitForExit(10000)) { throw 'The launcher did not close after a key press' }
        $text = ($lines -join [Environment]::NewLine) + $stderr.Result
        Assert-True ($process.ExitCode -eq $ExpectedCode) ('Launcher exit code mismatch: ' + $text)
        Assert-True ($text.Contains('以管理员身份运行') -and $text.Contains('按回车键关闭窗口')) ('Missing Chinese instructions: ' + $text)
        $label = switch ($ExpectedCode) { 0 { '【已完成】' } 2 { '【请注意】' } default { '【未完成】' } }
        Assert-True ($text.Contains($label)) ('Wrong result label: ' + $text)
        return $text
    } finally {
        if (-not $process.HasExited) { $process.Kill() }
        $process.Dispose()
    }
}
