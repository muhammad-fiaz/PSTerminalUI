# Focusable interactive Button widget

class PstuiButton : PstuiWidget {
    [string]$Label
    [bool]$Focused
    [bool]$Pressed
    [PstuiStyle]$FocusedStyle
    [PstuiStyle]$PressedStyle
    [PstuiStyle]$DisabledStyle
    [PstuiBlock]$Block
    [scriptblock]$OnClick

    PstuiButton([string]$label) : base() {
        $this.Label = if ($null -eq $label) { '' } else { $label }
        $this.Focusable = $true
        $this.Focused = $false
        $this.Pressed = $false
        $this.Style = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithBg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
        $this.FocusedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
        $this.PressedStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Yellow)).WithModifier([PstuiModifier]::Bold)
        $this.DisabledStyle = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray)).WithModifier([PstuiModifier]::Dim)
        $this.Block = $null
        $this.OnClick = $null
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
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
        $dw = [PstuiUnicode]::GetDisplayWidth($display)
        $tx = $inner.X + [Math]::Max(0, [int][Math]::Floor(($inner.Width - $dw) / 2.0))
        $ty = $inner.Y + [int][Math]::Floor($inner.Height / 2.0)
        $null = $buffer.SetStringN($tx, $ty, $display, $inner.Right() - $tx, $activeStyle)
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        if ($this.Disabled -or (-not $this.Visible) -or $null -eq $event) { return $false }

        if ($event -is [PstuiKeyEvent]) {
            if ($this.Focused -and ($event.Key -eq [PstuiKey]::Enter -or $event.Key -eq [PstuiKey]::Space)) {
                if ($null -ne $this.OnClick) {
                    & $this.OnClick $this $context
                }
                return $true
            }
        }
        elseif ($event -is [PstuiMouseEvent]) {
            if ($event.Button -eq [PstuiMouseButton]::Left -and $this.HitTest($event.X, $event.Y)) {
                if ($event.Action -eq [PstuiMouseAction]::Down) {
                    $this.Pressed = $true
                    if ($null -ne $this.OnClick) {
                        & $this.OnClick $this $context
                    }
                    return $true
                }
                elseif ($event.Action -eq [PstuiMouseAction]::Up) {
                    $this.Pressed = $false
                    return $true
                }
            }
            elseif ($event.Action -eq [PstuiMouseAction]::Up) {
                $this.Pressed = $false
            }
        }
        return $false
    }
}
