# PSTerminalUI Examples Gallery

The `examples/` directory provides runnable, standalone PowerShell 7+ demonstrations showing how to consume **PSTerminalUI** as a reusable library exclusively through its public Verb-Noun cmdlets and exported types.

## Prerequisites

- **PowerShell 7.4+** (developed and validated on PowerShell **7.7.1**)
- Modern ANSI/VT terminal emulator (Windows Terminal, modern Linux terminal, macOS Terminal / iTerm2)

## Running Examples

### From a Repository Checkout (Development Workflow)

Every script automatically resolves and imports `..\PSTerminalUI.psd1` relative to the repository root:

```powershell
pwsh -NoProfile -File .\examples\basic\hello-world.ps1
pwsh -NoProfile -File .\examples\applications\system-dashboard.ps1
```

### With an Installed Module

Once PSTerminalUI is installed on your `$env:PSModulePath`, you can run scripts after importing the module cleanly:

```powershell
Import-Module PSTerminalUI
pwsh -NoProfile -File .\examples\widgets\table.ps1
```

### Headless Smoke Testing Mode

All examples accept `-Backend` and `-MaxFrames` parameters so CI or Pester can run them against an in-memory `PsterminalUiTestBackend` without requiring a live interactive console:

```powershell
Import-Module .\PSTerminalUI.psd1 -Force
$backend = New-PSTerminalUITestBackend -Width 100 -Height 30
.\examples\basic\hello-world.ps1 -Backend $backend -MaxFrames 2
Export-PSTerminalUIBufferText -Source $backend
```

---

## Categorized Examples

### 1. Basic (`examples/basic/`)

| Script | Description | Key Concepts |
| --- | --- | --- |
| [`hello-world.ps1`](./basic/hello-world.ps1) | Minimal application loop with bordered greeting | `New-PSTerminalUIApplication`, `Start-PSTerminalUIApplication`, `New-PSTerminalUIBlock` |
| [`text-and-styles.ps1`](./basic/text-and-styles.ps1) | Styled spans, multi-line rich text, ANSI conversion | `New-PSTerminalUISpan`, `New-PSTerminalUILine`, `ConvertFrom-PSTerminalUIAnsi` |
| [`colors-and-modifiers.ps1`](./basic/colors-and-modifiers.ps1) | Named 16, Indexed 256, Hex RGB colors and text modifiers | `New-PSTerminalUIColor`, `New-PSTerminalUIStyle` |
| [`borders-and-separators.ps1`](./basic/borders-and-separators.ps1) | Side-by-side border sets and horizontal dividers | `PsterminalUiBorderType`, `New-PSTerminalUISeparator` |
| [`panels-and-containers.ps1`](./basic/panels-and-containers.ps1) | Framing widgets with padded Panels and centered Containers | `New-PSTerminalUIPanel`, `New-PSTerminalUIContainer` |

### 2. Layouts (`examples/layouts/`)

| Script | Description | Key Concepts |
| --- | --- | --- |
| [`horizontal-layout.ps1`](./layouts/horizontal-layout.ps1) | Horizontal pane splitting with Length, Percentage, Fill | `New-PSTerminalUILayout`, `Split-PSTerminalUILayout` |
| [`vertical-layout.ps1`](./layouts/vertical-layout.ps1) | Header/Body/Footer vertical proportions | `New-PSTerminalUIConstraint` |
| [`grid-layout.ps1`](./layouts/grid-layout.ps1) | 2D constraint Grid supporting `RowSpan` and `ColumnSpan` | `New-PSTerminalUIGrid` |
| [`flex-layout.ps1`](./layouts/flex-layout.ps1) | Comparison of `Start`, `Center`, `SpaceBetween`, `SpaceEvenly` | `New-PSTerminalUIFlex`, `PsterminalUiFlex` |
| [`nested-layout.ps1`](./layouts/nested-layout.ps1) | Composing `Row` and `Column` widgets recursively | `New-PSTerminalUIRow`, `New-PSTerminalUIColumn` |
| [`responsive-layout.ps1`](./layouts/responsive-layout.ps1) | Breakpoint switching across Compact, Medium, Wide viewports | Dynamic `$frame.Area` adaptation |
| [`padding-and-spacing.ps1`](./layouts/padding-and-spacing.ps1) | Comparing Margin, Padding, and inter-widget Spacing | `New-PSTerminalUIMargin`, `New-PSTerminalUIPadding` |
| [`alignment-and-sizing.ps1`](./layouts/alignment-and-sizing.ps1) | `Min`, `Max`, and `Ratio` constraints alongside alignment | Constraint solver priority |

### 3. Widgets (`examples/widgets/`)

| Script | Widget(s) | Key Concepts |
| --- | --- | --- |
| [`text.ps1`](./widgets/text.ps1) | `TextWidget` | Left/Center/Right text alignment |
| [`paragraph.ps1`](./widgets/paragraph.ps1) | `Paragraph` | Word wrapping and vertical `ScrollY` |
| [`button.ps1`](./widgets/button.ps1) | `Button` | Click & keyboard activation callback |
| [`text-input.ps1`](./widgets/text-input.ps1) | `TextInput` | Cursor navigation, validation, submit |
| [`text-area.ps1`](./widgets/text-area.ps1) | `TextArea` | Multi-line editing with line numbers |
| [`checkbox.ps1`](./widgets/checkbox.ps1) | `Checkbox` | Boolean toggle and keyboard/mouse input |
| [`radio-group.ps1`](./widgets/radio-group.ps1) | `RadioGroup` | Exclusive vertical/horizontal choice |
| [`select.ps1`](./widgets/select.ps1) | `Select` | Compact inline option cycler |
| [`dropdown.ps1`](./widgets/dropdown.ps1) | `Dropdown` | Expandable floating option menu |
| [`list.ps1`](./widgets/list.ps1) | `List` | Scrollable list with `PsterminalUiListState` |
| [`table.ps1`](./widgets/table.ps1) | `Table` | Constrained columns, header/footer, row selection |
| [`tabs.ps1`](./widgets/tabs.ps1) | `Tabs` | Multi-view tabbed navigation header |
| [`menu.ps1`](./widgets/menu.ps1) | `Menu` | Shortcuts, separators, disabled entries |
| [`progress-bar.ps1`](./widgets/progress-bar.ps1) | `ProgressBar` | Tick-driven task completion bar |
| [`gauge.ps1`](./widgets/gauge.ps1) | `Gauge` | Proportional 8-step fractional block bar |
| [`sparkline.ps1`](./widgets/sparkline.ps1) | `Sparkline` | 9-level time-series micro chart |
| [`bar-chart.ps1`](./widgets/bar-chart.ps1) | `BarChart` | Categorical labeled vertical bars |
| [`chart.ps1`](./widgets/chart.ps1) | `Chart` | 2D Cartesian Braille plot with legends |
| [`spinner.ps1`](./widgets/spinner.ps1) | `Spinner` | Animated frame sequences |
| [`status-and-badge.ps1`](./widgets/status-and-badge.ps1) | `Status`, `Badge` | Status severity bars & pill badges |
| [`breadcrumb.ps1`](./widgets/breadcrumb.ps1) | `Breadcrumb` | Hierarchical path indicator |
| [`dialog-and-modal.ps1`](./widgets/dialog-and-modal.ps1) | `Dialog`, `Stack` | Centered confirmation prompt |
| [`notifications.ps1`](./widgets/notifications.ps1) | `Notification`, `Tooltip` | Timed toast stack & anchor tooltips |
| [`scrollable-content.ps1`](./widgets/scrollable-content.ps1) | `Viewport`, `Scrollbar` | Scrollable child container & thumb bar |

### 4. Interaction & State (`examples/interaction/`)

- [`keyboard-input.ps1`](./interaction/keyboard-input.ps1) - Key codes, modifiers, and `KeyMap` shortcuts
- [`mouse-input.ps1`](./interaction/mouse-input.ps1) - SGR mouse coordinates, clicks, and button hit-testing
- [`focus-navigation.ps1`](./interaction/focus-navigation.ps1) - Tab/Shift+Tab cycling via `PsterminalUiFocusManager`
- [`application-state.ps1`](./interaction/application-state.ps1) - Clean Model-Update-View state loop
- [`event-handling.ps1`](./interaction/event-handling.ps1) - Event routing and timestamp diagnostics
- [`form-validation.ps1`](./interaction/form-validation.ps1) - Multi-input form validation and secret masking
- [`interactive-menu.ps1`](./interaction/interactive-menu.ps1) - Menu actions updating application panels & toasts

### 5. Styling (`examples/styling/`)

- [`custom-themes.ps1`](./styling/custom-themes.ps1) - Registering and applying semantic themes
- [`theme-switching.ps1`](./styling/theme-switching.ps1) - Runtime hot-swapping across theme presets
- [`foreground-background-colors.ps1`](./styling/foreground-background-colors.ps1) - Color depth inspection & Fg/Bg pairing
- [`text-modifiers.ps1`](./styling/text-modifiers.ps1) - Additive and subtractive `Style.Patch` rules
- [`custom-borders.ps1`](./styling/custom-borders.ps1) - Partial border edges, dashed styles, and drop shadows

### 6. Advanced (`examples/advanced/`)

- [`custom-widget.ps1`](./advanced/custom-widget.ps1) - Implementing custom widgets via the `Render($area, $buffer)` contract
- [`custom-layout.ps1`](./advanced/custom-layout.ps1) - Multi-stage golden-ratio layout split helper
- [`custom-rendering.ps1`](./advanced/custom-rendering.ps1) - Direct buffer cell styling inside frames
- [`terminal-resize.ps1`](./advanced/terminal-resize.ps1) - Live `PsterminalUiResizeEvent` tracking
- [`unicode-and-wide-characters.ps1`](./advanced/unicode-and-wide-characters.ps1) - Wide CJK/emoji & combining diacritic display widths
- [`large-data-table.ps1`](./advanced/large-data-table.ps1) - Differential rendering performance over 500 table rows
- [`multiple-panels.ps1`](./advanced/multiple-panels.ps1) - Focus-aware active border styling across a 2x2 grid
- [`application-lifecycle.ps1`](./advanced/application-lifecycle.ps1) - `Inline` viewport mode, `OnStart`, and `OnStop` hooks
- [`error-handling-and-cleanup.ps1`](./advanced/error-handling-and-cleanup.ps1) - Safe recovery and guaranteed terminal restoration

### 7. Complete Sample Applications (`examples/applications/`)

- [`system-dashboard.ps1`](./applications/system-dashboard.ps1) - Live PowerShell process memory & capability telemetry (plus clearly labeled synthetic throughput history)
- [`task-manager.ps1`](./applications/task-manager.ps1) - Interactive task creation, completion toggling, and deletion
- [`file-browser.ps1`](./applications/file-browser.ps1) - Real local filesystem browser with file metadata and safe text snippet preview
- [`process-monitor.ps1`](./applications/process-monitor.ps1) - Live OS process monitor (`Get-Process`) with memory sorting and refresh
- [`interactive-calculator.ps1`](./applications/interactive-calculator.ps1) - Grid button calculator with keyboard & mouse support and expression validation
- [`developer-dashboard.ps1`](./applications/developer-dashboard.ps1) - Tabbed workspace overview combining live repo file/test counts with simulated CI indicators
- [`form-builder.ps1`](./applications/form-builder.ps1) - Interactive form producing a live JSON manifest preview
- [`terminal-notes.ps1`](./applications/terminal-notes.ps1) - Split-pane multi-note scratchpad with line-numbered `TextArea`

## Platform Notes

- All examples execute deterministically across Windows, Linux, and macOS via `PsterminalUiTestBackend`.
- Interactive mouse examples (`button.ps1`, `checkbox.ps1`, `mouse-input.ps1`, `interactive-calculator.ps1`) require an SGR mouse-capable terminal emulator when run interactively.

## Contributing a New Example

Place new examples in the appropriate category folder, accept optional `-Backend` and `-MaxFrames` parameters so CI can smoke-test the script cleanly, verify with `Invoke-ScriptAnalyzer`, and update this `README.md`.
