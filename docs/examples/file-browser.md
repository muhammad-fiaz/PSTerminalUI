---
title: Interactive File Browser Tutorial
description: Build a real PowerShell terminal file explorer with directory traversal, file metadata inspection, and text preview using List and Paragraph.
keywords:
  - PowerShell file browser TUI
  - PSTerminalUI filesystem navigation
  - List Paragraph split pane
  - terminal directory viewer
---

# Building an Interactive File Browser

This tutorial creates a functional filesystem explorer that reads live directories via `Get-ChildItem`, navigates into subdirectories and parent (`..`) entries with `Enter`, and renders safe text previews inside a side-by-side detail panel.

## Complete Runnable Implementation

Save as `file-browser.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

$startDir = (Get-Location).Path
$list = New-PSTerminalUIList -Items @() -Focused -HighlightSymbol '> ' -Block (New-PSTerminalUIBlock -Title (Split-Path $startDir -Leaf))

$state = @{
    CurrentDir = $startDir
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
        $items = Get-ChildItem -LiteralPath $dirPath -Force -ErrorAction Stop | Sort-Object @{ Expression = { -not $_.PSIsContainer } }, Name
        foreach ($entry in $items) {
            if ($entry.Name -in @('node_modules', '.git')) { continue }
            $st.Entries.Add([PSCustomObject]@{
                Name          = $entry.Name
                IsDir         = $entry.PSIsContainer
                FullName      = $entry.FullName
                Length        = if ($entry.PSIsContainer) { 0 } else { $entry.Length }
                LastWriteTime = $entry.LastWriteTime
            })
            $tag = if ($entry.PSIsContainer) { '[DIR]  ' } else { '       ' }
            $st.List.Items.Add([PsterminalUiListItem]::new("$tag$($entry.Name)"))
        }
    }
    catch {
        $st.Preview = "Unable to read folder: $($_.Exception.Message)"
    }

    $st.List.State.Select($(if ($st.Entries.Count -gt 0) { 0 } else { $null }))
}

$refreshPreview = {
    param($st)
    if ($null -eq $st.List.State.Selected -or $st.List.State.Selected -ge $st.Entries.Count) {
        $st.Preview = ''
        return
    }
    $sel = $st.Entries[[int]$st.List.State.Selected]
    if ($sel.IsDir) {
        $st.Preview = "Directory: $($sel.FullName)`nPress Enter to open."
        return
    }

    $header = "File: $($sel.Name)`nSize: $($sel.Length) bytes`nModified: $($sel.LastWriteTime)"
    if ($sel.Length -le 16384 -and $sel.Name -match '\.(ps1|psd1|psm1|md|txt|json|yml|yaml)$') {
        try {
            $lines = (Get-Content -LiteralPath $sel.FullName -TotalCount 12 -ErrorAction Stop) -join "`n"
            $st.Preview = "$header`n---`n$lines"
        }
        catch {
            $st.Preview = "$header`n(Unreadable: $($_.Exception.Message))"
        }
    }
    else {
        $st.Preview = "$header`n(Binary or large file preview omitted)"
    }
}

& $loadDirectory $state $startDir
& $refreshPreview $state

$app = New-PSTerminalUIApplication -Title 'File Browser' -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) {
            return 'Quit'
        }
        if ($ev.Key -eq [PsterminalUiKey]::Enter -and $null -ne $st.List.State.Selected) {
            $entry = $st.Entries[[int]$st.List.State.Selected]
            if ($entry.IsDir) {
                & $loadDirectory $st $entry.FullName
                & $refreshPreview $st
                return
            }
        }
        if ($st.List.HandleEvent($ev, $st)) {
            & $refreshPreview $st
        }
    }
} -View {
    param($frame, $st, $application)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $rows[0] -Constraints @(
        (New-PSTerminalUIConstraint -Percentage 42),
        (New-PSTerminalUIConstraint -Fill 1)
    )

    $st.List.Block = New-PSTerminalUIBlock -Title (Split-Path $st.CurrentDir -Leaf)
    $previewPanel = New-PSTerminalUIPanel -Title 'Metadata & Preview' -Child (New-PSTerminalUIParagraph -Text $st.Preview -Wrap)
    $footer = New-PSTerminalUIStatus -LeftText $st.CurrentDir -RightText 'Up/Down: Move | Enter: Open | q: Quit'

    $frame.RenderWidget($st.List, $cols[0])
    $frame.RenderWidget($previewPanel, $cols[1])
    $frame.RenderWidget($footer, $rows[1])
}

Start-PSTerminalUIApplication -Application $app
```

## Key Security & Performance Guards

- Only small text files (`<= 16 KB` and known text extensions) are read for inline preview so navigating folders containing large binaries never stalls frame redraws or leaks control sequences onto the live screen.
- Folder read permission errors are caught safely via `try/catch` and shown in the preview pane without crashing the UI.

- Next: [Grid Calculator App](/examples/calculator)
