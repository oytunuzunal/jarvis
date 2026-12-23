$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName Microsoft.VisualBasic
$picker = New-Object System.Windows.Forms.FolderBrowserDialog
$picker.Description = 'Ultron: Select a folder to organize'
if ($picker.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
$root = Get-Item -LiteralPath $picker.SelectedPath
if ($root.FullName -eq $root.PSDrive.Root -or ($root.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unsafe folder.' }
$files = @(Get-ChildItem -LiteralPath $root.FullName -File | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } | Select-Object -First 100)
for ($i=0; $i -lt $files.Count; $i++) { Write-Host "$($i+1): $($files[$i].Name)" }
if ($files.Count -eq 0) { return }
[int]$number = 0
if (-not [int]::TryParse((Read-Host 'Select file number, or 0 to exit'), [ref]$number) -or $number -lt 1 -or $number -gt $files.Count) { return }
$file = $files[$number-1]
$action = Read-Host 'M = move to category, R = recycle bin, anything else = cancel'
if ($action -notin @('M','R')) { return }
$current = Get-Item -LiteralPath $file.FullName
if ($current.PSIsContainer -or ($current.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $current.LastWriteTimeUtc -ne $file.LastWriteTimeUtc -or $current.Length -ne $file.Length) { throw 'File changed; restart.' }
if ($action -eq 'R') {
  if ([System.Windows.Forms.MessageBox]::Show("Send to Recycle Bin?\n$($file.FullName)",'Ultron confirmation','YesNo','Warning') -ne 'Yes') { return }
  [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($file.FullName,[Microsoft.VisualBasic.FileIO.UIOption]::AllDialogs,[Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin,[Microsoft.VisualBasic.FileIO.UICancelOption]::ThrowException)
} else {
  $category = switch -Regex ($file.Extension.ToLowerInvariant()) { '^\.(pdf|docx|txt)$' {'Belgeler';break} '^\.(jpg|jpeg|png)$' {'Gorseller';break} '^\.(xlsx|csv)$' {'Tablolar';break} '^\.zip$' {'Arsivler';break} default {'Diger'} }
  $dir = Join-Path $root.FullName $category
  $target = Join-Path $dir $file.Name
  if ([System.Windows.Forms.MessageBox]::Show("Move to $target ?",'Ultron confirmation','YesNo','Question') -ne 'Yes') { return }
  if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  $destination = Get-Item -LiteralPath $dir
  if (-not $destination.PSIsContainer -or ($destination.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unsafe destination.' }
  [IO.File]::Move($file.FullName,$target)
}
Write-Host 'Operation completed.'
