[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    #Walk up from this test to the project root, so it runs the same from any working directory
    $projectRoot = $PSScriptRoot
    while(!(Test-Path (Join-Path -Path $projectRoot -ChildPath 'moduleForgeConfig.xml'))){ $projectRoot = Split-Path -Path $projectRoot -Parent; if(!$projectRoot){ throw 'Unable to find moduleForgeConfig.xml above this test' } }
    $sourcePath = Join-Path -Path $projectRoot -ChildPath 'source'

    #Dependencies by file name anywhere under source/, loaded in this order. Throws if one is missing or found twice
    $dependencies = & (Join-Path -Path $projectRoot -ChildPath 'scripts' -AdditionalChildPath 'Get-MFTestDependency.ps1') -SourcePath $sourcePath -Name @(
        'Read-A26Input.ps1'
        'Get-A26ItemByFrequency.ps1'
    )
    $dependencies.ForEach{ . $_ }

    #Load this file's function
    $functionName = 'Resolve-A26Day1'
    . ($PSCommandPath -replace '\.tests\.ps1$','.ps1')

    #The worked example from the puzzle
    $example = @('57','57','55','57','76','78','57','45','43','78','43','76','43','78','57','45','57','76','43','43','76')
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Resolve-A26Day1' {
    Context 'Part 1, the worked example' {
        It 'Should give 186276 from a file' {
            $inputPath = Join-Path $TestDrive 'example.txt'
            $example | Set-Content -Path $inputPath
            Resolve-A26Day1 -Path $inputPath | Should -Be 186276
        }

        It 'Should give 186276 from the pipeline' {
            $example | Resolve-A26Day1 | Should -Be 186276
        }

        It 'Should ignore blank lines and whitespace' {
            @('') + ($example | ForEach-Object { " $_ " }) + @('') | Resolve-A26Day1 | Should -Be 186276
        }
    }

    Context 'Part 2, the worked example' {
        It 'Should give 193050 from a file' {
            $inputPath = Join-Path $TestDrive 'example.txt'
            $example | Set-Content -Path $inputPath
            Resolve-A26Day1 -Path $inputPath -Part 2 | Should -Be 193050
        }

        It 'Should give 193050 from the pipeline' {
            $example | Resolve-A26Day1 -Part 2 | Should -Be 193050
        }
    }

    Context 'Large IDs' {
        It 'Should multiply past [long]::MaxValue without losing precision' {
            $big = '9999999999'
            $result = @($big, $big, '1000000007', '1000000007', '3') | Resolve-A26Day1
            #9999999999 * 1000000007 * 3, which is past [long]::MaxValue
            $result | Should -Be ([System.Numerics.BigInteger]::Parse('30000000206999999979'))
        }
    }

    Context 'Bad input' {
        It 'Should throw on a line that is not an ID' {
            { @('1','2','abc') | Resolve-A26Day1 } | Should -Throw "*Not a valid ID: 'abc'*"
        }

        It 'Should throw with fewer than three IDs' {
            { @('1','2') | Resolve-A26Day1 } | Should -Throw '*at least 3*'
        }

        It 'Should not accept a part that does not exist' {
            { $example | Resolve-A26Day1 -Part 3 } | Should -Throw
        }
    }
}
