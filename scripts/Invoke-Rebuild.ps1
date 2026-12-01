Remove-Module AdventOfCode2026
Build-MFProject -Version ([semver]::new('0.0.1-prev001'))
Import-Module .\build\AdventOfCode2026\AdventOfCode2026.psd1 -Force