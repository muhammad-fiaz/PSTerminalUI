# Tooltip and Notification toast overlay widgets

class PsterminalUiTooltip : PsterminalUiWidget {
    [string]$Text
    [PsterminalUiRect]$Anchor
    [PsterminalUiTooltipPlacement]$Placement
    [bool]$Bordered

    PsterminalUiTooltip([string]$text, [PsterminalUiRect]$anchor) : base() {
        $this.Text = if ($null -eq $text) { '' } else { $text }
        $this.Anchor = if ($null -ne $anchor) { $anchor } else { [PsterminalUiRect]::new(0, 0, 1, 1) }
        $this.Placement = [PsterminalUiTooltipPlacement]::Auto
        $this.Bordered = $true
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::LightYellow))
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or [string]::IsNullOrEmpty($this.Text) -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        if ($clipped.IsEmpty()) { return }

        $textObj = [PsterminalUiText]::Raw($this.Text)
        $pad = if ($this.Bordered) { 2 } else { 2 }
        $w = [Math]::Min($clipped.Width, $textObj.Width() + $pad)
        $h = [Math]::Min($clipped.Height, $textObj.Height() + $(if ($this.Bordered) { 2 } else { 0 }))

        $placementChoice = $this.Placement
        if ($placementChoice -eq [PsterminalUiTooltipPlacement]::Auto) {
            if (($this.Anchor.Bottom() + $h) -le $clipped.Bottom()) { $placementChoice = [PsterminalUiTooltipPlacement]::Bottom }
            elseif (($this.Anchor.Top() - $h) -ge $clipped.Top()) { $placementChoice = [PsterminalUiTooltipPlacement]::Top }
            elseif (($this.Anchor.Right() + $w) -le $clipped.Right()) { $placementChoice = [PsterminalUiTooltipPlacement]::Right }
            else { $placementChoice = [PsterminalUiTooltipPlacement]::Left }
        }

        $tx = $this.Anchor.X
        $ty = $this.Anchor.Y
        switch ($placementChoice) {
            ([PsterminalUiTooltipPlacement]::Bottom) { $ty = $this.Anchor.Bottom() }
            ([PsterminalUiTooltipPlacement]::Top) { $ty = $this.Anchor.Top() - $h }
            ([PsterminalUiTooltipPlacement]::Right) { $tx = $this.Anchor.Right() }
            ([PsterminalUiTooltipPlacement]::Left) { $tx = $this.Anchor.Left() - $w }
        }

        $tipRect = [PsterminalUiRect]::new($tx, $ty, $w, $h).Clamp($clipped)
        $this.LastRenderedArea = $tipRect
        if ($tipRect.IsEmpty()) { return }

        $clr = [PsterminalUiClear]::new()
        $clr.Style = $this.Style
        $clr.Render($tipRect, $buffer)

        if ($this.Bordered) {
            $blk = [PsterminalUiBlock]::Bordered()
            $blk.BorderType = [PsterminalUiBorderType]::Rounded
            $blk.Style = $this.Style
            $blk.BorderStyle = $this.Style
            $blk.Render($tipRect, $buffer)
            $inner = $blk.Inner($tipRect)
            if (-not $inner.IsEmpty()) {
                $para = [PsterminalUiParagraph]::new($textObj)
                $para.Style = $this.Style
                $para.Render($inner, $buffer)
            }
        }
        else {
            $null = $buffer.SetStringN($tipRect.X + 1, $tipRect.Y, $this.Text, [Math]::Max(0, $tipRect.Width - 2), $this.Style)
        }
    }
}

class PsterminalUiNotificationStack : PsterminalUiWidget {
    [System.Collections.Generic.List[PsterminalUiNotificationItem]]$Items
    [int]$MaxWidth
    [int]$MaxVisible

    PsterminalUiNotificationStack() : base() {
        $this.Items = [System.Collections.Generic.List[PsterminalUiNotificationItem]]::new()
        $this.MaxWidth = 42
        $this.MaxVisible = 4
    }

    [void] Push([string]$title, [string]$message, [PsterminalUiStatusLevel]$level, [double]$durationSeconds) {
        $this.Items.Add([PsterminalUiNotificationItem]::new($title, $message, $level, $durationSeconds))
    }

    [void] PruneExpired() {
        $now = [System.DateTimeOffset]::UtcNow
        for ($i = $this.Items.Count - 1; $i -ge 0; $i--) {
            if ($this.Items[$i].IsExpired($now)) {
                $this.Items.RemoveAt($i)
            }
        }
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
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

            $rect = [PsterminalUiRect]::new($toastX, $curY, $toastW, $toastH)
            $borderColor = switch ($item.Level) {
                ([PsterminalUiStatusLevel]::Success) { [PsterminalUiColor]::Named([PsterminalUiColorKind]::LightGreen) }
                ([PsterminalUiStatusLevel]::Warning) { [PsterminalUiColor]::Named([PsterminalUiColorKind]::LightYellow) }
                ([PsterminalUiStatusLevel]::Error) { [PsterminalUiColor]::Named([PsterminalUiColorKind]::LightRed) }
                default { [PsterminalUiColor]::Named([PsterminalUiColorKind]::LightCyan) }
            }

            $clr = [PsterminalUiClear]::new()
            $clr.Style = $this.Style
            $clr.Render($rect, $buffer)

            $blk = [PsterminalUiBlock]::Bordered()
            $blk.BorderType = [PsterminalUiBorderType]::Rounded
            $blk.BorderStyle = [PsterminalUiStyle]::Default().WithFg($borderColor)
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
