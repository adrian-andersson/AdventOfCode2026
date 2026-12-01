[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    #Walk up from this test to the project root, so it runs the same from any working directory
    $projectRoot = $PSScriptRoot
    while(!(Test-Path (Join-Path -Path $projectRoot -ChildPath 'moduleForgeConfig.xml'))){ $projectRoot = Split-Path -Path $projectRoot -Parent; if(!$projectRoot){ throw 'Unable to find moduleForgeConfig.xml above this test' } }

    #Load this file's function
    $functionName = 'Get-A26ItemByFrequency'
    . ($PSCommandPath -replace '\.tests\.ps1$','.ps1')
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Get-A26ItemByFrequency' {
    BeforeAll {
        $result = Get-A26ItemByFrequency -InputObject 1,2,2,3,3,3,4 -Top 2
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
        (Get-A26ItemByFrequency -InputObject 'a','b','b').Value | Should -Be 'b'
    }

    It 'Should return everything when asked for more items than there are' {
        @(Get-A26ItemByFrequency -InputObject 1,2 -Top 5).Count | Should -Be 2
    }

    Context 'Least common' {
        It 'Should return the least common first, with counts' {
            $least = Get-A26ItemByFrequency -InputObject 1,2,2,3,3,3,4 -Top 3 -Least -WarningAction SilentlyContinue
            $least.Value | Should -Be @(1, 4, 2)
            #ForEach-Object, as $least.Count would be the array's length, not each item's Count
            $least | ForEach-Object Count | Should -Be @(1, 1, 2)
        }

        It 'Should break a tie by the lower value, and warn' {
            $tied = Get-A26ItemByFrequency -InputObject 9,5,1,1 -Top 1 -Least -WarningVariable tieWarning -WarningAction SilentlyContinue
            $tied.Value | Should -Be 5
            $tieWarning | Should -Not -BeNullOrEmpty
        }
    }

    Context 'Ties' {
        It 'Should break a tie by the lower value, and warn' {
            $tied = Get-A26ItemByFrequency -InputObject 9,9,5,5,1 -Top 1 -WarningVariable tieWarning -WarningAction SilentlyContinue
            $tied.Value | Should -Be 5
            $tieWarning | Should -Not -BeNullOrEmpty
        }

        It 'Should not warn when the tie is inside the items returned' {
            $null = Get-A26ItemByFrequency -InputObject 9,9,5,5,1 -Top 2 -WarningVariable tieWarning -WarningAction SilentlyContinue
            $tieWarning | Should -BeNullOrEmpty
        }
    }
}
