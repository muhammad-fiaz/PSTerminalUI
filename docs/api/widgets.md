---
title: Widget Constructors API
description: Summary reference of all 35 exported New-PSTerminalUI* widget constructor cmdlets across all widget categories.
keywords:
  - New-PSTerminalUIBlock New-PSTerminalUIButton
  - New-PSTerminalUITable New-PSTerminalUIList
  - New-PSTerminalUIChart New-PSTerminalUIDialog
  - PSTerminalUI widget cmdlets
---

# Widget Constructors API

All widget constructors return strongly typed `PsterminalUi*` widget instances ready for `$frame.RenderWidget($widget, $area)`:

## Basic & Layout Widgets

- `New-PSTerminalUIBlock` `-Title`, `-BottomTitle`, `-Borders`, `-BorderType`, `-BorderStyle`, `-TitleStyle`, `-TitleAlignment`, `-Style`, `-Padding`, `-MergeStrategy`, `-Shadow`, `-Ascii`
- `New-PSTerminalUITextWidget` `-Text`, `-Alignment`, `-Style`
- `New-PSTerminalUIParagraph` `-Text`, `-Block`, `-Wrap`, `-NoTrim`, `-Alignment`, `-ScrollY`, `-ScrollX`, `-Style`
- `New-PSTerminalUISpacer` `-Size`, `-Style`
- `New-PSTerminalUISeparator` `-Orientation`, `-Label`, `-LabelAlignment`, `-Symbol`, `-Style`, `-LabelStyle`, `-Ascii`
- `New-PSTerminalUIClear` `-FillSymbol`, `-Style`
- `New-PSTerminalUIContainer` `-Child`, `-Block`, `-Margin`, `-Padding`, `-MaxWidth`, `-MaxHeight`, `-HorizontalAlignment`, `-VerticalAlignment`, `-Style`
- `New-PSTerminalUIPanel` `-Title`, `-Child`, `-BorderType`, `-Padding`, `-Style`, `-BorderStyle`
- `New-PSTerminalUIRow` / `New-PSTerminalUIColumn` `-Children`, `-Constraints`, `-Spacing`, `-Flex`, `-Margin`, `-Block`, `-Style`
- `New-PSTerminalUIFlex` `-Direction`, `-Children`, `-Constraints`, `-Spacing`, `-Flex`, `-Style`
- `New-PSTerminalUIGrid` `-Rows`, `-Columns`, `-RowGap`, `-ColumnGap`, `-Items`, `-Block`, `-Style`
- `New-PSTerminalUIStack` `-Children`, `-Padding`

## Interactive Widgets

- `New-PSTerminalUIButton` `-Label`, `-Id`, `-Focused`, `-Disabled`, `-OnClick`, `-Block`, `-Style`, `-FocusedStyle`
- `New-PSTerminalUIInput` `-Text`, `-State`, `-Id`, `-Placeholder`, `-MaskChar`, `-Focused`, `-Block`, `-Validator`, `-OnChange`, `-OnSubmit`, `-Style`
- `New-PSTerminalUITextArea` `-Text`, `-State`, `-Id`, `-ShowLineNumbers`, `-Focused`, `-Block`, `-OnChange`, `-Style`
- `New-PSTerminalUICheckbox` `-Label`, `-Checked`, `-Id`, `-Focused`, `-OnChange`, `-Ascii`, `-Style`
- `New-PSTerminalUIRadio` `-Options`, `-SelectedIndex`, `-Orientation`, `-Id`, `-Focused`, `-Block`, `-OnChange`, `-Ascii`, `-Style`
- `New-PSTerminalUISelect` `-Options`, `-SelectedIndex`, `-Id`, `-Focused`, `-OnChange`, `-Style`
- `New-PSTerminalUIDropdown` `-Options`, `-State`, `-Placeholder`, `-Id`, `-Focused`, `-MaxMenuHeight`, `-OnChange`, `-Style`
- `New-PSTerminalUIList` `-Items`, `-State`, `-Id`, `-Block`, `-HighlightStyle`, `-HighlightSymbol`, `-Direction`, `-Focused`, `-OnSelect`, `-Style`
- `New-PSTerminalUITable` `-Rows`, `-Header`, `-Footer`, `-Widths`, `-ColumnSpacing`, `-State`, `-Id`, `-Block`, `-RowHighlightStyle`, `-HighlightSymbol`, `-Focused`, `-OnSelect`, `-Style`
- `New-PSTerminalUITabs` `-Titles`, `-SelectedIndex`, `-Divider`, `-Id`, `-Block`, `-HighlightStyle`, `-Focused`, `-OnChange`, `-Style`
- `New-PSTerminalUIMenu` `-Items`, `-Orientation`, `-SelectedIndex`, `-Id`, `-Block`, `-HighlightStyle`, `-Focused`, `-OnSelect`, `-Style`

## Display, Overlay & Navigation Widgets

- `New-PSTerminalUIProgressBar` `-Percent`, `-Ratio`, `-Label`, `-HidePercentage`, `-Ascii`, `-BarStyle`, `-TrackStyle`, `-Style`
- `New-PSTerminalUIGauge` `-Percent`, `-Ratio`, `-Label`, `-UseUnicode`, `-Block`, `-GaugeStyle`, `-Style`
- `New-PSTerminalUISparkline` `-Data`, `-Max`, `-RightToLeft`, `-Ascii`, `-Block`, `-Style`
- `New-PSTerminalUIBarChart` `-Bars`, `-Direction`, `-BarWidth`, `-BarGap`, `-Max`, `-Ascii`, `-Block`, `-BarStyle`, `-Style`
- `New-PSTerminalUIChart` `-Datasets`, `-XBounds`, `-YBounds`, `-XLabels`, `-YLabels`, `-HideLegend`, `-Ascii`, `-Block`, `-Style`
- `New-PSTerminalUISpinner` `-Label`, `-SpinnerStyle`, `-FrameIndex`, `-Ascii`, `-Style`
- `New-PSTerminalUIStatus` `-LeftText`, `-CenterText`, `-RightText`, `-Level`, `-Style`
- `New-PSTerminalUIBadge` `-Text`, `-Style`
- `New-PSTerminalUIBreadcrumb` `-Segments`, `-Separator`, `-Style`, `-ActiveStyle`
- `New-PSTerminalUIPopup` `-Title`, `-Child`, `-WidthPercent`, `-HeightPercent`, `-FixedWidth`, `-FixedHeight`, `-Style`
- `New-PSTerminalUIModal` `-Title`, `-Child`, `-WidthPercent`, `-HeightPercent`, `-NoBackdropDim`, `-Style`
- `New-PSTerminalUIDialog` `-Title`, `-Message`, `-Buttons`, `-OnResult`, `-Style`
- `New-PSTerminalUITooltip` `-Text`, `-Anchor`, `-Placement`, `-Borderless`, `-Style`
- `New-PSTerminalUINotification` `-Title`, `-Message`, `-Level`, `-DurationSeconds`, `-MaxWidth`
- `New-PSTerminalUIScrollbar` `-Orientation`, `-ContentLength`, `-Position`, `-ViewportLength`, `-State`, `-ThumbStyle`, `-TrackStyle`
- `New-PSTerminalUIViewport` `-Child`, `-ContentWidth`, `-ContentHeight`, `-State`, `-Block`, `-HideScrollbar`, `-Focused`, `-Style`
