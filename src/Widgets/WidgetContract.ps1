# Base widget contract and frame/block rendering helpers

class PsterminalUiWidget {
    [string]$Id
    [PsterminalUiStyle]$Style
    [bool]$Visible
    [bool]$Focusable
    [bool]$Disabled
    [PsterminalUiRect]$LastRenderedArea

    PsterminalUiWidget() {
        $this.Id = ''
        $this.Style = [PsterminalUiStyle]::Default()
        $this.Visible = $true
        $this.Focusable = $false
        $this.Disabled = $false
        $this.LastRenderedArea = [PsterminalUiRect]::Zero()
    }

    [void] Render([PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer) {
        $this.LastRenderedArea = $area
    }

    [void] RenderInFrame([PsterminalUiRect]$area, [PsterminalUiFrame]$frame) {
        if (-not $this.Visible -or $null -eq $area -or $null -eq $frame) { return }
        $this.Render($area, $frame.Buffer)
    }

    [bool] HandleEvent([PsterminalUiEvent]$event, [object]$context) {
        return $false
    }

    [bool] HitTest([int]$x, [int]$y) {
        return $this.Visible -and $this.LastRenderedArea.Contains($x, $y)
    }
}

class PsterminalUiWidgetHelper {
    static [void] RenderChild([object]$widget, [PsterminalUiRect]$area, [PsterminalUiBuffer]$buffer, [PsterminalUiFrame]$frame) {
        if ($null -eq $widget -or $null -eq $area -or $area.IsEmpty()) { return }
        if ($null -ne $frame) {
            $frame.RenderWidget($widget, $area)
            return
        }
        if ($widget -is [string]) {
            $buffer.SetString($area.X, $area.Y, $widget, [PsterminalUiStyle]::Default())
            return
        }
        if ($widget -is [PsterminalUiLine]) {
            $buffer.RenderTextLine($widget, $area, [PsterminalUiStyle]::Default())
            return
        }
        if ($widget -is [PsterminalUiText]) {
            $clipped = $buffer.Area.Intersection($area)
            if ($clipped.IsEmpty()) { return }
            $buffer.SetStyle($clipped, $widget.Style)
            $maxLines = [Math]::Min($widget.Lines.Count, $clipped.Height)
            for ($i = 0; $i -lt $maxLines; $i++) {
                $lineRect = [PsterminalUiRect]::new($clipped.X, $clipped.Y + $i, $clipped.Width, 1)
                $buffer.RenderTextLine($widget.Lines[$i], $lineRect, $widget.Style)
            }
            return
        }
        if ($widget.PSObject.Methods.Name -contains 'Render') {
            $widget.Render($area, $buffer)
        }
    }

    static [bool] DispatchChildEvent([object]$widget, [PsterminalUiEvent]$event, [object]$context) {
        if ($null -eq $widget -or $null -eq $event) { return $false }
        if ($widget.PSObject.Methods.Name -contains 'HandleEvent') {
            return [bool]$widget.HandleEvent($event, $context)
        }
        return $false
    }
}
