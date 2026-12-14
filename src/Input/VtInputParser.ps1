# ANSI / Virtual Terminal input sequence parser (keys, modifiers, SGR mouse, bracketed paste, focus)

class PstuiVtInputParser {
    PstuiVtInputParser() {}

    hidden static [PstuiKeyModifiers] DecodeXtermModifier([int]$param) {
        $code = [Math]::Max(0, $param - 1)
        $mods = [int][PstuiKeyModifiers]::None
        if (($code -band 1) -ne 0) { $mods = $mods -bor [int][PstuiKeyModifiers]::Shift }
        if (($code -band 2) -ne 0) { $mods = $mods -bor [int][PstuiKeyModifiers]::Alt }
        if (($code -band 4) -ne 0) { $mods = $mods -bor [int][PstuiKeyModifiers]::Control }
        return [PstuiKeyModifiers]$mods
    }

    hidden static [PstuiMouseEvent] ParseSgrMouse([string]$body, [char]$finalChar) {
        # Format: <btn;x;y (1-based coords in terminal; M = press/drag/move/wheel, m = release)
        $raw = $body.Substring(1)
        $parts = $raw.Split(';')
        if ($parts.Length -lt 3) { return $null }

        $cb = 0
        $x1 = 1
        $y1 = 1
        if (-not ([int]::TryParse($parts[0], [ref]$cb) -and [int]::TryParse($parts[1], [ref]$x1) -and [int]::TryParse($parts[2], [ref]$y1))) {
            return $null
        }

        $mods = [int][PstuiKeyModifiers]::None
        if (($cb -band 4) -ne 0) { $mods = $mods -bor [int][PstuiKeyModifiers]::Shift }
        if (($cb -band 8) -ne 0) { $mods = $mods -bor [int][PstuiKeyModifiers]::Alt }
        if (($cb -band 16) -ne 0) { $mods = $mods -bor [int][PstuiKeyModifiers]::Control }

        $x = [Math]::Max(0, $x1 - 1)
        $y = [Math]::Max(0, $y1 - 1)

        $isWheel = ($cb -band 64) -ne 0
        $isMotion = ($cb -band 32) -ne 0
        $lowBtn = $cb -band 3

        if ($isWheel) {
            $wheelAction = switch ($lowBtn) {
                0 { [PstuiMouseAction]::ScrollUp }
                1 { [PstuiMouseAction]::ScrollDown }
                2 { [PstuiMouseAction]::ScrollLeft }
                3 { [PstuiMouseAction]::ScrollRight }
                default { [PstuiMouseAction]::ScrollUp }
            }
            return [PstuiMouseEvent]::new($wheelAction, [PstuiMouseButton]::None, $x, $y, [PstuiKeyModifiers]$mods)
        }

        $btn = switch ($lowBtn) {
            0 { [PstuiMouseButton]::Left }
            1 { [PstuiMouseButton]::Middle }
            2 { [PstuiMouseButton]::Right }
            default { [PstuiMouseButton]::None }
        }

        $action = if ($finalChar -ceq 'm') {
            [PstuiMouseAction]::Up
        }
        elseif ($isMotion) {
            if ($btn -eq [PstuiMouseButton]::None) { [PstuiMouseAction]::Move } else { [PstuiMouseAction]::Drag }
        }
        else {
            [PstuiMouseAction]::Down
        }

        return [PstuiMouseEvent]::new($action, $btn, $x, $y, [PstuiKeyModifiers]$mods)
    }

    hidden static [PstuiEvent] ParseCsi([string]$body, [char]$finalChar) {
        if ($body.StartsWith('<') -and ($finalChar -ceq 'M' -or $finalChar -ceq 'm')) {
            return [PstuiVtInputParser]::ParseSgrMouse($body, $finalChar)
        }

        [string[]]$parts = [string[]]::new(0)
        if (-not [string]::IsNullOrEmpty($body)) {
            $parts = $body.Split(';')
        }
        $mods = [PstuiKeyModifiers]::None
        if ($parts.Length -ge 2) {
            $mVal = 1
            if ([int]::TryParse($parts[1], [ref]$mVal)) {
                $mods = [PstuiVtInputParser]::DecodeXtermModifier($mVal)
            }
        }

        switch -CaseSensitive ($finalChar) {
            'A' { return [PstuiKeyEvent]::new([PstuiKey]::Up, '', $mods) }
            'B' { return [PstuiKeyEvent]::new([PstuiKey]::Down, '', $mods) }
            'C' { return [PstuiKeyEvent]::new([PstuiKey]::Right, '', $mods) }
            'D' { return [PstuiKeyEvent]::new([PstuiKey]::Left, '', $mods) }
            'H' { return [PstuiKeyEvent]::new([PstuiKey]::Home, '', $mods) }
            'F' { return [PstuiKeyEvent]::new([PstuiKey]::End, '', $mods) }
            'Z' { return [PstuiKeyEvent]::new([PstuiKey]::BackTab, '', [PstuiKeyModifiers]::Shift) }
            'I' { return [PstuiEvent]::new([PstuiEventKind]::FocusGained) }
            'O' { return [PstuiEvent]::new([PstuiEventKind]::FocusLost) }
            'P' { return [PstuiKeyEvent]::new([PstuiKey]::F1, '', $mods) }
            'Q' { return [PstuiKeyEvent]::new([PstuiKey]::F2, '', $mods) }
            'R' { return [PstuiKeyEvent]::new([PstuiKey]::F3, '', $mods) }
            'S' { return [PstuiKeyEvent]::new([PstuiKey]::F4, '', $mods) }
            '~' {
                $code = 0
                if ($parts.Length -ge 1 -and [int]::TryParse($parts[0], [ref]$code)) {
                    $key = switch ($code) {
                        1 { [PstuiKey]::Home }
                        2 { [PstuiKey]::Insert }
                        3 { [PstuiKey]::Delete }
                        4 { [PstuiKey]::End }
                        5 { [PstuiKey]::PageUp }
                        6 { [PstuiKey]::PageDown }
                        7 { [PstuiKey]::Home }
                        8 { [PstuiKey]::End }
                        11 { [PstuiKey]::F1 }
                        12 { [PstuiKey]::F2 }
                        13 { [PstuiKey]::F3 }
                        14 { [PstuiKey]::F4 }
                        15 { [PstuiKey]::F5 }
                        17 { [PstuiKey]::F6 }
                        18 { [PstuiKey]::F7 }
                        19 { [PstuiKey]::F8 }
                        20 { [PstuiKey]::F9 }
                        21 { [PstuiKey]::F10 }
                        23 { [PstuiKey]::F11 }
                        24 { [PstuiKey]::F12 }
                        default { [PstuiKey]::None }
                    }
                    if ($key -ne [PstuiKey]::None) {
                        return [PstuiKeyEvent]::new($key, '', $mods)
                    }
                }
            }
        }
        return $null
    }

    [System.Collections.Generic.List[PstuiEvent]] Parse([string]$inputText) {
        $events = [System.Collections.Generic.List[PstuiEvent]]::new()
        if ([string]::IsNullOrEmpty($inputText)) { return $events }

        $esc = [char]0x1B
        $i = 0
        $len = $inputText.Length

        while ($i -lt $len) {
            $ch = $inputText[$i]
            if ($ch -eq $esc) {
                if (($i + 1) -ge $len) {
                    $events.Add([PstuiKeyEvent]::new([PstuiKey]::Escape, '', [PstuiKeyModifiers]::None))
                    $i++
                    continue
                }

                $next = $inputText[$i + 1]
                # CSI sequence: ESC [
                if ($next -eq '[') {
                    # Bracketed paste: ESC[200~ ... ESC[201~
                    if ($inputText.Substring($i).StartsWith("`e[200~")) {
                        $startPaste = $i + 6
                        $endSeq = "`e[201~"
                        $endIdx = $inputText.IndexOf($endSeq, $startPaste, [System.StringComparison]::Ordinal)
                        if ($endIdx -ge 0) {
                            $pasted = $inputText.Substring($startPaste, $endIdx - $startPaste)
                            $events.Add([PstuiPasteEvent]::new($pasted))
                            $i = $endIdx + $endSeq.Length
                            continue
                        }
                    }

                    $j = $i + 2
                    while ($j -lt $len -and ([int]$inputText[$j] -lt 0x40 -or [int]$inputText[$j] -gt 0x7E)) {
                        $j++
                    }
                    if ($j -lt $len) {
                        $body = $inputText.Substring($i + 2, $j - ($i + 2))
                        $finalChar = $inputText[$j]
                        $ev = [PstuiVtInputParser]::ParseCsi($body, $finalChar)
                        if ($null -ne $ev) {
                            $events.Add($ev)
                        }
                        $i = $j + 1
                        continue
                    }
                    # Incomplete CSI -> emit Escape
                    $events.Add([PstuiKeyEvent]::new([PstuiKey]::Escape, '', [PstuiKeyModifiers]::None))
                    $i++
                    continue
                }

                # SS3 sequence: ESC O <final>
                if ($next -ceq 'O' -and ($i + 2) -lt $len) {
                    $ss3 = $inputText[$i + 2]
                    $key = switch -CaseSensitive ($ss3) {
                        'A' { [PstuiKey]::Up }
                        'B' { [PstuiKey]::Down }
                        'C' { [PstuiKey]::Right }
                        'D' { [PstuiKey]::Left }
                        'H' { [PstuiKey]::Home }
                        'F' { [PstuiKey]::End }
                        'P' { [PstuiKey]::F1 }
                        'Q' { [PstuiKey]::F2 }
                        'R' { [PstuiKey]::F3 }
                        'S' { [PstuiKey]::F4 }
                        default { [PstuiKey]::None }
                    }
                    if ($key -ne [PstuiKey]::None) {
                        $events.Add([PstuiKeyEvent]::new($key, '', [PstuiKeyModifiers]::None))
                        $i += 3
                        continue
                    }
                }

                # Alt + Character (ESC followed by printable char)
                if ([int]$next -ge 0x20 -and [int]$next -le 0x7E) {
                    $events.Add([PstuiKeyEvent]::new([PstuiKey]::Character, [string]$next, [PstuiKeyModifiers]::Alt))
                    $i += 2
                    continue
                }

                $events.Add([PstuiKeyEvent]::new([PstuiKey]::Escape, '', [PstuiKeyModifiers]::None))
                $i++
                continue
            }

            $code = [int]$ch
            switch ($code) {
                13 {
                    $events.Add([PstuiKeyEvent]::new([PstuiKey]::Enter, '', [PstuiKeyModifiers]::None))
                    # Collapse CRLF into single Enter
                    if (($i + 1) -lt $len -and $inputText[$i + 1] -eq "`n") { $i++ }
                }
                10 { $events.Add([PstuiKeyEvent]::new([PstuiKey]::Enter, '', [PstuiKeyModifiers]::None)) }
                9 { $events.Add([PstuiKeyEvent]::new([PstuiKey]::Tab, '', [PstuiKeyModifiers]::None)) }
                8 { $events.Add([PstuiKeyEvent]::new([PstuiKey]::Backspace, '', [PstuiKeyModifiers]::None)) }
                127 { $events.Add([PstuiKeyEvent]::new([PstuiKey]::Backspace, '', [PstuiKeyModifiers]::None)) }
                32 { $events.Add([PstuiKeyEvent]::new([PstuiKey]::Space, ' ', [PstuiKeyModifiers]::None)) }
                { $_ -ge 1 -and $_ -le 26 } {
                    $letter = [string][char]([int][char]'a' + $code - 1)
                    $events.Add([PstuiKeyEvent]::new([PstuiKey]::Character, $letter, [PstuiKeyModifiers]::Control))
                }
                default {
                    # Handle UTF-16 surrogate pairs cleanly
                    if ([char]::IsHighSurrogate($ch) -and ($i + 1) -lt $len -and [char]::IsLowSurrogate($inputText[$i + 1])) {
                        $pair = $inputText.Substring($i, 2)
                        $events.Add([PstuiKeyEvent]::new([PstuiKey]::Character, $pair, [PstuiKeyModifiers]::None))
                        $i++
                    }
                    else {
                        $events.Add([PstuiKeyEvent]::new([PstuiKey]::Character, [string]$ch, [PstuiKeyModifiers]::None))
                    }
                }
            }
            $i++
        }

        return $events
    }
}

