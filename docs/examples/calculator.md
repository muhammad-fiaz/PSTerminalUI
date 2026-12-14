---
title: Interactive Grid Calculator Tutorial
description: Build a terminal calculator combining New-PSTerminalUIGrid button matrices, mouse clicks, keyboard digits, validation, and calculation history.
keywords:
  - PowerShell calculator TUI
  - New-PSTerminalUIGrid Button click
  - mouse keyboard calculator PSTerminalUI
  - grid UI layout PowerShell
---

# Building a Grid Calculator Application

This tutorial demonstrates how `New-PSTerminalUIGrid`, `New-PSTerminalUIButton`, mouse click events (`-EnableMouse`), keyboard handling, and safe expression validation compose together into an interactive calculator.

## Complete Runnable Implementation

Save as `calculator-app.ps1`:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force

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
    New-PSTerminalUIButton -Label $k -OnClick {
        param($btn, $st)
        if ($btn.Label -eq '=') { & $evaluate $st }
        else { $st.Expression += $btn.Label }
    }
}

$app = New-PSTerminalUIApplication -Title 'Grid Calculator' -EnableMouse -State $state -Update {
    param($st, $ev, $application)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PsterminalUiKey]::Enter -or $ev.Character -eq '=') { & $evaluate $st; return }
        if ($ev.Key -eq [PsterminalUiKey]::Backspace -and $st.Expression.Length -gt 0) {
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
    elseif ($ev -is [PsterminalUiMouseEvent]) {
        foreach ($btn in $buttons) {
            if ($btn.HandleEvent($ev, $st)) { break }
        }
    }
} -View {
    param($frame, $st, $application)
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 36),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $leftRows = Split-PSTerminalUILayout -Direction Vertical -Area $cols[0] -Constraints @(
        (New-PSTerminalUIConstraint -Length 4),
        (New-PSTerminalUIConstraint -Fill 1)
    )

    $display = "Expr:   $($st.Expression)`nResult: $($st.Result) $(if ($st.Error) { "[$($st.Error)]" })"
    $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Calculator' -Child (New-PSTerminalUITextWidget -Text $display)), $leftRows[0])

    $gridItems = for ($i = 0; $i -lt $buttons.Length; $i++) {
        @{ Widget = $buttons[$i]; Row = [int][Math]::Floor($i / 4); Column = ($i % 4) }
    }
    $grid = New-PSTerminalUIGrid `
        -Rows @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1)) `
        -Columns @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1)) `
        -Items $gridItems

    $frame.RenderWidget($grid, $leftRows[1])
    $frame.RenderWidget((New-PSTerminalUIPanel -Title 'History (Enter/= Eval | c Clear | q Exit)' -Child (New-PSTerminalUIParagraph -Text ($st.History -join "`n") -Wrap)), $cols[1])
}

Start-PSTerminalUIApplication -Application $app
```

## Security Best Practice

Rather than calling `Invoke-Expression` on raw input strings, the calculator restricts input strictly via regex allowlist (`^[0-9\+\-\*\/\.\(\)\s]+$`) and evaluates arithmetic safely through `[System.Data.DataTable]::Compute`.

- Next: [Tabbed Developer Dashboard](/examples/developer-dashboard)
