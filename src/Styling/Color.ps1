# Terminal color representation, parsing, SGR conversion, and capability downsampling

class PsterminalUiColor {
    [PsterminalUiColorKind]$Kind
    [byte]$Index
    [byte]$R
    [byte]$G
    [byte]$B

    hidden static [int[][]]$Ansi16Rgb = @(
        @(0, 0, 0),       # Black
        @(128, 0, 0),     # Red
        @(0, 128, 0),     # Green
        @(128, 128, 0),   # Yellow
        @(0, 0, 128),     # Blue
        @(128, 0, 128),   # Magenta
        @(0, 128, 128),   # Cyan
        @(192, 192, 192), # Gray
        @(128, 128, 128), # DarkGray
        @(255, 0, 0),     # LightRed
        @(0, 255, 0),     # LightGreen
        @(255, 255, 0),   # LightYellow
        @(0, 0, 255),     # LightBlue
        @(255, 0, 255),   # LightMagenta
        @(0, 255, 255),   # LightCyan
        @(255, 255, 255)  # White
    )

    hidden static [int[]]$CubeSteps = @(0, 95, 135, 175, 215, 255)
    hidden static [PsterminalUiColor]$ResetSingleton = [PsterminalUiColor]::new([PsterminalUiColorKind]::Reset)

    PsterminalUiColor() {
        $this.Kind = [PsterminalUiColorKind]::Reset
        $this.Index = 0
        $this.R = 0
        $this.G = 0
        $this.B = 0
    }

    PsterminalUiColor([PsterminalUiColorKind]$kind) {
        $this.Kind = $kind
        $this.Index = 0
        $this.R = 0
        $this.G = 0
        $this.B = 0
    }

    static [PsterminalUiColor] Reset() {
        return [PsterminalUiColor]::ResetSingleton
    }

    static [PsterminalUiColor] Named([PsterminalUiColorKind]$kind) {
        if ($kind -eq [PsterminalUiColorKind]::Indexed -or $kind -eq [PsterminalUiColorKind]::Rgb) {
            throw [System.ArgumentException]::new("Use Indexed() or Rgb() for non-named colors.")
        }
        return [PsterminalUiColor]::new($kind)
    }

    static [PsterminalUiColor] Indexed([byte]$index) {
        $c = [PsterminalUiColor]::new([PsterminalUiColorKind]::Indexed)
        $c.Index = $index
        return $c
    }

    static [PsterminalUiColor] Rgb([byte]$r, [byte]$g, [byte]$b) {
        $c = [PsterminalUiColor]::new([PsterminalUiColorKind]::Rgb)
        $c.R = $r
        $c.G = $g
        $c.B = $b
        return $c
    }

    static [PsterminalUiColor] FromHex([string]$hex) {
        if ([string]::IsNullOrWhiteSpace($hex)) {
            throw [System.ArgumentException]::new('Hex color string cannot be empty.')
        }
        $trimmed = $hex.Trim().TrimStart('#')
        if ($trimmed.Length -eq 3) {
            $trimmed = "$($trimmed[0])$($trimmed[0])$($trimmed[1])$($trimmed[1])$($trimmed[2])$($trimmed[2])"
        }
        if ($trimmed.Length -ne 6 -or $trimmed -notmatch '^[0-9a-fA-F]{6}$') {
            throw [System.FormatException]::new("Invalid hex color '$hex'. Expected #RGB or #RRGGBB.")
        }
        $red = [System.Convert]::ToByte($trimmed.Substring(0, 2), 16)
        $green = [System.Convert]::ToByte($trimmed.Substring(2, 2), 16)
        $blue = [System.Convert]::ToByte($trimmed.Substring(4, 2), 16)
        return [PsterminalUiColor]::Rgb($red, $green, $blue)
    }

    static [PsterminalUiColor] Parse([string]$value) {
        if ([string]::IsNullOrWhiteSpace($value)) {
            return [PsterminalUiColor]::Reset()
        }
        $trimmed = $value.Trim()
        if ($trimmed.StartsWith('#')) {
            return [PsterminalUiColor]::FromHex($trimmed)
        }
        if ($trimmed -match '^rgb\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*\)$') {
            $red = [Math]::Clamp([int]$Matches[1], 0, 255)
            $green = [Math]::Clamp([int]$Matches[2], 0, 255)
            $blue = [Math]::Clamp([int]$Matches[3], 0, 255)
            return [PsterminalUiColor]::Rgb([byte]$red, [byte]$green, [byte]$blue)
        }
        $idx = 0
        if ([int]::TryParse($trimmed, [ref]$idx) -and $idx -ge 0 -and $idx -le 255) {
            return [PsterminalUiColor]::Indexed([byte]$idx)
        }

        $normalized = $trimmed.ToLowerInvariant().Replace(' ', '').Replace('-', '').Replace('_', '')
        $normalized = $normalized.Replace('bright', 'light').Replace('grey', 'gray').Replace('silver', 'gray')
        $normalized = $normalized.Replace('lightblack', 'darkgray').Replace('lightwhite', 'white')

        $map = @{
            'reset'        = [PsterminalUiColorKind]::Reset
            'default'      = [PsterminalUiColorKind]::Reset
            'black'        = [PsterminalUiColorKind]::Black
            'red'          = [PsterminalUiColorKind]::Red
            'green'        = [PsterminalUiColorKind]::Green
            'yellow'       = [PsterminalUiColorKind]::Yellow
            'blue'         = [PsterminalUiColorKind]::Blue
            'magenta'      = [PsterminalUiColorKind]::Magenta
            'cyan'         = [PsterminalUiColorKind]::Cyan
            'gray'         = [PsterminalUiColorKind]::Gray
            'darkgray'     = [PsterminalUiColorKind]::DarkGray
            'lightred'     = [PsterminalUiColorKind]::LightRed
            'lightgreen'   = [PsterminalUiColorKind]::LightGreen
            'lightyellow'  = [PsterminalUiColorKind]::LightYellow
            'lightblue'    = [PsterminalUiColorKind]::LightBlue
            'lightmagenta' = [PsterminalUiColorKind]::LightMagenta
            'lightcyan'    = [PsterminalUiColorKind]::LightCyan
            'white'        = [PsterminalUiColorKind]::White
        }
        if ($map.ContainsKey($normalized)) {
            return [PsterminalUiColor]::Named($map[$normalized])
        }
        throw [System.FormatException]::new("Unable to parse color '$value'.")
    }

    hidden [int[]] ToApproximateRgb() {
        if ($this.Kind -eq [PsterminalUiColorKind]::Rgb) {
            return @([int]$this.R, [int]$this.G, [int]$this.B)
        }
        if ($this.Kind -eq [PsterminalUiColorKind]::Indexed) {
            $i = [int]$this.Index
            if ($i -lt 16) {
                return [PsterminalUiColor]::Ansi16Rgb[$i]
            }
            if ($i -lt 232) {
                $c = $i - 16
                $ri = [int][Math]::Floor($c / 36)
                $gi = [int][Math]::Floor(($c % 36) / 6)
                $bi = $c % 6
                return @(
                    [PsterminalUiColor]::CubeSteps[$ri],
                    [PsterminalUiColor]::CubeSteps[$gi],
                    [PsterminalUiColor]::CubeSteps[$bi]
                )
            }
            $gray = 8 + ($i - 232) * 10
            return @($gray, $gray, $gray)
        }
        $k = [int]$this.Kind
        if ($k -ge 1 -and $k -le 16) {
            return [PsterminalUiColor]::Ansi16Rgb[$k - 1]
        }
        return @(0, 0, 0)
    }

    hidden static [byte] RgbToXterm256([int]$r, [int]$g, [int]$b) {
        # Nearest 6x6x6 cube point
        $bestCubeIdx = 16
        $bestCubeDist = [int]::MaxValue
        $nearestStep = {
            param([int]$v)
            $best = 0
            $bestD = [int]::MaxValue
            for ($i = 0; $i -lt 6; $i++) {
                $d = [Math]::Abs($v - [PsterminalUiColor]::CubeSteps[$i])
                if ($d -lt $bestD) {
                    $bestD = $d
                    $best = $i
                }
            }
            return $best
        }
        $ri = & $nearestStep $r
        $gi = & $nearestStep $g
        $bi = & $nearestStep $b
        $cr = [PsterminalUiColor]::CubeSteps[$ri]
        $cg = [PsterminalUiColor]::CubeSteps[$gi]
        $cb = [PsterminalUiColor]::CubeSteps[$bi]
        $bestCubeDist = ($r - $cr) * ($r - $cr) + ($g - $cg) * ($g - $cg) + ($b - $cb) * ($b - $cb)
        $bestCubeIdx = 16 + 36 * $ri + 6 * $gi + $bi

        # Nearest grayscale ramp point (232..255)
        $avg = [int][Math]::Round(($r + $g + $b) / 3.0)
        $grayStep = [Math]::Clamp([int][Math]::Round(($avg - 8) / 10.0), 0, 23)
        $gv = 8 + $grayStep * 10
        $grayDist = ($r - $gv) * ($r - $gv) + ($g - $gv) * ($g - $gv) + ($b - $gv) * ($b - $gv)

        if ($grayDist -lt $bestCubeDist) {
            return [byte](232 + $grayStep)
        }
        return [byte]$bestCubeIdx
    }

    hidden static [PsterminalUiColorKind] RgbToAnsi16([int]$r, [int]$g, [int]$b) {
        $bestIdx = 0
        $bestDist = [int]::MaxValue
        for ($i = 0; $i -lt 16; $i++) {
            $rgb = [PsterminalUiColor]::Ansi16Rgb[$i]
            $dr = $r - $rgb[0]
            $dg = $g - $rgb[1]
            $db = $b - $rgb[2]
            $dist = $dr * $dr + $dg * $dg + $db * $db
            if ($dist -lt $bestDist) {
                $bestDist = $dist
                $bestIdx = $i
            }
        }
        return [PsterminalUiColorKind]($bestIdx + 1)
    }

    [PsterminalUiColor] ResolveForDepth([PsterminalUiColorDepth]$depth) {
        if ($this.Kind -eq [PsterminalUiColorKind]::Reset -or $depth -eq [PsterminalUiColorDepth]::None) {
            return [PsterminalUiColor]::Reset()
        }
        if ($depth -eq [PsterminalUiColorDepth]::TrueColor) {
            return $this
        }
        if ($depth -eq [PsterminalUiColorDepth]::Ansi256) {
            if ($this.Kind -eq [PsterminalUiColorKind]::Rgb) {
                return [PsterminalUiColor]::Indexed([PsterminalUiColor]::RgbToXterm256($this.R, $this.G, $this.B))
            }
            return $this
        }
        # Ansi16
        if ($this.Kind -eq [PsterminalUiColorKind]::Rgb -or $this.Kind -eq [PsterminalUiColorKind]::Indexed) {
            $rgb = $this.ToApproximateRgb()
            return [PsterminalUiColor]::Named([PsterminalUiColor]::RgbToAnsi16($rgb[0], $rgb[1], $rgb[2]))
        }
        return $this
    }

    [string] ToFgSgr() {
        switch ($this.Kind) {
            ([PsterminalUiColorKind]::Reset) { return '39' }
            ([PsterminalUiColorKind]::Black) { return '30' }
            ([PsterminalUiColorKind]::Red) { return '31' }
            ([PsterminalUiColorKind]::Green) { return '32' }
            ([PsterminalUiColorKind]::Yellow) { return '33' }
            ([PsterminalUiColorKind]::Blue) { return '34' }
            ([PsterminalUiColorKind]::Magenta) { return '35' }
            ([PsterminalUiColorKind]::Cyan) { return '36' }
            ([PsterminalUiColorKind]::Gray) { return '37' }
            ([PsterminalUiColorKind]::DarkGray) { return '90' }
            ([PsterminalUiColorKind]::LightRed) { return '91' }
            ([PsterminalUiColorKind]::LightGreen) { return '92' }
            ([PsterminalUiColorKind]::LightYellow) { return '93' }
            ([PsterminalUiColorKind]::LightBlue) { return '94' }
            ([PsterminalUiColorKind]::LightMagenta) { return '95' }
            ([PsterminalUiColorKind]::LightCyan) { return '96' }
            ([PsterminalUiColorKind]::White) { return '97' }
            ([PsterminalUiColorKind]::Indexed) { return "38;5;$($this.Index)" }
            ([PsterminalUiColorKind]::Rgb) { return "38;2;$($this.R);$($this.G);$($this.B)" }
        }
        return '39'
    }

    [string] ToBgSgr() {
        switch ($this.Kind) {
            ([PsterminalUiColorKind]::Reset) { return '49' }
            ([PsterminalUiColorKind]::Black) { return '40' }
            ([PsterminalUiColorKind]::Red) { return '41' }
            ([PsterminalUiColorKind]::Green) { return '42' }
            ([PsterminalUiColorKind]::Yellow) { return '43' }
            ([PsterminalUiColorKind]::Blue) { return '44' }
            ([PsterminalUiColorKind]::Magenta) { return '45' }
            ([PsterminalUiColorKind]::Cyan) { return '46' }
            ([PsterminalUiColorKind]::Gray) { return '47' }
            ([PsterminalUiColorKind]::DarkGray) { return '100' }
            ([PsterminalUiColorKind]::LightRed) { return '101' }
            ([PsterminalUiColorKind]::LightGreen) { return '102' }
            ([PsterminalUiColorKind]::LightYellow) { return '103' }
            ([PsterminalUiColorKind]::LightBlue) { return '104' }
            ([PsterminalUiColorKind]::LightMagenta) { return '105' }
            ([PsterminalUiColorKind]::LightCyan) { return '106' }
            ([PsterminalUiColorKind]::White) { return '107' }
            ([PsterminalUiColorKind]::Indexed) { return "48;5;$($this.Index)" }
            ([PsterminalUiColorKind]::Rgb) { return "48;2;$($this.R);$($this.G);$($this.B)" }
        }
        return '49'
    }

    [string] ToUnderlineSgr() {
        switch ($this.Kind) {
            ([PsterminalUiColorKind]::Reset) { return '59' }
            ([PsterminalUiColorKind]::Indexed) { return "58;5;$($this.Index)" }
            ([PsterminalUiColorKind]::Rgb) { return "58;2;$($this.R);$($this.G);$($this.B)" }
            default {
                $rgb = $this.ToApproximateRgb()
                return "58;2;$($rgb[0]);$($rgb[1]);$($rgb[2])"
            }
        }
        return '59'
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PsterminalUiColor]) { return $false }
        if ($this.Kind -ne $other.Kind) { return $false }
        if ($this.Kind -eq [PsterminalUiColorKind]::Indexed) { return $this.Index -eq $other.Index }
        if ($this.Kind -eq [PsterminalUiColorKind]::Rgb) {
            return $this.R -eq $other.R -and $this.G -eq $other.G -and $this.B -eq $other.B
        }
        return $true
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine([int]$this.Kind, $this.Index, $this.R, $this.G, $this.B)
    }

    [string] ToString() {
        if ($this.Kind -eq [PsterminalUiColorKind]::Indexed) { return "Indexed($($this.Index))" }
        if ($this.Kind -eq [PsterminalUiColorKind]::Rgb) { return ("#{0:X2}{1:X2}{2:X2}" -f $this.R, $this.G, $this.B) }
        return $this.Kind.ToString()
    }
}

