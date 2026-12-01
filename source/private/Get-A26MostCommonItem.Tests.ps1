[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    #Walk up from this test to the project root, so it runs the same from any working directory
    $projectRoot = $PSScriptRoot
    while(!(Test-Path (Join-Path -Path $projectRoot -ChildPath 'moduleForgeConfig.xml'))){ $projectRoot = Split-Path -Path $projectRoot -Parent; if(!$projectRoot){ throw 'Unable to find moduleForgeConfig.xml above this test' } }

    #Load this file's function
    $functionName = 'Get-A26MostCommonItem'
    . ($PSCommandPath -replace '\.tests\.ps1$','.ps1')
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Get-A26MostCommonItem' {
    BeforeAll {
        $result = Get-A26MostCommonItem -InputObject 1,2,2,3,3,3,4 -Top 2
    }

    It 'Should return the requested number of items' {
        @($result).Count | Should -Be 2
    }

    It 'Should return the most common first, with counts' {
        $result[0].Value | Should -Be 3
        $result[0].Count | Should -Be 3
        $result[1].Value | Should -Be 2
        $result[1].Count | Should -Be 2
    }

    It 'Should default to the single most common item' {
        (Get-A26MostCommonItem -InputObject 'a','b','b').Value | Should -Be 'b'
    }

    It 'Should return everything when asked for more items than there are' {
        @(Get-A26MostCommonItem -InputObject 1,2 -Top 5).Count | Should -Be 2
    }

    Context 'Ties' {
        It 'Should break a tie by the lower value, and warn' {
            $tied = Get-A26MostCommonItem -InputObject 9,9,5,5,1 -Top 1 -WarningVariable tieWarning -WarningAction SilentlyContinue
            $tied.Value | Should -Be 5
            $tieWarning | Should -Not -BeNullOrEmpty
        }

        It 'Should not warn when the tie is inside the items returned' {
            $null = Get-A26MostCommonItem -InputObject 9,9,5,5,1 -Top 2 -WarningVariable tieWarning -WarningAction SilentlyContinue
            $tieWarning | Should -BeNullOrEmpty
        }
    }
}
