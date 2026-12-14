# Console input reader bridging System.Console.ReadKey, VT sequence bursts, and window resize polling

class PsterminalUiInputReader {
    hidden [PsterminalUiSize]$LastSize
    hidden [PsterminalUiVtInputParser]$VtParser
    hidden [System.Collections.Generic.Queue[PsterminalUiEvent]]$Pending

    PsterminalUiInputReader() {
        $this.LastSize = Get-PSTerminalUISafeConsoleSize
        $this.VtParser = [PsterminalUiVtInputParser]::new()
        $this.Pending = [System.Collections.Generic.Queue[PsterminalUiEvent]]::new()
    }

    static [PsterminalUiKeyEvent] ConvertConsoleKeyInfo([System.ConsoleKeyInfo]$keyInfo) {
        $mods = [int][PsterminalUiKeyModifiers]::None
        if (($keyInfo.Modifiers -band [System.ConsoleModifiers]::Shift) -ne 0) {
            $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Shift
        }
        if (($keyInfo.Modifiers -band [System.ConsoleModifiers]::Alt) -ne 0) {
            $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Alt
        }
        if (($keyInfo.Modifiers -band [System.ConsoleModifiers]::Control) -ne 0) {
            $mods = $mods -bor [int][PsterminalUiKeyModifiers]::Control
        }
        $pMods = [PsterminalUiKeyModifiers]$mods

        $mapped = switch ($keyInfo.Key) {
            ([System.ConsoleKey]::Enter) { [PsterminalUiKey]::Enter }
            ([System.ConsoleKey]::Escape) { [PsterminalUiKey]::Escape }
            ([System.ConsoleKey]::Backspace) { [PsterminalUiKey]::Backspace }
            ([System.ConsoleKey]::Tab) {
                if (($mods -band [int][PsterminalUiKeyModifiers]::Shift) -ne 0) { [PsterminalUiKey]::BackTab } else { [PsterminalUiKey]::Tab }
            }
            ([System.ConsoleKey]::Spacebar) { [PsterminalUiKey]::Space }
            ([System.ConsoleKey]::Delete) { [PsterminalUiKey]::Delete }
            ([System.ConsoleKey]::Insert) { [PsterminalUiKey]::Insert }
            ([System.ConsoleKey]::Home) { [PsterminalUiKey]::Home }
            ([System.ConsoleKey]::End) { [PsterminalUiKey]::End }
            ([System.ConsoleKey]::PageUp) { [PsterminalUiKey]::PageUp }
            ([System.ConsoleKey]::PageDown) { [PsterminalUiKey]::PageDown }
            ([System.ConsoleKey]::UpArrow) { [PsterminalUiKey]::Up }
            ([System.ConsoleKey]::DownArrow) { [PsterminalUiKey]::Down }
            ([System.ConsoleKey]::LeftArrow) { [PsterminalUiKey]::Left }
            ([System.ConsoleKey]::RightArrow) { [PsterminalUiKey]::Right }
            ([System.ConsoleKey]::F1) { [PsterminalUiKey]::F1 }
            ([System.ConsoleKey]::F2) { [PsterminalUiKey]::F2 }
            ([System.ConsoleKey]::F3) { [PsterminalUiKey]::F3 }
            ([System.ConsoleKey]::F4) { [PsterminalUiKey]::F4 }
            ([System.ConsoleKey]::F5) { [PsterminalUiKey]::F5 }
            ([System.ConsoleKey]::F6) { [PsterminalUiKey]::F6 }
            ([System.ConsoleKey]::F7) { [PsterminalUiKey]::F7 }
            ([System.ConsoleKey]::F8) { [PsterminalUiKey]::F8 }
            ([System.ConsoleKey]::F9) { [PsterminalUiKey]::F9 }
            ([System.ConsoleKey]::F10) { [PsterminalUiKey]::F10 }
            ([System.ConsoleKey]::F11) { [PsterminalUiKey]::F11 }
            ([System.ConsoleKey]::F12) { [PsterminalUiKey]::F12 }
            default { [PsterminalUiKey]::Character }
        }

        if ($mapped -eq [PsterminalUiKey]::Space) {
            return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Space, ' ', $pMods)
        }
        if ($mapped -ne [PsterminalUiKey]::Character) {
            return [PsterminalUiKeyEvent]::new($mapped, '', $pMods)
        }

        $ch = $keyInfo.KeyChar
        if ($ch -eq [char]0) {
            # Fallback to letter when Control modifier produces NUL or non-printable keychar
            $keyStr = $keyInfo.Key.ToString()
            if ($keyStr.Length -eq 1) {
                $chStr = if (($mods -band [int][PsterminalUiKeyModifiers]::Shift) -ne 0) { $keyStr } else { $keyStr.ToLowerInvariant() }
                return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Character, $chStr, $pMods)
            }
            return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::None, '', $pMods)
        }
        if ([int]$ch -ge 1 -and [int]$ch -le 26 -and ($mods -band [int][PsterminalUiKeyModifiers]::Control) -ne 0) {
            $letter = [string][char]([int][char]'a' + [int]$ch - 1)
            return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Character, $letter, $pMods)
        }
        return [PsterminalUiKeyEvent]::new([PsterminalUiKey]::Character, [string]$ch, $pMods)
    }

    [PsterminalUiEvent] ReadConsoleEvent([int]$timeoutMs) {
        if ($this.Pending.Count -gt 0) {
            return $this.Pending.Dequeue()
        }

        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        while ($true) {
            # Check terminal resize first
            $curSize = Get-PSTerminalUISafeConsoleSize
            if (-not $curSize.Equals($this.LastSize)) {
                $this.LastSize = $curSize
                return [PsterminalUiResizeEvent]::new($curSize.Width, $curSize.Height)
            }

            try {
                if ([System.Console]::KeyAvailable) {
                    $keyInfo = [System.Console]::ReadKey($true)
                    # If ESC arrived and buffered bytes follow immediately, read the VT burst (mouse, paste, etc.)
                    if ($keyInfo.Key -eq [System.ConsoleKey]::Escape -and [System.Console]::KeyAvailable) {
                        $sb = [System.Text.StringBuilder]::new()
                        $null = $sb.Append([char]0x1B)
                        $guard = 0
                        while ([System.Console]::KeyAvailable -and $guard -lt 256) {
                            $nextKey = [System.Console]::ReadKey($true)
                            if ($nextKey.KeyChar -ne [char]0) {
                                $null = $sb.Append($nextKey.KeyChar)
                            }
                            $guard++
                        }
                        $parsed = $this.VtParser.Parse($sb.ToString())
                        foreach ($ev in $parsed) {
                            $this.Pending.Enqueue($ev)
                        }
                        if ($this.Pending.Count -gt 0) {
                            return $this.Pending.Dequeue()
                        }
                    }
                    return [PsterminalUiInputReader]::ConvertConsoleKeyInfo($keyInfo)
                }
            }
            catch {
                Write-PSTerminalUIDiagnosticInternal -Category 'InputReader' -Message 'Console input poll error.' -Level ([PsterminalUiDiagnosticLevel]::Debug) -Data @{ Error = $_.Exception.Message }
                return $null
            }

            if ($timeoutMs -le 0 -or $sw.ElapsedMilliseconds -ge $timeoutMs) {
                return $null
            }
            $rem = [int][Math]::Min(12, [Math]::Max(1, $timeoutMs - $sw.ElapsedMilliseconds))
            [System.Threading.Thread]::Sleep($rem)
        }
        return $null
    }
}
