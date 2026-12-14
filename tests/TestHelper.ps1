# Shared Pester test bootstrapper for PSTUI
$script:PSTUITestRepoRoot = Split-Path -Path $PSScriptRoot -Parent
$script:PSTUIManifestPath = Join-Path -Path $script:PSTUITestRepoRoot -ChildPath 'PSTUI.psd1'

if (-not (Get-Module -Name 'PSTUI')) {
    Import-Module -Name $script:PSTUIManifestPath -Force -ErrorAction Stop
}
