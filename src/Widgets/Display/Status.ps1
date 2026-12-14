# Status display widgets: Spinner, StatusBar, Badge, and Breadcrumb

class PsterminalUiSpinner : PsterminalUiWidget {
    [PsterminalUiSpinnerStyle]$SpinnerStyle
    [string]$Label
    [int]$FrameIndex
    [bool]$Unicode

    PsterminalUiSpinner() : base() {
        $this.SpinnerStyle = [PsterminalUiSpinnerStyle]::Dots
        $this.Label = ''
        $this.FrameIndex = 0
        $this.Unicode = $true
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan))
    }

    [string] CurrentFrame() {
        $frames = [PsterminalUiSymbols]::GetSpinnerFrames($this.SpinnerStyle, $this.Unicode)
        return $frames[$this.FrameIndex % $frames.Length]
    }

    [void] Advance() {
        $frames = [PsterminalUiSymbols]::GetSpinnerFrames($this.SpinnerStyle, $this.Unicode)
        $this.FrameIndex = ($this.FrameIndex + 1) % $frames.Length
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $frames = [PsterminalUiSymbols]::GetSpinnerFrames($this.SpinnerStyle, $this.Unicode)
        $sym = $frames[$this.FrameIndex % $frames.Length]
        $text = if ([string]::IsNullOrEmpty($this.Label)) { $sym } else { "$sym $($this.Label)" }
        $null = $buffer.SetStringN($clipped.X, $clipped.Y, $text, $clipped.Width, $this.Style)
    }
}

class PsterminalUiStatus : PsterminalUiWidget {
    [string]$LeftText
    [string]$CenterText
    [string]$RightText
    [PsterminalUiStatusLevel]$Level

    PsterminalUiStatus() : base() {
        $this.LeftText = ''
        $this.CenterText = ''
        $this.RightText = ''
        $this.Level = [PsterminalUiStatusLevel]::Neutral
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
    }

    hidden [PsterminalUiStyle] ResolveLevelStyle() {
        switch ($this.Level) {
            ([PsterminalUiStatusLevel]::Info) { return [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Blue)) }
            ([PsterminalUiStatusLevel]::Success) { return [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Green)) }
            ([PsterminalUiStatusLevel]::Warning) { return [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Yellow)) }
            ([PsterminalUiStatusLevel]::Error) { return [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Red)) }
        }
        return $this.Style
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $st = $this.ResolveLevelStyle().Patch($this.Style)
        if ($this.Level -ne [PsterminalUiStatusLevel]::Neutral) {
            $st = $this.Style.Patch($this.ResolveLevelStyle())
        }
        $rowRect = [PsterminalUiRect]::new($clipped.X, $clipped.Y, $clipped.Width, 1)
        $buffer.SetStyle($rowRect, $st)

        if (-not [string]::IsNullOrEmpty($this.LeftText)) {
            $null = $buffer.SetStringN($clipped.X, $clipped.Y, $this.LeftText, $clipped.Width, $st)
        }
        if (-not [string]::IsNullOrEmpty($this.CenterText)) {
            $cw = [PsterminalUiUnicode]::GetDisplayWidth($this.CenterText)
            $cx = $clipped.X + [Math]::Max(0, [int][Math]::Floor(($clipped.Width - $cw) / 2.0))
            $null = $buffer.SetStringN($cx, $clipped.Y, $this.CenterText, $clipped.Right() - $cx, $st)
        }
        if (-not [string]::IsNullOrEmpty($this.RightText)) {
            $rw = [Math]::Min($clipped.Width, [PsterminalUiUnicode]::GetDisplayWidth($this.RightText))
            $rx = $clipped.Right() - $rw
            $null = $buffer.SetStringN($rx, $clipped.Y, $this.RightText, $rw, $st)
        }
    }
}

class PsterminalUiBadge : PsterminalUiWidget {
    [string]$Text

    PsterminalUiBadge([string]$text) : base() {
        $this.Text = if ($null -eq $text) { '' } else { $text }
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)).WithModifier([PsterminalUiModifier]::Bold)
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $display = " $($this.Text) "
        $null = $buffer.SetStringN($clipped.X, $clipped.Y, $display, $clipped.Width, $this.Style)
    }
}

class PsterminalUiBreadcrumb : PsterminalUiWidget {
    [string[]]$Segments
    [string]$Separator
    [PsterminalUiStyle]$ActiveStyle
    [PsterminalUiStyle]$SeparatorStyle

    PsterminalUiBreadcrumb([string[]]$segments) : base() {
        if ($null -eq $segments) { $this.Segments = [string[]]::new(0) }
        else { $this.Segments = $segments }
        $this.Separator = ' / '
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Gray))
        $this.ActiveStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithModifier([PsterminalUiModifier]::Bold)
        $this.SeparatorStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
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

