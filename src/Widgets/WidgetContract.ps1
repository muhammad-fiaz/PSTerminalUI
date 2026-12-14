# Base widget contract and frame/block rendering helpers

class PstuiWidget {
    [string]$Id
    [PstuiStyle]$Style
    [bool]$Visible
    [bool]$Focusable
    [bool]$Disabled
    [PstuiRect]$LastRenderedArea

    PstuiWidget() {
        $this.Id = ''
        $this.Style = [PstuiStyle]::Default()
        $this.Visible = $true
        $this.Focusable = $false
        $this.Disabled = $false
        $this.LastRenderedArea = [PstuiRect]::Zero()
    }

    [void] Render([PstuiRect]$area, [PstuiBuffer]$buffer) {
        $this.LastRenderedArea = $area
    }

    [void] RenderInFrame([PstuiRect]$area, [PstuiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $frame) { return }
        $this.Render($area, $frame.Buffer)
    }

    [bool] HandleEvent([PstuiEvent]$event, [object]$context) {
        return $false
    }

    [bool] HitTest([int]$x, [int]$y) {
        return $this.Visible -and $this.LastRenderedArea.Contains($x, $y)
    }
}

class PstuiWidgetHelper {
    static [void] RenderChild([object]$widget, [PstuiRect]$area, [PstuiBuffer]$buffer, [PstuiFrame]$frame) {
        if ($null -eq $widget -or $null -eq $area -or $area.IsEmpty()) { return }
        if ($null -ne $frame) {
            $frame.RenderWidget($widget, $area)
            return
        }
        if ($widget -is [string]) {
            $buffer.SetString($area.X, $area.Y, $widget, [PstuiStyle]::Default())
            return
        }
        if ($widget -is [PstuiLine]) {
            $buffer.RenderTextLine($widget, $area, [PstuiStyle]::Default())
            return
        }
        if ($widget -is [PstuiText]) {
            $clipped = $buffer.Area.Intersection($area)
            if ($clipped.IsEmpty()) { return }
            $buffer.SetStyle($clipped, $widget.Style)
            $maxLines = [Math]::Min($widget.Lines.Count, $clipped.Height)
            for ($i = 0; $i -lt $maxLines; $i++) {
                $lineRect = [PstuiRect]::new($clipped.X, $clipped.Y + $i, $clipped.Width, 1)
                $buffer.RenderTextLine($widget.Lines[$i], $lineRect, $widget.Style)
            }
            return
        }
        if ($widget.PSObject.Methods.Name -contains 'Render') {
            $widget.Render($area, $buffer)
        }
    }

    static [bool] DispatchChildEvent([object]$widget, [PstuiEvent]$event, [object]$context) {
        if ($null -eq $widget -or $null -eq $event) { return $false }
        if ($widget.PSObject.Methods.Name -contains 'HandleEvent') {
            return [bool]$widget.HandleEvent($event, $context)
        }
        return $false
    }
}
