function Resolve-A26Day1
{
    <#
        .SYNOPSIS
            Solves Advent of Code 2026, day 1: Dusty Shed.

        .DESCRIPTION
            Part 1: the input is a list of container IDs, one per line. Finds the three IDs that appear most often,
            and returns them multiplied together.

            Reads the input from a file with -Path, or from the pipeline, one ID per line.

        .EXAMPLE
            Resolve-A26Day1 -Path ./inputs/1.txt

            #### DESCRIPTION
            Solves part 1 for the input in ./inputs/1.txt.

            #### OUTPUT
            186276

        .EXAMPLE
            Get-Content ./inputs/1.txt | Resolve-A26Day1 -Verbose

            #### DESCRIPTION
            Solves part 1 for input sent down the pipeline, and shows the three most common IDs on the verbose stream.

            #### OUTPUT
            186276

        .NOTES
            Author: Adrian Andersson
    #>

    [CmdletBinding(DefaultParameterSetName = 'Path')]
    [OutputType([System.Numerics.BigInteger])]
    PARAM(
        #The puzzle input file
        [Parameter(Mandatory, ParameterSetName = 'Path', Position = 0)]
        [string]$Path,
        #The puzzle input, one ID per line
        [Parameter(Mandatory, ParameterSetName = 'InputObject', ValueFromPipeline)]
        [AllowEmptyString()]
        [string[]]$InputObject,
        #Which part of the puzzle to solve. Part 2 unlocks once part 1 is solved
        [Parameter()]
        [ValidateSet(1)]
        [int]$Part = 1
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
        #Return the sent variables when running debug
        Write-Debug "BoundParams: $($MyInvocation.BoundParameters|Out-String)"
        $lines = [System.Collections.Generic.List[string]]::new()
    }
    process{
        if($PSCmdlet.ParameterSetName -eq 'Path')
        {
            foreach($line in (Read-A26Input -Path $Path))
            {
                $lines.Add($line)
            }
        }
        else
        {
            foreach($line in $InputObject)
            {
                if($line -and $line.Trim())
                {
                    $lines.Add($line.Trim())
                }
            }
        }
    }
    end{
        if($lines.Count -lt 3)
        {
            throw "Need at least 3 IDs, got $($lines.Count)"
        }

        write-verbose "Parsing $($lines.Count) IDs"
        $ids = [System.Collections.Generic.List[long]]::new($lines.Count)
        foreach($line in $lines)
        {
            $id = 0L
            if(![long]::TryParse($line, [ref]$id))
            {
                throw "Not a valid ID: '$line'"
            }
            $ids.Add($id)
        }

        $mostCommon = Get-A26MostCommonItem -InputObject $ids.ToArray() -Top 3
        write-verbose "Most common IDs: $(($mostCommon | ForEach-Object { "$($_.Value) (x$($_.Count))" }) -join ', ')"

        #BigInteger, as multiplying longs past [long]::MaxValue quietly turns into an imprecise double
        $product = [System.Numerics.BigInteger]::One
        foreach($entry in $mostCommon)
        {
            $product = $product * [System.Numerics.BigInteger]$entry.Value
        }
        $product
    }
}
