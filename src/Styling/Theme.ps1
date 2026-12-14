# Theme definitions and built-in theme registry

class PstuiTheme {
    [string]$Name
    [PstuiStyle]$Base
    [PstuiStyle]$Surface
    [PstuiStyle]$SurfaceAlt
    [PstuiStyle]$Border
    [PstuiStyle]$BorderFocused
    [PstuiStyle]$Title
    [PstuiStyle]$Text
    [PstuiStyle]$TextMuted
    [PstuiStyle]$Primary
    [PstuiStyle]$Secondary
    [PstuiStyle]$Accent
    [PstuiStyle]$Selection
    [PstuiStyle]$Disabled
    [PstuiStyle]$Info
    [PstuiStyle]$Success
    [PstuiStyle]$Warning
    [PstuiStyle]$Error
    [PstuiStyle]$Input
    [PstuiStyle]$InputFocused
    [PstuiStyle]$Button
    [PstuiStyle]$ButtonFocused
    [PstuiStyle]$ButtonPressed
    [PstuiStyle]$Header
    [PstuiStyle]$Footer
    [PstuiStyle]$Tooltip
    [PstuiBorderType]$DefaultBorderType
    [hashtable]$Custom

    PstuiTheme() {
        $this.Name = 'Default'
        $this.Base = [PstuiStyle]::Default()
        $this.Surface = [PstuiStyle]::Default()
        $this.SurfaceAlt = [PstuiStyle]::Default()
        $this.Border = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Gray))
        $this.BorderFocused = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
        $this.Title = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithModifier([PstuiModifier]::Bold)
        $this.Text = [PstuiStyle]::Default()
        $this.TextMuted = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
        $this.Primary = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Cyan))
        $this.Secondary = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Blue))
        $this.Accent = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Yellow))
        $this.Selection = [PstuiStyle]::Default().WithModifier([PstuiModifier]::Reversed)
        $this.Disabled = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::DarkGray)).WithModifier([PstuiModifier]::Dim)
        $this.Info = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightBlue))
        $this.Success = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightGreen))
        $this.Warning = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightYellow))
        $this.Error = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightRed))
        $this.Input = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White))
        $this.InputFocused = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::LightCyan))
        $this.Button = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithBg([PstuiColor]::Named([PstuiColorKind]::DarkGray))
        $this.ButtonFocused = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Cyan)).WithModifier([PstuiModifier]::Bold)
        $this.ButtonPressed = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::Yellow)).WithModifier([PstuiModifier]::Bold)
        $this.Header = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::White)).WithBg([PstuiColor]::Named([PstuiColorKind]::Blue)).WithModifier([PstuiModifier]::Bold)
        $this.Footer = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Gray))
        $this.Tooltip = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Black)).WithBg([PstuiColor]::Named([PstuiColorKind]::LightYellow))
        $this.DefaultBorderType = [PstuiBorderType]::Rounded
        $this.Custom = @{}
    }

    static [PstuiTheme] CreateDark() {
        $t = [PstuiTheme]::new()
        $t.Name = 'Dark'
        $bg = [PstuiColor]::Rgb(18, 22, 31)
        $surfaceColor = [PstuiColor]::Rgb(26, 32, 44)
        $surfaceAltColor = [PstuiColor]::Rgb(36, 44, 60)
        $fg = [PstuiColor]::Rgb(226, 232, 240)
        $muted = [PstuiColor]::Rgb(138, 150, 170)
        $cyan = [PstuiColor]::Rgb(56, 189, 248)
        $blue = [PstuiColor]::Rgb(96, 165, 250)
        $amber = [PstuiColor]::Rgb(251, 191, 36)
        $green = [PstuiColor]::Rgb(74, 222, 128)
        $red = [PstuiColor]::Rgb(248, 113, 113)

        $t.Base = [PstuiStyle]::Default().WithFg($fg).WithBg($bg)
        $t.Surface = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceColor)
        $t.SurfaceAlt = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.Border = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(71, 85, 105))
        $t.BorderFocused = [PstuiStyle]::Default().WithFg($cyan).WithModifier([PstuiModifier]::Bold)
        $t.Title = [PstuiStyle]::Default().WithFg($cyan).WithModifier([PstuiModifier]::Bold)
        $t.Text = [PstuiStyle]::Default().WithFg($fg)
        $t.TextMuted = [PstuiStyle]::Default().WithFg($muted)
        $t.Primary = [PstuiStyle]::Default().WithFg($cyan)
        $t.Secondary = [PstuiStyle]::Default().WithFg($blue)
        $t.Accent = [PstuiStyle]::Default().WithFg($amber)
        $t.Selection = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(15, 23, 42)).WithBg($cyan).WithModifier([PstuiModifier]::Bold)
        $t.Info = [PstuiStyle]::Default().WithFg($blue)
        $t.Success = [PstuiStyle]::Default().WithFg($green)
        $t.Warning = [PstuiStyle]::Default().WithFg($amber)
        $t.Error = [PstuiStyle]::Default().WithFg($red)
        $t.Input = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.InputFocused = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(255, 255, 255)).WithBg($surfaceAltColor)
        $t.Button = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.ButtonFocused = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(15, 23, 42)).WithBg($cyan).WithModifier([PstuiModifier]::Bold)
        $t.Header = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(255, 255, 255)).WithBg($surfaceAltColor).WithModifier([PstuiModifier]::Bold)
        $t.Footer = [PstuiStyle]::Default().WithFg($muted).WithBg($bg)
        return $t
    }

    static [PstuiTheme] CreateLight() {
        $t = [PstuiTheme]::new()
        $t.Name = 'Light'
        $bg = [PstuiColor]::Rgb(248, 250, 252)
        $surfaceColor = [PstuiColor]::Rgb(255, 255, 255)
        $surfaceAltColor = [PstuiColor]::Rgb(226, 232, 240)
        $fg = [PstuiColor]::Rgb(15, 23, 42)
        $muted = [PstuiColor]::Rgb(100, 116, 139)
        $accentColor = [PstuiColor]::Rgb(2, 132, 199)

        $t.Base = [PstuiStyle]::Default().WithFg($fg).WithBg($bg)
        $t.Surface = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceColor)
        $t.SurfaceAlt = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.Border = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(148, 163, 184))
        $t.BorderFocused = [PstuiStyle]::Default().WithFg($accentColor).WithModifier([PstuiModifier]::Bold)
        $t.Title = [PstuiStyle]::Default().WithFg($accentColor).WithModifier([PstuiModifier]::Bold)
        $t.Text = [PstuiStyle]::Default().WithFg($fg)
        $t.TextMuted = [PstuiStyle]::Default().WithFg($muted)
        $t.Primary = [PstuiStyle]::Default().WithFg($accentColor)
        $t.Secondary = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(37, 99, 235))
        $t.Accent = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(217, 119, 6))
        $t.Selection = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(255, 255, 255)).WithBg($accentColor).WithModifier([PstuiModifier]::Bold)
        $t.Input = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceColor)
        $t.InputFocused = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.Button = [PstuiStyle]::Default().WithFg($fg).WithBg($surfaceAltColor)
        $t.ButtonFocused = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(255, 255, 255)).WithBg($accentColor).WithModifier([PstuiModifier]::Bold)
        $t.Header = [PstuiStyle]::Default().WithFg([PstuiColor]::Rgb(255, 255, 255)).WithBg($accentColor).WithModifier([PstuiModifier]::Bold)
        $t.Footer = [PstuiStyle]::Default().WithFg($muted).WithBg($bg)
        return $t
    }

    static [PstuiTheme] CreateHighContrast() {
        $t = [PstuiTheme]::new()
        $t.Name = 'HighContrast'
        $black = [PstuiColor]::Named([PstuiColorKind]::Black)
        $white = [PstuiColor]::Named([PstuiColorKind]::White)
        $yellow = [PstuiColor]::Named([PstuiColorKind]::LightYellow)
        $cyan = [PstuiColor]::Named([PstuiColorKind]::LightCyan)
        $t.Base = [PstuiStyle]::Default().WithFg($white).WithBg($black)
        $t.Surface = [PstuiStyle]::Default().WithFg($white).WithBg($black)
        $t.SurfaceAlt = [PstuiStyle]::Default().WithFg($white).WithBg($black)
        $t.Border = [PstuiStyle]::Default().WithFg($white)
        $t.BorderFocused = [PstuiStyle]::Default().WithFg($yellow).WithModifier([PstuiModifier]::Bold)
        $t.Title = [PstuiStyle]::Default().WithFg($yellow).WithModifier([PstuiModifier]::Bold)
        $t.Text = [PstuiStyle]::Default().WithFg($white)
        $t.TextMuted = [PstuiStyle]::Default().WithFg([PstuiColor]::Named([PstuiColorKind]::Gray))
        $t.Primary = [PstuiStyle]::Default().WithFg($cyan).WithModifier([PstuiModifier]::Bold)
        $t.Selection = [PstuiStyle]::Default().WithFg($black).WithBg($yellow).WithModifier([PstuiModifier]::Bold)
        $t.Button = [PstuiStyle]::Default().WithFg($white).WithBg($black).WithModifier([PstuiModifier]::Underlined)
        $t.ButtonFocused = [PstuiStyle]::Default().WithFg($black).WithBg($yellow).WithModifier([PstuiModifier]::Bold)
        $t.DefaultBorderType = [PstuiBorderType]::Double
        return $t
    }
}

$script:PSTUIThemes = @{
    'Default'      = [PstuiTheme]::new()
    'Dark'         = [PstuiTheme]::CreateDark()
    'Light'        = [PstuiTheme]::CreateLight()
    'HighContrast' = [PstuiTheme]::CreateHighContrast()
}
$script:PSTUICurrentTheme = $script:PSTUIThemes['Default']

