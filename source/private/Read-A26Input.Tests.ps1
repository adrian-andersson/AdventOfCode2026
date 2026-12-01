[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    #Walk up from this test to the project root, so it runs the same from any working directory
    $projectRoot = $PSScriptRoot
    while(!(Test-Path (Join-Path -Path $projectRoot -ChildPath 'moduleForgeConfig.xml'))){ $projectRoot = Split-Path -Path $projectRoot -Parent; if(!$projectRoot){ throw 'Unable to find moduleForgeConfig.xml above this test' } }

    #Load this file's function
    $functionName = 'Read-A26Input'
    . ($PSCommandPath -replace '\.tests\.ps1$','.ps1')
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Read-A26Input' {
    BeforeAll {
        $inputPath = Join-Path $TestDrive 'input.txt'
        "57`n  55 `n`n76`n" | Set-Content -Path $inputPath -NoNewline
        $result = Read-A26Input -Path $inputPath
    }

    It 'Should return one line per non-blank line' {
        @($result).Count | Should -Be 3
    }

    It 'Should trim whitespace from each line' {
        $result | Should -Be @('57', '55', '76')
    }

    It 'Should read Windows line endings the same way' {
        $crlfPath = Join-Path $TestDrive 'crlf.txt'
        "57`r`n55`r`n" | Set-Content -Path $crlfPath -NoNewline
        Read-A26Input -Path $crlfPath | Should -Be @('57', '55')
    }

    It 'Should throw when the file does not exist' {
        { Read-A26Input -Path (Join-Path $TestDrive 'missing.txt') } | Should -Throw '*not found*'
    }
}
