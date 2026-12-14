# Shared Pester test bootstrapper for PSTerminalUI
$script:PSTerminalUITestRepoRoot = Split-Path -Path $PSScriptRoot -Parent
$script:PSTerminalUIManifestPath = Join-Path -Path $script:PSTerminalUITestRepoRoot -ChildPath 'PSTerminalUI.psd1'

if (-not (Get-Module -Name 'PSTerminalUI')) {
    Import-Module -Name $script:PSTerminalUIManifestPath -Force -ErrorAction Stop
}
