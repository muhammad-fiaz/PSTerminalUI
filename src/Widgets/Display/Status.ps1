# Status display widgets: Spinner, StatusBar, Badge, and Breadcrumb

class PstuiSpinner : PstuiWidget {
    [PstuiSpinnerStyle]$SpinnerStyle
    [string]$Label
    [int]$FrameIndex
    [bool]$Unicode

    PstuiSpinner() : base() {
        $this.SpinnerStyle = [PstuiSpinnerStyle]::Dots
        $this.Label = ''
        $this.FrameIndex = 0
        $this.Unicode = $true
        $this.Style = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan))
    }

    [string] CurrentFrame() {
        $frames = [PstuiSymbols]::GetSpinnerFrames($this.SpinnerStyle, $this.Unicode)
        return $frames[$this.FrameIndex % $frames.Length]
    }

    [void] Advance() {
        $frames = [PstuiSymbols]::GetSpinnerFrames($this.SpinnerStyle, $this.Unicode)
        $this.FrameIndex = ($this.FrameIndex + 1) % $frames.Length
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $frames = [PstuiSymbols]::GetSpinnerFrames($this.SpinnerStyle, $this.Unicode)
        $sym = $frames[$this.FrameIndex % $frames.Length]
        $text = if ([string]::IsNullOrEmpty($this.Label)) { $sym } else { "$sym $($this.Label)" }
        $null = $buffer.SetStringN($clipped.X, $clipped.Y, $text, $clipped.Width, $this.Style)
    }
}

class PstuiStatus : PstuiWidget {
    [string]$LeftText
    [string]$CenterText
    [string]$RightText
    [PstuiStatusLevel]$Level

    PstuiStatus() : base() {
        $this.LeftText = ''
        $this.CenterText = ''
        $this.RightText = ''
        $this.Level = [PstuiStatusLevel]::Neutral
        $this.Style = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithBg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
    }

    hidden [PstuiStyle] ResolveLevelStyle() {
        switch ($this.Level) {
            ([PstuiStatusLevel]::Info) { return [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithBg([PstuiColor]::Named([PstuiColorKind]::Blue)) }
            ([PstuiStatusLevel]::Success) { return [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Green)) }
            ([PstuiStatusLevel]::Warning) { return [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Yellow)) }
            ([PstuiStatusLevel]::Error) { return [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithBg([PstuiColor]::Named([PstuiColorKind]::Red)) }
        }
        return $this.Style
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $st = $this.ResolveLevelStyle().Patch($this.Style)
        if ($this.Level -ne [PstuiStatusLevel]::Neutral) {
            $st = $this.Style.Patch($this.ResolveLevelStyle())
        }
        $rowRect = [PstuiRect]::new($clipped.X, $clipped.Y, $clipped.Width, 1)
        $buffer.SetStyle($rowRect, $st)

        if (-not [string]::IsNullOrEmpty($this.LeftText)) {
            $null = $buffer.SetStringN($clipped.X, $clipped.Y, $this.LeftText, $clipped.Width, $st)
        }
        if (-not [string]::IsNullOrEmpty($this.CenterText)) {
            $cw = [PstuiUnicode]::GetDisplayWidth($this.CenterText)
            $cx = $clipped.X + [Math]::Max(0, [int][Math]::Floor(($clipped.Width - $cw) / 2.0))
            $null = $buffer.SetStringN($cx, $clipped.Y, $this.CenterText, $clipped.Right() - $cx, $st)
        }
        if (-not [string]::IsNullOrEmpty($this.RightText)) {
            $rw = [Math]::Min($clipped.Width, [PstuiUnicode]::GetDisplayWidth($this.RightText))
            $rx = $clipped.Right() - $rw
            $null = $buffer.SetStringN($rx, $clipped.Y, $this.RightText, $rw, $st)
        }
    }
}

class PstuiBadge : PstuiWidget {
    [string]$Text

    PstuiBadge([string]$text) : base() {
        $this.Text = if ($null -eq $text) { '' } else { $text }
        $this.Style = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $display = " $($this.Text) "
        $null = $buffer.SetStringN($clipped.X, $clipped.Y, $display, $clipped.Width, $this.Style)
    }
}

class PstuiBreadcrumb : PstuiWidget {
    [string[]]$Segments
    [string]$Separator
    [PstuiStyle]$ActiveStyle
    [PstuiStyle]$SeparatorStyle

    PstuiBreadcrumb([string[]]$segments) : base() {
        if ($null -eq $segments) { $this.Segments = [string[]]::new(0) }
        else { $this.Segments = $segments }
        $this.Separator = ' / '
        $this.Style = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Gray))
        $this.ActiveStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithModifier([PstuiModifier]::Bold)
        $this.SeparatorStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty() -or $this.Segments.Length -eq 0) { return }

        $curX = $clipped.X
        for ($i = 0; $i -lt $this.Segments.Length; $i++) {
            if ($curX -ge $clipped.Right()) { break }
            $isLast = ($i -eq ($this.Segments.Length - 1))
            $segSt = if ($isLast) { $this.Style.Patch($this.ActiveStyle) } else { $this.Style }
            $endP = $buffer.SetStringN($curX, $clipped.Y, $this.Segments[$i], $clipped.Right() - $curX, $segSt)
            $curX = $endP.X
            if (-not $isLast -and $curX -lt $clipped.Right()) {
                $endSep = $buffer.SetStringN($curX, $clipped.Y, $this.Separator, $clipped.Right() - $curX, $this.Style.Patch($this.SeparatorStyle))
                $curX = $endSep.X
            }
        }
    }
}

