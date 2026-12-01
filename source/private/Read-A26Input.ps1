function Read-A26Input
{
    <#
        .SYNOPSIS
            Reads a puzzle input file into lines.

        .DESCRIPTION
            Returns each line of the file with surrounding whitespace removed, leaving out blank lines.
            Puzzle inputs usually end with a trailing newline, which would otherwise show up as an empty last line.

        .EXAMPLE
            Read-A26Input -Path ./input.txt

            #### DESCRIPTION
            Reads input.txt and returns its non-blank lines.

            #### OUTPUT
            57
            55
            76

        .NOTES
            Author: Adrian Andersson
    #>

    [CmdletBinding()]
    [OutputType([string])]
    PARAM(
        #The puzzle input file
        [Parameter(Mandatory)]
        [string]$Path
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
        #Return the sent variables when running debug
        Write-Debug "BoundParams: $($MyInvocation.BoundParameters|Out-String)"
    }
    process{
        if(!(Test-Path -LiteralPath $Path -PathType Leaf))
        {
            throw "Puzzle input not found: $Path"
        }
        write-verbose "Reading $Path"
        foreach($line in [System.IO.File]::ReadLines((Resolve-Path -LiteralPath $Path).ProviderPath))
        {
            $trimmed = $line.Trim()
            if($trimmed)
            {
                $trimmed
            }
        }
    }
}
