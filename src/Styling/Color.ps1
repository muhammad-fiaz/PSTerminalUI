# Terminal color representation, parsing, SGR conversion, and capability downsampling

class PstuiColor {
    [PstuiColorKind]$Kind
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
    hidden static [PstuiColor]$ResetSingleton = [PstuiColor]::new([PstuiColorKind]::Reset)

    PstuiColor() {
        $this.Kind = [PstuiColorKind]::Reset
        $this.Index = 0
        $this.R = 0
        $this.G = 0
        $this.B = 0
    }

    PstuiColor([PstuiColorKind]$kind) {
        $this.Kind = $kind
        $this.Index = 0
        $this.R = 0
        $this.G = 0
        $this.B = 0
    }

    static [PstuiColor] Reset() {
        return [PstuiColor]::ResetSingleton
    }

    static [PstuiColor] Named([PstuiColorKind]$kind) {
        if ($kind -eq [PstuiColorKind]::Indexed -or $kind -eq [PstuiColorKind]::Rgb) {
            throw [System.ArgumentException]::new("Use Indexed() or Rgb() for non-named colors.")
        }
        return [PstuiColor]::new($kind)
    }

    static [PstuiColor] Indexed([byte]$index) {
        $c = [PstuiColor]::new([PstuiColorKind]::Indexed)
        $c.Index = $index
        return $c
    }

    static [PstuiColor] Rgb([byte]$r, [byte]$g, [byte]$b) {
        $c = [PstuiColor]::new([PstuiColorKind]::Rgb)
        $c.R = $r
        $c.G = $g
        $c.B = $b
        return $c
    }

    static [PstuiColor] FromHex([string]$hex) {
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
        return [PstuiColor]::Rgb($red, $green, $blue)
    }

    static [PstuiColor] Parse([string]$value) {
        if ([string]::IsNullOrWhiteSpace($value)) {
            return [PstuiColor]::Reset()
        }
        $trimmed = $value.Trim()
        if ($trimmed.StartsWith('#')) {
            return [PstuiColor]::FromHex($trimmed)
        }
        if ($trimmed -match '^rgb\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*\)$') {
            $red = [Math]::Clamp([int]$Matches[1], 0, 255)
            $green = [Math]::Clamp([int]$Matches[2], 0, 255)
            $blue = [Math]::Clamp([int]$Matches[3], 0, 255)
            return [PstuiColor]::Rgb([byte]$red, [byte]$green, [byte]$blue)
        }
        $idx = 0
        if ([int]::TryParse($trimmed, [ref]$idx) -and $idx -ge 0 -and $idx -le 255) {
            return [PstuiColor]::Indexed([byte]$idx)
        }

        $normalized = $trimmed.ToLowerInvariant().Replace(' ', '').Replace('-', '').Replace('_', '')
        $normalized = $normalized.Replace('bright', 'light').Replace('grey', 'gray').Replace('silver', 'gray')
        $normalized = $normalized.Replace('lightblack', 'darkgray').Replace('lightwhite', 'white')

        $map = @{
            'reset'        = [PstuiColorKind]::Reset
            'default'      = [PstuiColorKind]::Reset
            'black'        = [PstuiColorKind]::Black
            'red'          = [PstuiColorKind]::Red
            'green'        = [PstuiColorKind]::Green
            'yellow'       = [PstuiColorKind]::Yellow
            'blue'         = [PstuiColorKind]::Blue
            'magenta'      = [PstuiColorKind]::Magenta
            'cyan'         = [PstuiColorKind]::Cyan
            'gray'         = [PstuiColorKind]::Gray
            'darkgray'     = [PstuiColorKind]::DarkGray
            'lightred'     = [PstuiColorKind]::LightRed
            'lightgreen'   = [PstuiColorKind]::LightGreen
            'lightyellow'  = [PstuiColorKind]::LightYellow
            'lightblue'    = [PstuiColorKind]::LightBlue
            'lightmagenta' = [PstuiColorKind]::LightMagenta
            'lightcyan'    = [PstuiColorKind]::LightCyan
            'white'        = [PstuiColorKind]::White
        }
        if ($map.ContainsKey($normalized)) {
            return [PstuiColor]::Named($map[$normalized])
        }
        throw [System.FormatException]::new("Unable to parse color '$value'.")
    }

    hidden [int[]] ToApproximateRgb() {
        if ($this.Kind -eq [PstuiColorKind]::Rgb) {
            return @([int]$this.R, [int]$this.G, [int]$this.B)
        }
        if ($this.Kind -eq [PstuiColorKind]::Indexed) {
            $i = [int]$this.Index
            if ($i -lt 16) {
                return [PstuiColor]::Ansi16Rgb[$i]
            }
            if ($i -lt 232) {
                $c = $i - 16
                $ri = [int][Math]::Floor($c / 36)
                $gi = [int][Math]::Floor(($c % 36) / 6)
                $bi = $c % 6
                return @(
                    [PstuiColor]::CubeSteps[$ri],
                    [PstuiColor]::CubeSteps[$gi],
                    [PstuiColor]::CubeSteps[$bi]
                )
            }
            $gray = 8 + ($i - 232) * 10
            return @($gray, $gray, $gray)
        }
        $k = [int]$this.Kind
        if ($k -ge 1 -and $k -le 16) {
            return [PstuiColor]::Ansi16Rgb[$k - 1]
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
                $d = [Math]::Abs($v - [PstuiColor]::CubeSteps[$i])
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
        $cr = [PstuiColor]::CubeSteps[$ri]
        $cg = [PstuiColor]::CubeSteps[$gi]
        $cb = [PstuiColor]::CubeSteps[$bi]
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

    hidden static [PstuiColorKind] RgbToAnsi16([int]$r, [int]$g, [int]$b) {
        $bestIdx = 0
        $bestDist = [int]::MaxValue
        for ($i = 0; $i -lt 16; $i++) {
            $rgb = [PstuiColor]::Ansi16Rgb[$i]
            $dr = $r - $rgb[0]
            $dg = $g - $rgb[1]
            $db = $b - $rgb[2]
            $dist = $dr * $dr + $dg * $dg + $db * $db
            if ($dist -lt $bestDist) {
                $bestDist = $dist
                $bestIdx = $i
            }
        }
        return [PstuiColorKind]($bestIdx + 1)
    }

    [PstuiColor] ResolveForDepth([PstuiColorDepth]$depth) {
        if ($this.Kind -eq [PstuiColorKind]::Reset -or $depth -eq [PstuiColorDepth]::None) {
            return [PstuiColor]::Reset()
        }
        if ($depth -eq [PstuiColorDepth]::TrueColor) {
            return $this
        }
        if ($depth -eq [PstuiColorDepth]::Ansi256) {
            if ($this.Kind -eq [PstuiColorKind]::Rgb) {
                return [PstuiColor]::Indexed([PstuiColor]::RgbToXterm256($this.R, $this.G, $this.B))
            }
            return $this
        }
        # Ansi16
        if ($this.Kind -eq [PstuiColorKind]::Rgb -or $this.Kind -eq [PstuiColorKind]::Indexed) {
            $rgb = $this.ToApproximateRgb()
            return [PstuiColor]::Named([PstuiColor]::RgbToAnsi16($rgb[0], $rgb[1], $rgb[2]))
        }
        return $this
    }

    [string] ToFgSgr() {
        switch ($this.Kind) {
            ([PstuiColorKind]::Reset) { return '39' }
            ([PstuiColorKind]::Black) { return '30' }
            ([PstuiColorKind]::Red) { return '31' }
            ([PstuiColorKind]::Green) { return '32' }
            ([PstuiColorKind]::Yellow) { return '33' }
            ([PstuiColorKind]::Blue) { return '34' }
            ([PstuiColorKind]::Magenta) { return '35' }
            ([PstuiColorKind]::Cyan) { return '36' }
            ([PstuiColorKind]::Gray) { return '37' }
            ([PstuiColorKind]::DarkGray) { return '90' }
            ([PstuiColorKind]::LightRed) { return '91' }
            ([PstuiColorKind]::LightGreen) { return '92' }
            ([PstuiColorKind]::LightYellow) { return '93' }
            ([PstuiColorKind]::LightBlue) { return '94' }
            ([PstuiColorKind]::LightMagenta) { return '95' }
            ([PstuiColorKind]::LightCyan) { return '96' }
            ([PstuiColorKind]::White) { return '97' }
            ([PstuiColorKind]::Indexed) { return "38;5;$($this.Index)" }
            ([PstuiColorKind]::Rgb) { return "38;2;$($this.R);$($this.G);$($this.B)" }
        }
        return '39'
    }

    [string] ToBgSgr() {
        switch ($this.Kind) {
            ([PstuiColorKind]::Reset) { return '49' }
            ([PstuiColorKind]::Black) { return '40' }
            ([PstuiColorKind]::Red) { return '41' }
            ([PstuiColorKind]::Green) { return '42' }
            ([PstuiColorKind]::Yellow) { return '43' }
            ([PstuiColorKind]::Blue) { return '44' }
            ([PstuiColorKind]::Magenta) { return '45' }
            ([PstuiColorKind]::Cyan) { return '46' }
            ([PstuiColorKind]::Gray) { return '47' }
            ([PstuiColorKind]::DarkGray) { return '100' }
            ([PstuiColorKind]::LightRed) { return '101' }
            ([PstuiColorKind]::LightGreen) { return '102' }
            ([PstuiColorKind]::LightYellow) { return '103' }
            ([PstuiColorKind]::LightBlue) { return '104' }
            ([PstuiColorKind]::LightMagenta) { return '105' }
            ([PstuiColorKind]::LightCyan) { return '106' }
            ([PstuiColorKind]::White) { return '107' }
            ([PstuiColorKind]::Indexed) { return "48;5;$($this.Index)" }
            ([PstuiColorKind]::Rgb) { return "48;2;$($this.R);$($this.G);$($this.B)" }
        }
        return '49'
    }

    [string] ToUnderlineSgr() {
        switch ($this.Kind) {
            ([PstuiColorKind]::Reset) { return '59' }
            ([PstuiColorKind]::Indexed) { return "58;5;$($this.Index)" }
            ([PstuiColorKind]::Rgb) { return "58;2;$($this.R);$($this.G);$($this.B)" }
            default {
                $rgb = $this.ToApproximateRgb()
                return "58;2;$($rgb[0]);$($rgb[1]);$($rgb[2])"
            }
        }
        return '59'
    }

    [bool] Equals([object]$other) {
        if ($other -isnot [PstuiColor]) { return $false }
        if ($this.Kind -ne $other.Kind) { return $false }
        if ($this.Kind -eq [PstuiColorKind]::Indexed) { return $this.Index -eq $other.Index }
        if ($this.Kind -eq [PstuiColorKind]::Rgb) {
            return $this.R -eq $other.R -and $this.G -eq $other.G -and $this.B -eq $other.B
        }
        return $true
    }

    [int] GetHashCode() {
        return [System.HashCode]::Combine([int]$this.Kind, $this.Index, $this.R, $this.G, $this.B)
    }

    [string] ToString() {
        if ($this.Kind -eq [PstuiColorKind]::Indexed) { return "Indexed($($this.Index))" }
        if ($this.Kind -eq [PstuiColorKind]::Rgb) { return ("#{0:X2}{1:X2}{2:X2}" -f $this.R, $this.G, $this.B) }
        return $this.Kind.ToString()
    }
}

