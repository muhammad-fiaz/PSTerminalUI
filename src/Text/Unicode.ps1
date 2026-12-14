# Unicode grapheme segmentation, terminal column width, truncation, and word wrapping

class PsterminalUiUnicode {
    static [bool] IsAsciiPrintable([string]$text) {
        if ([string]::IsNullOrEmpty($text)) { return $true }
        for ($i = 0; $i -lt $text.Length; $i++) {
            $code = [int]$text[$i]
            if ($code -lt 0x20 -or $code -gt 0x7E) {
                return $false
            }
        }
        return $true
    }

    static [bool] ContainsControl([string]$text) {
        if ([string]::IsNullOrEmpty($text)) { return $false }
        foreach ($rune in $text.EnumerateRunes()) {
            if ([System.Text.Rune]::IsControl($rune)) {
                return $true
            }
        }
        return $false
    }

    static [bool] HasUncertainWidth([string]$symbol) {
        if ([string]::IsNullOrEmpty($symbol)) { return $false }
        return $symbol.IndexOf([char]0xFE0F) -ge 0
    }

    static [int] GetRuneWidth([System.Text.Rune]$rune) {
        $cp = $rune.Value

        # Fast path for ASCII printable
        if ($cp -ge 0x20 -and $cp -le 0x7E) { return 1 }

        # Control characters and DEL
        if ($cp -lt 0x20 -or ($cp -ge 0x7F -and $cp -le 0x9F)) { return 0 }

        # Zero-width format / variation selectors / joiners
        if ($cp -eq 0x200B -or $cp -eq 0x200C -or $cp -eq 0x200D -or
            ($cp -ge 0x200E -and $cp -le 0x200F) -or
            ($cp -ge 0x202A -and $cp -le 0x202E) -or
            ($cp -ge 0x2060 -and $cp -le 0x206F) -or
            ($cp -ge 0xFE00 -and $cp -le 0xFE0F) -or
            $cp -eq 0xFEFF -or
            ($cp -ge 0xE0100 -and $cp -le 0xE01EF)) {
            return 0
        }

        $cat = [System.Text.Rune]::GetUnicodeCategory($rune)
        if ($cat -eq [System.Globalization.UnicodeCategory]::NonSpacingMark -or
            $cat -eq [System.Globalization.UnicodeCategory]::EnclosingMark -or
            $cat -eq [System.Globalization.UnicodeCategory]::Format) {
            return 0
        }

        # Halfwidth Katakana sound marks (U+FF9E, U+FF9F) occupy 1 column each in terminals
        if ($cp -eq 0xFF9E -or $cp -eq 0xFF9F) { return 1 }

        # East Asian Wide / Fullwidth / Emoji ranges
        if (($cp -ge 0x1100 -and $cp -le 0x115F) -or
            $cp -eq 0x231A -or $cp -eq 0x231B -or
            $cp -eq 0x2329 -or $cp -eq 0x232A -or
            ($cp -ge 0x23E9 -and $cp -le 0x23EC) -or
            $cp -eq 0x23F0 -or $cp -eq 0x23F3 -or
            ($cp -ge 0x25FD -and $cp -le 0x25FE) -or
            $cp -eq 0x2614 -or $cp -eq 0x2615 -or
            ($cp -ge 0x2648 -and $cp -le 0x2653) -or
            $cp -eq 0x267F -or $cp -eq 0x2693 -or $cp -eq 0x26A1 -or
            $cp -eq 0x26AA -or $cp -eq 0x26AB -or
            $cp -eq 0x26BD -or $cp -eq 0x26BE -or
            $cp -eq 0x26C4 -or $cp -eq 0x26C5 -or
            $cp -eq 0x26CE -or $cp -eq 0x26D4 -or $cp -eq 0x26EA -or
            $cp -eq 0x26F2 -or $cp -eq 0x26F3 -or $cp -eq 0x26F5 -or
            $cp -eq 0x26FA -or $cp -eq 0x26FD -or
            $cp -eq 0x2705 -or $cp -eq 0x270A -or $cp -eq 0x270B -or
            $cp -eq 0x2728 -or $cp -eq 0x274C -or $cp -eq 0x274E -or
            ($cp -ge 0x2753 -and $cp -le 0x2755) -or $cp -eq 0x2757 -or
            ($cp -ge 0x2795 -and $cp -le 0x2797) -or $cp -eq 0x27B0 -or $cp -eq 0x27BF -or
            $cp -eq 0x2B1B -or $cp -eq 0x2B1C -or $cp -eq 0x2B50 -or $cp -eq 0x2B55 -or
            ($cp -ge 0x2E80 -and $cp -le 0x303E) -or
            ($cp -ge 0x3040 -and $cp -le 0x3247) -or
            ($cp -ge 0x3250 -and $cp -le 0x4DBF) -or
            ($cp -ge 0x4E00 -and $cp -le 0xA4CF) -or
            ($cp -ge 0xA960 -and $cp -le 0xA97F) -or
            ($cp -ge 0xAC00 -and $cp -le 0xD7A3) -or
            ($cp -ge 0xF900 -and $cp -le 0xFAFF) -or
            ($cp -ge 0xFE10 -and $cp -le 0xFE19) -or
            ($cp -ge 0xFE30 -and $cp -le 0xFE6F) -or
            ($cp -ge 0xFF00 -and $cp -le 0xFF60) -or
            ($cp -ge 0xFFE0 -and $cp -le 0xFFE6) -or
            ($cp -ge 0x1B000 -and $cp -le 0x1B2FF) -or
            ($cp -ge 0x1F000 -and $cp -le 0x1FAFF) -or
            ($cp -ge 0x20000 -and $cp -le 0x3FFFD)) {
            return 2
        }

        return 1
    }

    static [int] GetGraphemeWidth([string]$grapheme) {
        if ([string]::IsNullOrEmpty($grapheme)) { return 0 }
        if ($grapheme.Length -eq 1) {
            $code = [int]$grapheme[0]
            if ($code -ge 0x20 -and $code -le 0x7E) { return 1 }
            if ($code -lt 0x20 -or $code -eq 0x7F) { return 0 }
        }

        $hasVs16 = $false
        $hasVs15 = $false
        $hasZwj = $false
        $hasKeycap = $false
        $hasRegionalIndicator = $false
        $total = 0

        foreach ($rune in $grapheme.EnumerateRunes()) {
            $cp = $rune.Value
            if ($cp -eq 0xFE0F) { $hasVs16 = $true; continue }
            if ($cp -eq 0xFE0E) { $hasVs15 = $true; continue }
            if ($cp -eq 0x200D) { $hasZwj = $true; continue }
            if ($cp -eq 0x20E3) { $hasKeycap = $true; continue }
            if ($cp -ge 0x1F1E6 -and $cp -le 0x1F1FF) { $hasRegionalIndicator = $true }
            if ($hasZwj) {
                # ZWJ joins components into a single emoji cell cluster (width 2)
                continue
            }
            $total += [PsterminalUiUnicode]::GetRuneWidth($rune)
        }

        if ($hasRegionalIndicator) { return 2 }
        if ($hasKeycap) { return 2 }
        if ($hasZwj) { return 2 }
        if ($hasVs16 -and $total -eq 1) { return 2 }
        if ($hasVs15 -and $total -gt 1) { return 1 }
        return $total
    }

    static [System.Collections.Generic.List[string]] GetGraphemes([string]$text) {
        $result = [System.Collections.Generic.List[string]]::new()
        if ([string]::IsNullOrEmpty($text)) { return $result }

        if ([PsterminalUiUnicode]::IsAsciiPrintable($text)) {
            $result.Capacity = $text.Length
            for ($i = 0; $i -lt $text.Length; $i++) {
                $result.Add($text.Substring($i, 1))
            }
            return $result
        }

        $enum = [System.Globalization.StringInfo]::GetTextElementEnumerator($text)
        while ($enum.MoveNext()) {
            $result.Add($enum.GetTextElement())
        }
        return $result
    }

    static [int] GetDisplayWidth([string]$text) {
        if ([string]::IsNullOrEmpty($text)) { return 0 }
        if ([PsterminalUiUnicode]::IsAsciiPrintable($text)) { return $text.Length }

        $width = 0
        $enum = [System.Globalization.StringInfo]::GetTextElementEnumerator($text)
        while ($enum.MoveNext()) {
            $width += [PsterminalUiUnicode]::GetGraphemeWidth($enum.GetTextElement())
        }
        return $width
    }

    static [string] Truncate([string]$text, [int]$maxWidth, [string]$ellipsis) {
        if ([string]::IsNullOrEmpty($text) -or $maxWidth -le 0) { return '' }
        $totalW = [PsterminalUiUnicode]::GetDisplayWidth($text)
        if ($totalW -le $maxWidth) { return $text }

        $ell = if ($null -eq $ellipsis) { '' } else { $ellipsis }
        $ellW = [PsterminalUiUnicode]::GetDisplayWidth($ell)
        if ($ellW -ge $maxWidth) {
            return [PsterminalUiUnicode]::TruncateRaw($ell, $maxWidth)
        }
        $budget = $maxWidth - $ellW
        return ([PsterminalUiUnicode]::TruncateRaw($text, $budget) + $ell)
    }

    static [string] TruncateRaw([string]$text, [int]$maxWidth) {
        if ([string]::IsNullOrEmpty($text) -or $maxWidth -le 0) { return '' }
        if ([PsterminalUiUnicode]::IsAsciiPrintable($text)) {
            if ($text.Length -le $maxWidth) { return $text }
            return $text.Substring(0, $maxWidth)
        }
        $sb = [System.Text.StringBuilder]::new()
        $used = 0
        $enum = [System.Globalization.StringInfo]::GetTextElementEnumerator($text)
        while ($enum.MoveNext()) {
            $g = $enum.GetTextElement()
            if ([PsterminalUiUnicode]::ContainsControl($g)) { continue }
            $w = [PsterminalUiUnicode]::GetGraphemeWidth($g)
            if ($used + $w -gt $maxWidth) { break }
            $null = $sb.Append($g)
            $used += $w
        }
        return $sb.ToString()
    }
}
