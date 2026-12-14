# Input and lifecycle event types

class PstuiEvent {
    [PstuiEventKind]$Kind
    [System.DateTimeOffset]$Timestamp
    [bool]$Handled

    PstuiEvent([PstuiEventKind]$kind) {
        $this.Kind = $kind
        $this.Timestamp = [System.DateTimeOffset]::UtcNow
        $this.Handled = $false
    }
}

class PstuiKeyEvent : PstuiEvent {
    [PstuiKey]$Key
    [string]$Character
    [PstuiKeyModifiers]$Modifiers

    PstuiKeyEvent([PstuiKey]$key, [string]$character, [PstuiKeyModifiers]$modifiers) : base([PstuiEventKind]::Key) {
        $this.Key = $key
        $this.Character = if ($null -eq $character) { '' } else { $character }
        $this.Modifiers = $modifiers
    }

    [bool] HasCtrl() {
        return (([int]$this.Modifiers -band [int][PstuiKeyModifiers]::Control) -ne 0)
    }

    [bool] HasAlt() {
        return (([int]$this.Modifiers -band [int][PstuiKeyModifiers]::Alt) -ne 0)
    }

    [bool] HasShift() {
        return (([int]$this.Modifiers -band [int][PstuiKeyModifiers]::Shift) -ne 0)
    }

    [bool] IsChar([string]$ch) {
        return $this.Key -eq [PstuiKey]::Character -and $this.Character -eq $ch
    }

    [bool] Matches([PstuiKey]$key, [PstuiKeyModifiers]$modifiers) {
        return $this.Key -eq $key -and $this.Modifiers -eq $modifiers
    }

    [string] ToShortcutString() {
        $parts = [System.Collections.Generic.List[string]]::new()
        if ($this.HasCtrl()) { $parts.Add('Ctrl') }
        if ($this.HasAlt()) { $parts.Add('Alt') }
        if ($this.HasShift() -and $this.Key -ne [PstuiKey]::Character) { $parts.Add('Shift') }

        $keyName = if ($this.Key -eq [PstuiKey]::Character -and (-not [string]::IsNullOrEmpty($this.Character))) {
            $this.Character
        }
        else {
            $this.Key.ToString()
        }
        $parts.Add($keyName)
        return ($parts -join '+')
    }
}

class PstuiMouseEvent : PstuiEvent {
    [PstuiMouseAction]$Action
    [PstuiMouseButton]$Button
    [int]$X
    [int]$Y
    [PstuiKeyModifiers]$Modifiers

    PstuiMouseEvent([PstuiMouseAction]$action, [PstuiMouseButton]$button, [int]$x, [int]$y, [PstuiKeyModifiers]$modifiers) : base([PstuiEventKind]::Mouse) {
        $this.Action = $action
        $this.Button = $button
        $this.X = [Math]::Max(0, $x)
        $this.Y = [Math]::Max(0, $y)
        $this.Modifiers = $modifiers
    }
}

class PstuiResizeEvent : PstuiEvent {
    [int]$Width
    [int]$Height

    PstuiResizeEvent([int]$width, [int]$height) : base([PstuiEventKind]::Resize) {
        $this.Width = [Math]::Max(0, $width)
        $this.Height = [Math]::Max(0, $height)
    }
}

class PstuiTickEvent : PstuiEvent {
    [long]$FrameCount
    [double]$DeltaSeconds

    PstuiTickEvent([long]$frameCount, [double]$deltaSeconds) : base([PstuiEventKind]::Tick) {
        $this.FrameCount = $frameCount
        $this.DeltaSeconds = $deltaSeconds
    }
}

class PstuiPasteEvent : PstuiEvent {
    [string]$Text

    PstuiPasteEvent([string]$text) : base([PstuiEventKind]::Paste) {
        $this.Text = if ($null -eq $text) { '' } else { $text }
    }
}
