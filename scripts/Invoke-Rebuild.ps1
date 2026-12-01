<#
    .SYNOPSIS
        Rebuilds the module locally and imports the fresh copy.

    .DESCRIPTION
        Removes any loaded copy of AdventOfCode2026, builds source/ into build/, and imports the result, so the
        session runs exactly what's in source/.

        Local builds are always version 0.0.0, with the puzzle day as the prerelease tag: 0.0.0-prev001 on day 1,
        0.0.0-prev002 on day 2. The day is the highest Resolve-A26Day{X} function in source/functions, so it moves
        on when the next day's function is added. Use -Day to choose it yourself.

        Runs the same from any folder: it finds the project root by walking up to moduleForgeConfig.xml.

    .EXAMPLE
        ./scripts/Invoke-Rebuild.ps1

        Builds and imports 0.0.0-prev001 while Resolve-A26Day1 is the newest day.

    .EXAMPLE
        ./scripts/Invoke-Rebuild.ps1 -Day 2

        Builds and imports 0.0.0-prev002, whatever days are in source/functions.

    .NOTES
        Author: Adrian Andersson
#>
[CmdletBinding()]
PARAM(
    #The puzzle day for the prerelease tag. Defaults to the newest Resolve-A26Day{X} in source/functions
    [Parameter()]
    [ValidateRange(1, 25)]
    [int]$Day
)

#Walk up to the project root, so it runs the same from any working directory
$projectRoot = $PSScriptRoot
while(!(Test-Path (Join-Path -Path $projectRoot -ChildPath 'moduleForgeConfig.xml'))){ $projectRoot = Split-Path -Path $projectRoot -Parent; if(!$projectRoot){ throw 'Unable to find moduleForgeConfig.xml above this script' } }

if(!$Day)
{
    $functionsPath = Join-Path -Path $projectRoot -ChildPath 'source' -AdditionalChildPath 'functions'
    $days = Get-ChildItem -Path $functionsPath -Filter 'Resolve-A26Day*.ps1' -File -Recurse |
        Where-Object { $_.Name -match '^Resolve-A26Day(\d+)\.ps1$' } |
        ForEach-Object { [int]$Matches[1] }
    if(!$days)
    {
        throw "No Resolve-A26Day{X}.ps1 found under $functionsPath. Use -Day to choose the day"
    }
    $Day = ($days | Measure-Object -Maximum).Maximum
    Write-Verbose "Newest day in source: $Day"
}

$version = [semver]::new(0, 0, 0, ('prev{0:D3}' -f $Day))
Write-Verbose "Building $version"

#An old copy left loaded would hide the new build's changes
Remove-Module -Name AdventOfCode2026 -ErrorAction SilentlyContinue

#Build-MFProject reads moduleForgeConfig.xml from the current folder
Push-Location -Path $projectRoot
try
{
    Build-MFProject -Version $version
}
finally
{
    Pop-Location
}

Import-Module (Join-Path -Path $projectRoot -ChildPath 'build' -AdditionalChildPath 'AdventOfCode2026', 'AdventOfCode2026.psd1') -Force -Global
