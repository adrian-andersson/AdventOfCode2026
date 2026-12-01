function Get-A26ItemByFrequency
{
    <#
        .SYNOPSIS
            Gets the items that appear most often, or least often, in a list.

        .DESCRIPTION
            Counts how often each distinct item appears, and returns the most common ones with their counts,
            most common first. With -Least, returns the least common ones instead, least common first.

            Items with the same count are ordered by value, so the result is always the same for the same input.
            Warns when an item left out has the same count as the last one returned, as the puzzle may expect a
            different tie-break.

        .EXAMPLE
            Get-A26ItemByFrequency -InputObject 1,2,2,3,3,3 -Top 2

            #### DESCRIPTION
            Gets the two most common numbers.

            #### OUTPUT
            Value Count
            ----- -----
                3     3
                2     2

        .EXAMPLE
            Get-A26ItemByFrequency -InputObject 1,2,2,3,3,3 -Top 2 -Least

            #### DESCRIPTION
            Gets the two least common numbers.

            #### OUTPUT
            Value Count
            ----- -----
                1     1
                2     2

        .NOTES
            Author: Adrian Andersson
    #>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    PARAM(
        #The items to count
        [Parameter(Mandatory)]
        [object[]]$InputObject,
        #How many items to return
        [Parameter()]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Top = 1,
        #Return the least common items, rather than the most common
        [Parameter()]
        [switch]$Least
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
        #Return the sent variables when running debug
        Write-Debug "BoundParams: $($MyInvocation.BoundParameters|Out-String)"
    }
    process{
        #A dictionary rather than Group-Object, which gets slow on large puzzle inputs
        $counts = [System.Collections.Generic.Dictionary[object, int]]::new()
        foreach($item in $InputObject)
        {
            $existing = 0
            $null = $counts.TryGetValue($item, [ref]$existing)
            $counts[$item] = $existing + 1
        }
        write-verbose "Counted $($InputObject.Count) items, $($counts.Count) distinct"

        $sorted = @($counts.GetEnumerator() | Sort-Object -Property @{Expression = 'Value'; Descending = !$Least}, @{Expression = 'Key'; Ascending = $true})

        if($sorted.Count -gt $Top -and $sorted[$Top - 1].Value -eq $sorted[$Top].Value)
        {
            Write-Warning "Tie for place $($Top): $($sorted[$Top - 1].Key) and $($sorted[$Top].Key) both appear $($sorted[$Top].Value) times. Returning the lower value"
        }

        foreach($entry in ($sorted | Select-Object -First $Top))
        {
            [PSCustomObject]@{
                Value = $entry.Key
                Count = $entry.Value
            }
        }
    }
}
