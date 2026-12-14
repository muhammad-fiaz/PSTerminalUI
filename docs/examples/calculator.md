---
title: Interactive Grid Calculator Tutorial
description: Build a terminal calculator combining New-PSTUIGrid button matrices, mouse clicks, keyboard digits, validation, and calculation history.
keywords:
  - PowerShell calculator TUI
  - New-PSTUIGrid Button click
  - mouse keyboard calculator PSTUI
  - grid UI layout PowerShell
---

# Building a Grid Calculator Application

This tutorial demonstrates how `New-PSTUIGrid`, `New-PSTUIButton`, mouse click events (`-EnableMouse`), keyboard handling, and safe expression validation compose together into an interactive calculator.

## Complete Runnable Implementation

Save as `calculator-app.ps1`:

```powershell
Import-Module .\PSTUI.psd1 -Force

$state = @{
    Expression = '12 + 30'
    Result     = '42'
    Error      = ''
    History    = [System.Collections.Generic.List[string]]::new()
}

$evaluate = {
    param($st)
    if ($st.Expression -notmatch '^[0-9\+\-\*\/\.\(\)\s]+$') {
        $st.Error = 'Allowed: digits, spaces, parentheses, + - * /'
        return
    }
    try {
        $table = [System.Data.DataTable]::new()
        $computed = $table.Compute($st.Expression, '')
        $st.Result = [string]$computed
        $st.Error = ''
        $st.History.Insert(0, "$($st.Expression) = $($st.Result)")
        if ($st.History.Count -gt 6) { $st.History.RemoveAt(6) }
    }
    catch {
        $st.Error = 'Invalid expression'
    }
}

$keys = @('7', '8', '9', '/', '4', '5', '6', '*', '1', '2', '3', '-', '0', '.', '=', '+')
$buttons = foreach ($k in $keys) {
    New-PSTUIButton -Label $k -OnClick {
        param($btn, $st)
        if ($btn.Label -eq '=') { & $evaluate $st }
        else { $st.Expression += $btn.Label }
    }
}

$app = New-PSTUIApplication -Title 'Grid Calculator' -EnableMouse -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PstuiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PstuiKey]::Enter -or $ev.Character -eq '=') { & $evaluate $st; return }
        if ($ev.Key -eq [PstuiKey]::Backspace -and $st.Expression.Length -gt 0) {
            $st.Expression = $st.Expression.Substring(0, $st.Expression.Length - 1)
            return
        }
        if ($ev.Character -eq 'c') {
            $st.Expression = ''
            $st.Result = '0'
            $st.Error = ''
            return
        }
        if ($ev.Character -match '^[0-9\+\-\*\/\.\(\) ]$') {
            $st.Expression += $ev.Character
            return
        }
    }
    elseif ($ev -is [PstuiMouseEvent]) {
        foreach ($btn in $buttons) {
            if ($btn.HandleEvent($ev, $st)) { break }
        }
    }
} -View {
    param($frame, $st, $application)
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 36),
        (New-PSTUIConstraint -Fill 1)
    )
    $leftRows = Split-PSTUILayout -Direction Vertical -Area $cols[0] -Constraints @(
        (New-PSTUIConstraint -Length 4),
        (New-PSTUIConstraint -Fill 1)
    )

    $display = "Expr:   $($st.Expression)`nResult: $($st.Result) $(if ($st.Error) { "[$($st.Error)]" })"
    $frame.RenderWidget((New-PSTUIPanel -Title 'Calculator' -Child (New-PSTUITextWidget -Text $display)), $leftRows[0])

    $gridItems = for ($i = 0; $i -lt $buttons.Length; $i++) {
        @{ Widget = $buttons[$i]; Row = [int][Math]::Floor($i / 4); Column = ($i % 4) }
    }
    $grid = New-PSTUIGrid `
        -Rows @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1)) `
        -Columns @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1)) `
        -Items $gridItems

    $frame.RenderWidget($grid, $leftRows[1])
    $frame.RenderWidget((New-PSTUIPanel -Title 'History (Enter/= Eval | c Clear | q Exit)' -Child (New-PSTUIParagraph -Text ($st.History -join "`n") -Wrap)), $cols[1])
}

Start-PSTUIApplication -Application $app
```

## Security Best Practice

Rather than calling `Invoke-Expression` on raw input strings, the calculator restricts input strictly via regex allowlist (`^[0-9\+\-\*\/\.\(\)\s]+$`) and evaluates arithmetic safely through `[System.Data.DataTable]::Compute`.

- Next: [Tabbed Developer Dashboard](/examples/developer-dashboard)
