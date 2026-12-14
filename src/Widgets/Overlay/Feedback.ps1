# Tooltip and Notification toast overlay widgets

class PstuiTooltip : PstuiWidget {
    [string]$Text
    [PstuiRect]$Anchor
    [PstuiTooltipPlacement]$Placement
    [bool]$Bordered

    PstuiTooltip([string]$text, [PstuiRect]$anchor) : base() {
        $this.Text = if ($null -eq $text) { '' } else { $text }
        $this.Anchor = if ($null -ne $anchor) { $anchor } else { [PstuiRect]::new(0, 0, 1, 1) }
        $this.Placement = [PstuiTooltipPlacement]::Auto
        $this.Bordered = $true
        $this.Style = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::LightYellow))
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or [string]::IsNullOrEmpty($this.Text) -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        if ($clipped.IsEmpty()) { return }

        $textObj = [PstuiText]::Raw($this.Text)
        $pad = if ($this.Bordered) { 2 } else { 2 }
        $w = [Math]::Min($clipped.Width, $textObj.Width() + $pad)
        $h = [Math]::Min($clipped.Height, $textObj.Height() + $(if ($this.Bordered) { 2 } else { 0 }))

        $placementChoice = $this.Placement
        if ($placementChoice -eq [PstuiTooltipPlacement]::Auto) {
            if (($this.Anchor.Bottom() + $h) -le $clipped.Bottom()) { $placementChoice = [PstuiTooltipPlacement]::Bottom }
            elseif (($this.Anchor.Top() - $h) -ge $clipped.Top()) { $placementChoice = [PstuiTooltipPlacement]::Top }
            elseif (($this.Anchor.Right() + $w) -le $clipped.Right()) { $placementChoice = [PstuiTooltipPlacement]::Right }
            else { $placementChoice = [PstuiTooltipPlacement]::Left }
        }

        $tx = $this.Anchor.X
        $ty = $this.Anchor.Y
        switch ($placementChoice) {
            ([PstuiTooltipPlacement]::Bottom) { $ty = $this.Anchor.Bottom() }
            ([PstuiTooltipPlacement]::Top) { $ty = $this.Anchor.Top() - $h }
            ([PstuiTooltipPlacement]::Right) { $tx = $this.Anchor.Right() }
            ([PstuiTooltipPlacement]::Left) { $tx = $this.Anchor.Left() - $w }
        }

        $tipRect = [PstuiRect]::new($tx, $ty, $w, $h).Clamp($clipped)
        $this.LastRenderedArea = $tipRect
        if ($tipRect.IsEmpty()) { return }

        $clr = [PstuiClear]::new()
        $clr.Style = $this.Style
        $clr.Render($tipRect, $buffer)

        if ($this.Bordered) {
            $blk = [PstuiBlock]::Bordered()
            $blk.BorderType = [PstuiBorderType]::Rounded
            $blk.Style = $this.Style
            $blk.BorderStyle = $this.Style
            $blk.Render($tipRect, $buffer)
            $inner = $blk.Inner($tipRect)
            if (-not $inner.IsEmpty()) {
                $para = [PstuiParagraph]::new($textObj)
                $para.Style = $this.Style
                $para.Render($inner, $buffer)
            }
        }
        else {
            $null = $buffer.SetStringN($tipRect.X + 1, $tipRect.Y, $this.Text, [Math]::Max(0, $tipRect.Width - 2), $this.Style)
        }
    }
}

class PstuiNotificationStack : PstuiWidget {
    [System.Collections.Generic.List[PstuiNotificationItem]]$Items
    [int]$MaxWidth
    [int]$MaxVisible

    PstuiNotificationStack() : base() {
        $this.Items = [System.Collections.Generic.List[PstuiNotificationItem]]::new()
        $this.MaxWidth = 42
        $this.MaxVisible = 4
    }

    [void] Push([string]$title, [string]$message, [PstuiStatusLevel]$level, [double]$durationSeconds) {
        $this.Items.Add([PstuiNotificationItem]::new($title, $message, $level, $durationSeconds))
    }

    [void] PruneExpired() {
        $now = [System.DateTimeOffset]::UtcNow
        for ($i = $this.Items.Count - 1; $i -ge 0; $i--) {
            if ($this.Items[$i].IsExpired($now)) {
                $this.Items.RemoveAt($i)
            }
        }
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $this.PruneExpired()
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty() -or $this.Items.Count -eq 0) { return }

        $toastW = [Math]::Min($this.MaxWidth, $clipped.Width)
        $toastX = $clipped.Right() - $toastW
        $curY = $clipped.Top()

        $startIdx = [Math]::Max(0, $this.Items.Count - $this.MaxVisible)
        for ($i = $startIdx; $i -lt $this.Items.Count; $i++) {
            $item = $this.Items[$i]
            $toastH = if ([string]::IsNullOrEmpty($item.Message)) { 3 } else { 4 }
            if (($curY + $toastH) -gt $clipped.Bottom()) { break }

            $rect = [PstuiRect]::new($toastX, $curY, $toastW, $toastH)
            $borderColor = switch ($item.Level) {
                ([PstuiStatusLevel]::Success) { [PstuiColor]::Named([PstuiColorKind]::LightGreen) }
                ([PstuiStatusLevel]::Warning) { [PstuiColor]::Named([PstuiColorKind]::LightYellow) }
                ([PstuiStatusLevel]::Error) { [PstuiColor]::Named([PstuiColorKind]::LightRed) }
                default { [PstuiColor]::Named([PstuiColorKind]::LightCyan) }
            }

            $clr = [PstuiClear]::new()
            $clr.Style = $this.Style
            $clr.Render($rect, $buffer)

            $blk = [PstuiBlock]::Bordered()
            $blk.BorderType = [PstuiBorderType]::Rounded
            $blk.BorderStyle = [PstuiStyle]::Default().WithFg($borderColor)
            if (-not [string]::IsNullOrEmpty($item.Title)) {
                $blk.AddTitle(" $($item.Title) ", $null, $null)
            }
            $blk.Render($rect, $buffer)
            $inner = $blk.Inner($rect)
            if (-not $inner.IsEmpty() -and (-not [string]::IsNullOrEmpty($item.Message))) {
                $null = $buffer.SetStringN($inner.X, $inner.Y, $item.Message, $inner.Width, $this.Style)
            }
            $curY += $toastH
        }
    }
}
