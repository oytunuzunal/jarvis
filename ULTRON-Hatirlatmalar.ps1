$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$file = Join-Path $PSScriptRoot 'server\data\personal-tasks.json'
$seen = @{}
$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Icon = [System.Drawing.SystemIcons]::Information
$tray.Visible = $true
$tray.Text = 'Ultron'
try {
  while ($true) {
    if (Test-Path -LiteralPath $file) {
      try {
        $tasks = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
        $today = (Get-Date).ToString('yyyy-MM-dd')
        foreach ($task in $tasks) {
          if (-not $task.completed -and $task.due -match '^\d{4}-\d{2}-\d{2}$' -and [string]::CompareOrdinal($task.due, $today) -le 0) {
            $key = "$($task.id):$today"
            if (-not $seen.ContainsKey($key)) {
              $tray.ShowBalloonTip(10000, 'Ultron - Gorev hatirlatmasi', [string]$task.title, [System.Windows.Forms.ToolTipIcon]::Info)
              $seen[$key] = $true
              Start-Sleep -Seconds 12
            }
          }
        }
      } catch { Write-Warning 'Gorev dosyasi okunamadi; tekrar denenecek.' }
    }
    Start-Sleep -Seconds 60
  }
} finally { $tray.Dispose() }
