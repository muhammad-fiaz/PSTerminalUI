# Clear widget to reset or fill an area prior to overlay rendering

class PsterminalUiClear : PsterminalUiWidget {
    [string]$FillSymbol

    PsterminalUiClear() : base() {
        $this.FillSymbol = ' '
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $sym = if ([string]::IsNullOrEmpty($this.FillSymbol)) { ' ' } else { $this.FillSymbol }
        for ($y = $clipped.Top(); $y -lt $clipped.Bottom(); $y++) {
            for ($x = $clipped.Left(); $x -lt $clipped.Right(); $x++) {
                $cell = $buffer.TryGetCell($x, $y)
                if ($null -ne $cell) {
                    $cell.Reset()
                    $null = $cell.SetSymbol($sym).SetStyle($this.Style)
                }
            }
        }
    }
}
