[CmdletBinding()]
param([hashtable]$ToolPaths=@{})
$ErrorActionPreference='Stop'
if($env:OS -ne 'Windows_NT'){throw 'Windows only; no check executed.'}
. (Join-Path $PSScriptRoot 'SCRIPTS\Inventory.ps1')
$r=Get-SIResources
$r | ConvertTo-Json -Depth 5
if($r.FreeRAMBytes -lt 1.5GB){Write-Warning 'Below proposed 1.5 GiB available RAM; no heavy tasks.'}
Get-SIToolInventory -ToolPaths $ToolPaths | Format-Table Id,Priority,State,FileVersion,Path,Origin,Runtime -Wrap -AutoSize
$registry=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'TOOLKIT_REGISTRY.json') -Raw -Encoding UTF8 | ConvertFrom-Json
foreach($skill in $registry.skills){
    $src=Join-Path $PSScriptRoot $skill.source
    $dest=Join-Path $PSScriptRoot ('.agents\skills\'+$skill.name+'\SKILL.md')
    $state='MISSING_SOURCE'
    if(Test-Path -LiteralPath $src -PathType Leaf){$state='AVAILABLE_INACTIVE'}
    if(Test-Path -LiteralPath $dest -PathType Leaf){
      $state='PRESENT_NOT_VERIFIED'
      if((Test-Path -LiteralPath $src -PathType Leaf) -and ((Get-FileHash -LiteralPath $src).Hash -eq (Get-FileHash -LiteralPath $dest).Hash)){$state='STAGED_HASH_MATCH'}
    }
    Write-Host "$($skill.name): $state"
}
Write-Host 'Live Antigravity discovery, GPU rendering, Android export and physical device: NOT_TESTED.'
Write-Host 'Read-only; no tools launched, settings changed or game files modified.'
