# Focusable interactive Button widget

class PsterminalUiButton : PsterminalUiWidget {
    [string]$Label
    [bool]$Focused
    [bool]$Pressed
    [PsterminalUiStyle]$FocusedStyle
    [PsterminalUiStyle]$PressedStyle
    [PsterminalUiStyle]$DisabledStyle
    [PsterminalUiBlock]$Block
    [scriptblock]$OnClick

    PsterminalUiButton([string]$label) : base() {
        $this.Label = if ($null -eq $label) { '' } else { $label }
        $this.Focusable = $true
        $this.Focused = $false
        $this.Pressed = $false
        $this.Style = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::White)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray))
        $this.FocusedStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Cyan)).WithModifier([PsterminalUiModifier]::Bold)
        $this.PressedStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Black)).WithBg([PsterminalUiColor]::Named([PsterminalUiColorKind]::Yellow)).WithModifier([PsterminalUiModifier]::Bold)
        $this.DisabledStyle = [PsterminalUiStyle]::Default().WithFg([PsterminalUiColor]::Named([PsterminalUiColorKind]::DarkGray)).WithModifier([PsterminalUiModifier]::Dim)
        $this.Block = $null
        $this.OnClick = $null
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $buffer) { return }
        $clipped = $buffer.Area.Intersection($area)
        $this.LastRenderedArea = $clipped
        if ($clipped.IsEmpty()) { return }

        $activeStyle = if ($this.Disabled) {
            $this.DisabledStyle
        }
        elseif ($this.Pressed) {
            $this.PressedStyle
        }
        elseif ($this.Focused) {
            $this.FocusedStyle
        }
        else {
            $this.Style
        }

        $buffer.SetStyle($clipped, $activeStyle)
        $inner = $clipped
        if ($null -ne $this.Block) {
            $this.Block.Render($clipped, $buffer)
            $inner = $this.Block.Inner($clipped)
        }
        if ($inner.IsEmpty()) { return }

        $prefix = if ($this.Focused -and $null -eq $this.Block) { '[ ' } else { ' ' }
        $suffix = if ($this.Focused -and $null -eq $this.Block) { ' ]' } else { ' ' }
        $display = "$prefix$($this.Label)$suffix"
        $dw = [PsterminalUiUnicode]::GetDisplayWidth($display)
        $tx = $inner.X + [Math]::Max(0, [int][Math]::Floor(($inner.Width - $dw) / 2.0))
        $ty = $inner.Y + [int][Math]::Floor($inner.Height / 2.0)
        $null = $buffer.SetStringN($tx, $ty, $display, $inner.Right() - $tx, $activeStyle)
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $null -eq $event) { return $false }

        if ($event -is [PsterminalUiKeyEvent]) {
            if ($this.Focused -and ($event.Key -eq [PsterminalUiKey]::Enter -or $event.Key -eq [PsterminalUiKey]::Space)) {
                if ($null -ne $this.OnClick) {
                    & $this.OnClick $this $context
                }
                return $true
            }
        }
        elseif ($event -is [PsterminalUiMouseEvent]) {
            if ($event.Button -eq [PsterminalUiMouseButton]::Left -and $this.HitTest($event.X, $event.Y)) {
                if ($event.Action -eq [PsterminalUiMouseAction]::Down) {
                    $this.Pressed = $true
                    if ($null -ne $this.OnClick) {
                        & $this.OnClick $this $context
                    }
                    return $true
                }
                elseif ($event.Action -eq [PsterminalUiMouseAction]::Up) {
                    $this.Pressed = $false
                    return $true
                }
            }
            elseif ($event.Action -eq [PsterminalUiMouseAction]::Up) {
                $this.Pressed = $false
            }
        }
        return $false
    }
}
