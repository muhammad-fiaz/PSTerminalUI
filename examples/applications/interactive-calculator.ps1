<#
.SYNOPSIS
    Interactive Terminal Calculator built with Grid Buttons, Input validation, and calculation history.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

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
    New-PSTUIButton -Label $cap -OnClick {
        param($b, $st)
        if ($b.Label -eq '=') { & $evalExpr $st }
        else { $st.Expression += $b.Label }
    }
}

$app = New-PSTUIApplication -Title 'PSTUI - Calculator' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($e.Key -eq [PstuiKey]::Enter -or $e.Character -eq '=') { & $evalExpr $s; return }
        if ($e.Key -eq [PstuiKey]::Backspace -and $s.Expression.Length -gt 0) {
            $s.Expression = $s.Expression.Substring(0, $s.Expression.Length - 1); return
        }
        if ($e.Character -eq 'c') { $s.Expression = ''; $s.Result = '0'; $s.Error = ''; return }
        if ($e.Character -match '^[0-9\+\-\*\/\.\(\) ]$') { $s.Expression += $e.Character; return }
    }
    elseif ($e -is [PstuiMouseEvent]) {
        foreach ($btn in $buttons) { if ($btn.HandleEvent($e, $s)) { break } }
    }
} -View {
    param($f, $s)
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 36), (New-PSTUIConstraint -Fill 1))
    $leftRows = Split-PSTUILayout -Direction Vertical -Area $cols[0] -Constraints @((New-PSTUIConstraint -Length 4), (New-PSTUIConstraint -Fill 1))

    $displayText = "Expr:   $($s.Expression)`nResult: $($s.Result) $(if ($s.Error) { "[$($s.Error)]" })"
    $f.RenderWidget((New-PSTUIPanel -Title 'Calculator Display' -Child (New-PSTUITextWidget -Text $displayText)), $leftRows[0])

    $gridItems = for ($i = 0; $i -lt $buttons.Length; $i++) {
        @{ Widget = $buttons[$i]; Row = [int][Math]::Floor($i / 4); Column = ($i % 4) }
    }
    $grid = New-PSTUIGrid -Rows @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1)) -Columns @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Fill 1)) -Items $gridItems
    $f.RenderWidget($grid, $leftRows[1])
    $f.RenderWidget((New-PSTUIPanel -Title 'History (Enter/Click = | c Clear | q Exit)' -Child (New-PSTUIParagraph -Text ($s.History -join "`n") -Wrap)), $cols[1])
}
Start-PSTUIApplication -Application $app
