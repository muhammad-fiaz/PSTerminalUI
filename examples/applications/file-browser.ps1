<#
.SYNOPSIS
    Real interactive Filesystem Browser using PSTerminalUI List, Layout, and Paragraph preview.
.DESCRIPTION
    Lists directories and files from the current repository (or -StartPath), supports Up/Down
    navigation, Enter to drill into folders or jump to '..' parent, and safe file inspection.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/examples/
#>
[CmdletBinding()]
param(
    [object]$Backend,
    [int]$MaxFrames = 0,
    [string]$StartPath = ''
)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$initDir = if (-not [string]::IsNullOrWhiteSpace($StartPath) -and (Test-Path -LiteralPath $StartPath -PathType Container)) { $StartPath } else { $repoRoot }

$list = New-PSTerminalUIList -Items @() -Focused -HighlightSymbol '> ' -Block (New-PSTerminalUIBlock -Title 'Files')
$state = @{
    CurrentDir = $initDir
    Entries    = [System.Collections.Generic.List[object]]::new()
    List       = $list
    Preview    = ''
}

$loadDirectory = {
    param($st, [string]$dirPath)
    $st.CurrentDir = $dirPath
    $st.Entries.Clear()
    $st.List.Items.Clear()
    $parent = Split-Path -Path $dirPath -Parent
    if (-not [string]::IsNullOrEmpty($parent)) {
        $st.Entries.Add([PSCustomObject]@{ Name = '..'; IsDir = $true; FullName = $parent; Length = 0; LastWriteTime = $null })
        $st.List.Items.Add([PsterminalUiListItem]::new('[DIR]  ..'))
    }
    try {
        $children = Get-ChildItem -LiteralPath $dirPath -Force -ErrorAction Stop | Sort-Object @{ Expression = { -not $_.PSIsContainer } }, Name
        foreach ($ch in $children) {
            if ($ch.Name -in @('node_modules', '.git')) { continue }
            $st.Entries.Add([PSCustomObject]@{ Name = $ch.Name; IsDir = $ch.PSIsContainer; FullName = $ch.FullName; Length = $(if ($ch.PSIsContainer) { 0 } else { $ch.Length }); LastWriteTime = $ch.LastWriteTime })
            $prefix = if ($ch.PSIsContainer) { '[DIR]  ' } else { '       ' }
            $st.List.Items.Add([PsterminalUiListItem]::new("$prefix$($ch.Name)"))
        }
    }
    catch {
        $st.Preview = "Error reading directory: $($_.Exception.Message)"
    }
    $st.List.State.Select($(if ($st.Entries.Count -gt 0) { 0 } else { $null }))
}

$updatePreview = {
    param($st)
    if ($null -eq $st.List.State.Selected -or $st.List.State.Selected -ge $st.Entries.Count) { $st.Preview = ''; return }
    $entry = $st.Entries[[int]$st.List.State.Selected]
    if ($entry.IsDir) {
        $st.Preview = "Directory: $($entry.FullName)`nPress Enter to open."
    }
    else {
        $meta = "File: $($entry.Name)`nSize: $($entry.Length) bytes`nModified: $($entry.LastWriteTime)"
        try {
            if ($entry.Length -le 16384 -and $entry.Name -match '\.(ps1|psd1|psm1|md|txt|json|yml|yaml|mts)$') {
                $snippet = (Get-Content -LiteralPath $entry.FullName -TotalCount 12 -ErrorAction Stop) -join "`n"
                $st.Preview = "$meta`n---`n$snippet"
            }
            else {
                $st.Preview = "$meta`n(Binary or large file preview omitted)"
            }
        }
        catch {
            $st.Preview = "$meta`n(Unreadable: $($_.Exception.Message))"
        }
    }
}

& $loadDirectory $state $initDir
& $updatePreview $state

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - File Browser' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($e.Key -eq [PsterminalUiKey]::Enter -and $null -ne $s.List.State.Selected) {
            $entry = $s.Entries[[int]$s.List.State.Selected]
            if ($entry.IsDir) {
                & $loadDirectory $s $entry.FullName
                & $updatePreview $s
                return
            }
        }
        if ($s.List.HandleEvent($e, $s)) { & $updatePreview $s }
    }
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Length 1))
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $rows[0] -Constraints @((New-PSTerminalUIConstraint -Percentage 42), (New-PSTerminalUIConstraint -Fill 1))
    $s.List.Block = New-PSTerminalUIBlock -Title (Split-Path $s.CurrentDir -Leaf)
    $f.RenderWidget($s.List, $cols[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Metadata & Preview' -Child (New-PSTerminalUIParagraph -Text $s.Preview -Wrap)), $cols[1])
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText $s.CurrentDir -RightText 'Up/Down: Move | Enter: Open | q: Quit'), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
