<#
.SYNOPSIS
    Interactive Terminal Calculator built with Grid Buttons, Input validation, and calculation history.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{ Expression = '12 + 30'; Result = '42'; Error = ''; History = [System.Collections.Generic.List[string]]::new() }
$evalExpr = {
    param($st)
    if ($st.Expression -notmatch '^[0-9\+\-\*\/\.\(\)\s]+$') {
        $st.Error = 'Only digits, spaces, parentheses, and + - * / allowed'
        return
    }
    try {
        $dt = [System.Data.DataTable]::new()
        $val = $dt.Compute($st.Expression, '')
        $st.Result = [string]$val
        $st.Error = ''
        $st.History.Insert(0, "$($st.Expression) = $($st.Result)")
        if ($st.History.Count -gt 6) { $st.History.RemoveAt(6) }
    }
    catch {
        $st.Error = 'Invalid expression'
    }
}

$labels = @('7', '8', '9', '/', '4', '5', '6', '*', '1', '2', '3', '-', '0', '.', '=', '+')
$buttons = foreach ($lbl in $labels) {
    $cap = $lbl
    New-PSTerminalUIButton -Label $cap -OnClick {
        param($b, $st)
        if ($b.Label -eq '=') { & $evalExpr $st }
        else { $st.Expression += $b.Label }
    }
}

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Calculator' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($e.Key -eq [PsterminalUiKey]::Enter -or $e.Character -eq '=') { & $evalExpr $s; return }
        if ($e.Key -eq [PsterminalUiKey]::Backspace -and $s.Expression.Length -gt 0) {
            $s.Expression = $s.Expression.Substring(0, $s.Expression.Length - 1); return
        }
        if ($e.Character -eq 'c') { $s.Expression = ''; $s.Result = '0'; $s.Error = ''; return }
        if ($e.Character -match '^[0-9\+\-\*\/\.\(\) ]$') { $s.Expression += $e.Character; return }
    }
    elseif ($e -is [PsterminalUiMouseEvent]) {
        foreach ($btn in $buttons) { if ($btn.HandleEvent($e, $s)) { break } }
    }
} -View {
    param($f, $s)
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 36), (New-PSTerminalUIConstraint -Fill 1))
    $leftRows = Split-PSTerminalUILayout -Direction Vertical -Area $cols[0] -Constraints @((New-PSTerminalUIConstraint -Length 4), (New-PSTerminalUIConstraint -Fill 1))

    $displayText = "Expr:   $($s.Expression)`nResult: $($s.Result) $(if ($s.Error) { "[$($s.Error)]" })"
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Calculator Display' -Child (New-PSTerminalUITextWidget -Text $displayText)), $leftRows[0])

    $gridItems = for ($i = 0; $i -lt $buttons.Length; $i++) {
        @{ Widget = $buttons[$i]; Row = [int][Math]::Floor($i / 4); Column = ($i % 4) }
    }
    $grid = New-PSTerminalUIGrid -Rows @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1)) -Columns @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Fill 1)) -Items $gridItems
    $f.RenderWidget($grid, $leftRows[1])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'History (Enter/Click = | c Clear | q Exit)' -Child (New-PSTerminalUIParagraph -Text ($s.History -join "`n") -Wrap)), $cols[1])
}
Start-PSTerminalUIApplication -Application $app
