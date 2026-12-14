# Declarative keyboard binding registry

class PstuiKeyBinding {
    [PstuiKey]$Key
    [string]$Character
    [PstuiKeyModifiers]$Modifiers
    [string]$Description
    [scriptblock]$Action

    PstuiKeyBinding([PstuiKey]$key, [string]$char, [PstuiKeyModifiers]$modifiers, [string]$description, [scriptblock]$action) {
        $this.Key = $key
        $this.Character = if ($null -eq $char) { '' } else { $char }
        $this.Modifiers = $modifiers
        $this.Description = if ($null -eq $description) { '' } else { $description }
        $this.Action = $action
    }

    [bool] Matches([PstuiKeyEvent]$ev) {
        if ($null -eq $ev) { return $false }
        if ($this.Key -ne $ev.Key -or $this.Modifiers -ne $ev.Modifiers) { return $false }
        if ($this.Key -eq [PstuiKey]::Character) {
            return $this.Character -ceq $ev.Character
        }
        return $true
    }
}

class PstuiKeyMap {
    [System.Collections.Generic.List[PstuiKeyBinding]]$Bindings

    PstuiKeyMap() {
        $this.Bindings = [System.Collections.Generic.List[PstuiKeyBinding]]::new()
    }

    [void] Bind([string]$shortcut, [string]$description, [scriptblock]$action) {
        $parsed = [PstuiKeyMap]::ParseShortcut($shortcut)
        $this.Bindings.Add([PstuiKeyBinding]::new($parsed.Key, $parsed.Char, $parsed.Modifiers, $description, $action))
    }

    [bool] Dispatch([PstuiKeyEvent]$keyEvent, [object]$state, [object]$app) {
        foreach ($b in $this.Bindings) {
            if ($b.Matches($keyEvent)) {
                if ($null -ne $b.Action) {
                    & $b.Action $keyEvent $state $app
                }
                return $true
            }
        }
        return $false
    }

    static [hashtable] ParseShortcut([string]$shortcut) {
        if ([string]::IsNullOrWhiteSpace($shortcut)) {
            throw [System.ArgumentException]::new('Shortcut cannot be empty.')
        }
        $parts = $shortcut.Split('+')
        $mods = [int][PstuiKeyModifiers]::None
        $keyPart = $parts[$parts.Length - 1].Trim()
        for ($i = 0; $i -lt $parts.Length - 1; $i++) {
            switch ($parts[$i].Trim().ToLowerInvariant()) {
                'ctrl' { $mods = $mods -bor [int][PstuiKeyModifiers]::Control }
                'control' { $mods = $mods -bor [int][PstuiKeyModifiers]::Control }
                'alt' { $mods = $mods -bor [int][PstuiKeyModifiers]::Alt }
                'shift' { $mods = $mods -bor [int][PstuiKeyModifiers]::Shift }
            }
        }

        $key = [PstuiKey]::None
        $ch = ''
        if ($keyPart.Length -eq 1 -and $keyPart -ne ' ') {
            $key = [PstuiKey]::Character
            $ch = $keyPart
            if (($mods -band [int][PstuiKeyModifiers]::Control) -ne 0) {
                $ch = $ch.ToLowerInvariant()
            }
        }
        else {
            switch ($keyPart.ToLowerInvariant()) {
                'enter' { $key = [PstuiKey]::Enter }
                'esc' { $key = [PstuiKey]::Escape }
                'escape' { $key = [PstuiKey]::Escape }
                'backspace' { $key = [PstuiKey]::Backspace }
                'tab' { $key = [PstuiKey]::Tab }
                'backtab' { $key = [PstuiKey]::BackTab; $mods = $mods -bor [int][PstuiKeyModifiers]::Shift }
                'space' { $key = [PstuiKey]::Space; $ch = ' ' }
                'delete' { $key = [PstuiKey]::Delete }
                'del' { $key = [PstuiKey]::Delete }
                'insert' { $key = [PstuiKey]::Insert }
                'ins' { $key = [PstuiKey]::Insert }
                'home' { $key = [PstuiKey]::Home }
                'end' { $key = [PstuiKey]::End }
                'pageup' { $key = [PstuiKey]::PageUp }
                'pgup' { $key = [PstuiKey]::PageUp }
                'pagedown' { $key = [PstuiKey]::PageDown }
                'pgdn' { $key = [PstuiKey]::PageDown }
                'up' { $key = [PstuiKey]::Up }
                'down' { $key = [PstuiKey]::Down }
                'left' { $key = [PstuiKey]::Left }
                'right' { $key = [PstuiKey]::Right }
                default {
                    $parsedEnum = [PstuiKey]::None
                    if ([System.Enum]::TryParse([PstuiKey], $keyPart, $true, [ref]$parsedEnum)) {
                        $key = $parsedEnum
                    }
                    else {
                        throw [System.FormatException]::new("Unrecognized shortcut key '$keyPart'.")
                    }
                }
            }
        }
        return @{
            Key       = $key
            Char      = $ch
            Modifiers = [PstuiKeyModifiers]$mods
        }
    }
}
