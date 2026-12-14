# Data visualization widgets: Sparkline, BarChart, and Cartesian Chart (Braille & Dot plotting)

class PsterminalUiSparkline : PsterminalUiWidget {
    [double[]]$Data
    [Nullable[double]]$Max
    [PsterminalUiBlock]$Block
    [PsterminalUiDirection]$RenderDirection
    [bool]$RightToLeft
    [bool]$UseUnicode
    [PsterminalUiStyle]$AbsentStyle
    [string]$AbsentSymbol

    PsterminalUiSparkline() : base() {
        $this.Data = @()
        $this.Max = $null
        $this.Block = $null
        $this.RightToLeft = $false
        $this.UseUnicode = $true
        $this.AbsentStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
        $this.AbsentSymbol = ' '
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Green))
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $buffer.SetStyle($clipped, $this.Style)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.IsEmpty() -or $this.Data.Length -eq 0) { return }

        $maxVal = if ($null -ne $this.Max) { [double]$this.Max } else {
            $m = 0.0
            foreach ($v in $this.Data) { if ($v -gt $m) { $m = $v } }
            $m
        }
        if ($maxVal -le 0.0) { $maxVal = 1.0 }

        $levels = [PsterminalUiSymbols]::GetBarLevels($this.UseUnicode)
        $count = [Math]::Min($inner.Width, $this.Data.Length)
        $totalSteps = $inner.Height * 8

        for ($i = 0; $i -lt $count; $i++) {
            $dataIdx = if ($this.RightToLeft) { $this.Data.Length - 1 - $i } else { $i }
            $val = [Math]::Max(0.0, [Math]::Min($maxVal, $this.Data[$dataIdx]))
            $barSteps = [int][Math]::Round(($val / $maxVal) * $totalSteps)
            $colX = if ($this.RightToLeft) { $inner.Right() - 1 - $i } else { $inner.Left() + $i }

            for ($rowFromBottom = 0; $rowFromBottom -lt $inner.Height; $rowFromBottom++) {
                $y = $inner.Bottom() - 1 - $rowFromBottom
                $cellSteps = [Math]::Clamp($barSteps - ($rowFromBottom * 8), 0, 8)
                $sym = $levels[$cellSteps]
                $cell = $buffer.TryGetCell($colX, $y)
                if ($null -ne $cell) {
                    $null = $cell.SetSymbol($sym).SetStyle($this.Style)
                }
            }
        }
    }
}

class PsterminalUiBarItem {
    [string]$Label
    [double]$Value
    [string]$TextValue
    [PsterminalUiStyle]$Style

    PsterminalUiBarItem([string]$label, [double]$value) {
        $this.Label = if ($null -eq $label) { '' } else { $label }
        $this.Value = [Math]::Max(0.0, $value)
        $this.TextValue = ''
        $this.Style = [PsterminalUiStyle]::Default()
    }
}

class PsterminalUiBarChart : PsterminalUiWidget {
    [System.Collections.Generic.List[PsterminalUiBarItem]]$Bars
    [PsterminalUiBlock]$Block
    [int]$BarWidth
    [int]$BarGap
    [Nullable[double]]$Max
    [PsterminalUiDirection]$Direction
    [bool]$UseUnicode
    [PsterminalUiStyle]$BarStyle
    [PsterminalUiStyle]$ValueStyle
    [PsterminalUiStyle]$LabelStyle

    PsterminalUiBarChart() : base() {
        $this.Bars = [System.Collections.Generic.List[PsterminalUiBarItem]]::new()
        $this.Block = $null
        $this.BarWidth = 3
        $this.BarGap = 1
        $this.Max = $null
        $this.Direction = [PsterminalUiDirection]::Vertical
        $this.UseUnicode = $true
        $this.BarStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan))
        $this.ValueStyle = [PsterminalUiStyle]::Default().WithModifier([PsterminalUiModifier]::Bold)
        $this.LabelStyle = [PsterminalUiStyle]::Default()
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $buffer.SetStyle($clipped, $this.Style)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.IsEmpty() -or $this.Bars.Count -eq 0) { return }

        $maxVal = if ($null -ne $this.Max) { [double]$this.Max } else {
            $m = 0.0
            foreach ($b in $this.Bars) { if ($b.Value -gt $m) { $m = $b.Value } }
            $m
        }
        if ($maxVal -le 0.0) { $maxVal = 1.0 }

        if ($this.Direction -eq [PsterminalUiDirection]::Horizontal) {
            $maxLabelW = 0
            foreach ($b in $this.Bars) {
                $lw = [PsterminalUiUnicode]::GetDisplayWidth($b.Label)
                if ($lw -gt $maxLabelW) { $maxLabelW = $lw }
            }
            $labelColW = [Math]::Min([Math]::Max(4, $maxLabelW), [int][Math]::Floor($inner.Width * 0.4))
            $barMaxW = [Math]::Max(1, $inner.Width - $labelColW - 1)
            $fractions = [PsterminalUiSymbols]::GetHorizontalBlockFractions($this.UseUnicode)

            $y = $inner.Y
            foreach ($b in $this.Bars) {
                if ($y -ge $inner.Bottom()) { break }
                $null = $buffer.SetStringN($inner.X, $y, $b.Label, $labelColW, $this.Style.Patch($this.LabelStyle))
                $ratio = [Math]::Clamp($b.Value / $maxVal, 0.0, 1.0)
                $exact = $barMaxW * $ratio
                $full = [int][Math]::Floor($exact)
                $fracIdx = [int][Math]::Floor(($exact - $full) * 8.0)
                $bStyle = $this.Style.Patch($this.BarStyle).Patch($b.Style)
                $bx = $inner.X + $labelColW + 1
                for ($c = 0; $c -lt $full; $c++) {
                    $cell = $buffer.TryGetCell($bx + $c, $y)
                    if ($null -ne $cell) { $null = $cell.SetSymbol('█').SetStyle($bStyle) }
                }
                if ($this.UseUnicode -and $fracIdx -gt 0 -and ($bx + $full) -lt $inner.Right()) {
                    $cell = $buffer.TryGetCell($bx + $full, $y)
                    if ($null -ne $cell) { $null = $cell.SetSymbol($fractions[$fracIdx]).SetStyle($bStyle) }
                }
                $valTxt = if (-not [string]::IsNullOrEmpty($b.TextValue)) { $b.TextValue } else { "$([Math]::Round($b.Value, 1))" }
                $vx = [Math]::Min($inner.Right() - $valTxt.Length, $bx + $full + 1)
                if ($vx -ge $bx) {
                    $null = $buffer.SetStringN($vx, $y, $valTxt, $inner.Right() - $vx, $this.Style.Patch($this.ValueStyle))
                }
                $y += 1 + $this.BarGap
            }
            return
        }

        # Vertical bars
        $hasLabels = $false
        foreach ($b in $this.Bars) { if (-not [string]::IsNullOrEmpty($b.Label)) { $hasLabels = $true; break } }
        $labelH = if ($hasLabels -and $inner.Height -ge 2) { 1 } else { 0 }
        $chartH = [Math]::Max(1, $inner.Height - $labelH)
        $levels = [PsterminalUiSymbols]::GetBarLevels($this.UseUnicode)
        $totalSteps = $chartH * 8

        $curX = $inner.X
        foreach ($b in $this.Bars) {
            if ($curX -ge $inner.Right()) { break }
            $bw = [Math]::Min([Math]::Max(1, $this.BarWidth), $inner.Right() - $curX)
            $ratio = [Math]::Clamp($b.Value / $maxVal, 0.0, 1.0)
            $steps = [int][Math]::Round($ratio * $totalSteps)
            $bStyle = $this.Style.Patch($this.BarStyle).Patch($b.Style)

            for ($rFromBottom = 0; $rFromBottom -lt $chartH; $rFromBottom++) {
                $y = $inner.Y + $chartH - 1 - $rFromBottom
                $cellSteps = [Math]::Clamp($steps - ($rFromBottom * 8), 0, 8)
                $sym = $levels[$cellSteps]
                for ($dx = 0; $dx -lt $bw; $dx++) {
                    $cell = $buffer.TryGetCell($curX + $dx, $y)
                    if ($null -ne $cell) { $null = $cell.SetSymbol($sym).SetStyle($bStyle) }
                }
            }

            $valTxt = if (-not [string]::IsNullOrEmpty($b.TextValue)) { $b.TextValue } else { "$([Math]::Round($b.Value, 0))" }
            if ($steps -gt 0 -and $valTxt.Length -le $bw) {
                $vy = $inner.Y + $chartH - 1
                $null = $buffer.SetStringN($curX, $vy, $valTxt, $bw, $bStyle.Patch($this.ValueStyle))
            }

            if ($labelH -gt 0) {
                $ly = $inner.Y + $chartH
                $null = $buffer.SetStringN($curX, $ly, $b.Label, $bw, $this.Style.Patch($this.LabelStyle))
            }

            $curX += $bw + $this.BarGap
        }
    }
}

class PsterminalUiChartDataset {
    [string]$Name
    [double[][]]$Points
    [PsterminalUiChartGraphType]$GraphType
    [PsterminalUiChartMarker]$Marker
    [PsterminalUiStyle]$Style

    PsterminalUiChartDataset([string]$name, [double[][]]$points) {
        $this.Name = if ($null -eq $name) { '' } else { $name }
        if ($null -eq $points) { $this.Points = [double[][]]::new(0) }
        else { $this.Points = $points }
        $this.GraphType = [PsterminalUiChartGraphType]::Line
        $this.Marker = [PsterminalUiChartMarker]::Braille
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan))
    }
}

class PsterminalUiChart : PsterminalUiWidget {
    [System.Collections.Generic.List[PsterminalUiChartDataset]]$Datasets
    [PsterminalUiBlock]$Block
    [string]$XTitle
    [string]$YTitle
    [double[]]$XBounds
    [double[]]$YBounds
    [string[]]$XLabels
    [string[]]$YLabels
    [bool]$ShowLegend
    [bool]$UseUnicode

    PsterminalUiChart() : base() {
        $this.Datasets = [System.Collections.Generic.List[PsterminalUiChartDataset]]::new()
        $this.Block = $null
        $this.XTitle = ''
        $this.YTitle = ''
        $this.XBounds = @(0.0, 100.0)
        $this.YBounds = @(0.0, 100.0)
        $this.XLabels = @()
        $this.YLabels = @()
        $this.ShowLegend = $true
        $this.UseUnicode = $true
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $buffer.SetStyle($clipped, $this.Style)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.Width -lt 4 -or $inner.Height -lt 3) { return }

        # Reserve left gutter for Y labels and bottom row for X labels
        $yLabelW = 0
        foreach ($yl in $this.YLabels) {
            $w = [PsterminalUiUnicode]::GetDisplayWidth($yl)
            if ($w -gt $yLabelW) { $yLabelW = $w }
        }
        $leftAxisX = $inner.X + [Math]::Min($yLabelW, [int][Math]::Floor($inner.Width * 0.3))
        $bottomRowH = if ($this.XLabels.Length -gt 0 -or (-not [string]::IsNullOrEmpty($this.XTitle))) { 2 } else { 1 }
        $plotArea = [PsterminalUiRect]::new(
            $leftAxisX + 1,
            $inner.Y,
            [Math]::Max(1, $inner.Right() - ($leftAxisX + 1)),
            [Math]::Max(1, $inner.Height - $bottomRowH)
        )
        $axisY = $plotArea.Bottom()

        # Draw axes
        $vChar = if ($this.UseUnicode) { '│' } else { '|' }
        $hChar = if ($this.UseUnicode) { '─' } else { '-' }
        $corner = if ($this.UseUnicode) { '└' } else { '+' }

        for ($py = $plotArea.Top(); $py -lt $axisY; $py++) {
            $c = $buffer.TryGetCell($leftAxisX, $py)
            if ($null -ne $c) { $null = $c.SetSymbol($vChar).SetStyle($this.Style) }
        }
        for ($px = $plotArea.Left(); $px -lt $plotArea.Right(); $px++) {
            $c = $buffer.TryGetCell($px, $axisY)
            if ($null -ne $c) { $null = $c.SetSymbol($hChar).SetStyle($this.Style) }
        }
        $cc = $buffer.TryGetCell($leftAxisX, $axisY)
        if ($null -ne $cc) { $null = $cc.SetSymbol($corner).SetStyle($this.Style) }

        # Draw Y labels
        if ($this.YLabels.Length -gt 0 -and $yLabelW -gt 0) {
            for ($i = 0; $i -lt $this.YLabels.Length; $i++) {
                $ratio = if ($this.YLabels.Length -eq 1) { 0.0 } else { [double]$i / ($this.YLabels.Length - 1) }
                $ly = [int][Math]::Round(($axisY - 1) - $ratio * [Math]::Max(0, $plotArea.Height - 1))
                $null = $buffer.SetStringN($inner.X, $ly, $this.YLabels[$i], $leftAxisX - $inner.X, $this.Style)
            }
        }
        # Draw X labels
        if ($this.XLabels.Length -gt 0 -and ($axisY + 1) -lt $inner.Bottom()) {
            for ($i = 0; $i -lt $this.XLabels.Length; $i++) {
                $lbl = $this.XLabels[$i]
                $lw = [PsterminalUiUnicode]::GetDisplayWidth($lbl)
                $ratio = if ($this.XLabels.Length -eq 1) { 0.0 } else { [double]$i / ($this.XLabels.Length - 1) }
                $lx = $plotArea.Left() + [int][Math]::Round($ratio * [Math]::Max(0, $plotArea.Width - $lw))
                $null = $buffer.SetStringN($lx, $axisY + 1, $lbl, $plotArea.Right() - $lx, $this.Style)
            }
        }

        $xMin = $this.XBounds[0]; $xMax = $this.XBounds[1]
        $yMin = $this.YBounds[0]; $yMax = $this.YBounds[1]
        $xSpan = if ($xMax -eq $xMin) { 1.0 } else { $xMax - $xMin }
        $ySpan = if ($yMax -eq $yMin) { 1.0 } else { $yMax - $yMin }

        # Plot each dataset
        foreach ($ds in $this.Datasets) {
            if ($ds.Points.Length -eq 0) { continue }
            $dsStyle = $this.Style.Patch($ds.Style)

            if ($ds.Marker -eq [PsterminalUiChartMarker]::Braille -and $this.UseUnicode) {
                $subW = $plotArea.Width * 2
                $subH = $plotArea.Height * 4
                $grid = @{} # "cx,cy" -> mask

                $plotSubPixel = {
                    param([int]$sx, [int]$sy)
                    if ($sx -lt 0 -or $sx -ge $subW -or $sy -lt 0 -or $sy -ge $subH) { return }
                    $cx = [int][Math]::Floor($sx / 2.0)
                    $cy = [int][Math]::Floor($sy / 4.0)
                    $dx = $sx % 2
                    $dy = $sy % 4
                    $key = "$cx,$cy"
                    $bit = [PsterminalUiSymbols]::BrailleBits[$dy, $dx]
                    if ($grid.ContainsKey($key)) { $grid[$key] = $grid[$key] -bor $bit }
                    else { $grid[$key] = $bit }
                }

                $prevSx = $null; $prevSy = $null
                foreach ($pt in $ds.Points) {
                    if ($pt.Length -lt 2) { continue }
                    $sx = [int][Math]::Round((($pt[0] - $xMin) / $xSpan) * ($subW - 1))
                    $sy = ($subH - 1) - [int][Math]::Round((($pt[1] - $yMin) / $ySpan) * ($subH - 1))
                    if ($ds.GraphType -eq [PsterminalUiChartGraphType]::Line -and $null -ne $prevSx) {
                        # Bresenham line between subpixels
                        $x0 = $prevSx; $y0 = $prevSy; $x1 = $sx; $y1 = $sy
                        $dx = [Math]::Abs($x1 - $x0); $dy = -[Math]::Abs($y1 - $y0)
                        $stepX = if ($x0 -lt $x1) { 1 } else { -1 }
                        $stepY = if ($y0 -lt $y1) { 1 } else { -1 }
                        $err = $dx + $dy
                        while ($true) {
                            & $plotSubPixel $x0 $y0
                            if ($x0 -eq $x1 -and $y0 -eq $y1) { break }
                            $e2 = 2 * $err
                            if ($e2 -ge $dy) { $err += $dy; $x0 += $stepX }
                            if ($e2 -le $dx) { $err += $dx; $y0 += $stepY }
                        }
                    }
                    else {
                        & $plotSubPixel $sx $sy
                    }
                    $prevSx = $sx; $prevSy = $sy
                }

                foreach ($kvp in $grid.GetEnumerator()) {
                    $coords = $kvp.Key.Split(',')
                    $gx = $plotArea.Left() + [int]$coords[0]
                    $gy = $plotArea.Top() + [int]$coords[1]
                    $ch = [string][char](0x2800 + [int]$kvp.Value)
                    $c = $buffer.TryGetCell($gx, $gy)
                    if ($null -ne $c) { $null = $c.SetSymbol($ch).SetStyle($dsStyle) }
                }
            }
            else {
                $sym = switch ($ds.Marker) {
                    ([PsterminalUiChartMarker]::Block) { if ($this.UseUnicode) { '█' } else { '#' } }
                    ([PsterminalUiChartMarker]::HalfBlock) { if ($this.UseUnicode) { '▄' } else { '=' } }
                    default { if ($this.UseUnicode) { '•' } else { '*' } }
                }
                foreach ($pt in $ds.Points) {
                    if ($pt.Length -lt 2) { continue }
                    if ($pt[0] -lt $xMin -or $pt[0] -gt $xMax -or $pt[1] -lt $yMin -or $pt[1] -gt $yMax) { continue }
                    $px = $plotArea.Left() + [int][Math]::Round((($pt[0] - $xMin) / $xSpan) * [Math]::Max(0, $plotArea.Width - 1))
                    $py = ($plotArea.Bottom() - 1) - [int][Math]::Round((($pt[1] - $yMin) / $ySpan) * [Math]::Max(0, $plotArea.Height - 1))
                    $c = $buffer.TryGetCell($px, $py)
                    if ($null -ne $c) { $null = $c.SetSymbol($sym).SetStyle($dsStyle) }
                }
            }
        }

        # Render optional legend in top-right of plotArea
        if ($this.ShowLegend -and $this.Datasets.Count -gt 0 -and $plotArea.Width -ge 8) {
            $ly = $plotArea.Top()
            foreach ($ds in $this.Datasets) {
                if ([string]::IsNullOrEmpty($ds.Name) -or $ly -ge $plotArea.Bottom()) { continue }
                $lbl = "■ $($ds.Name)"
                $lw = [PsterminalUiUnicode]::GetDisplayWidth($lbl)
                if ($lw -lt $plotArea.Width) {
                    $null = $buffer.SetStringN($plotArea.Right() - $lw, $ly, $lbl, $lw, $this.Style.Patch($ds.Style))
                    $ly++
                }
            }
        }
    }
}

