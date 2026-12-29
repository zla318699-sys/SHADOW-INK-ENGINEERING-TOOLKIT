[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='High')]
param([switch]$Apply,[string]$PackageId,[string]$ArchivePath,[string]$ExpectedSha256,[string[]]$SkillNames=@(),[hashtable]$ToolPaths=@{})
$ErrorActionPreference='Stop'
if($env:OS -ne 'Windows_NT'){throw 'Windows only; no changes performed.'}
. (Join-Path $PSScriptRoot 'SCRIPTS\Inventory.ps1')
$r=Get-SIResources
$inventory=@(Get-SIToolInventory -ToolPaths $ToolPaths)
$inventory | Format-Table Id,Priority,State,Path,Runtime -Wrap -AutoSize
$registry=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'TOOLKIT_REGISTRY.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if(!$Apply){
    Write-Host 'AUDIT ONLY: no download, installation, activation or writes.'
    $registry.tools | Select-Object id,priority,source,review,portable | Format-Table -Wrap
    return
}
if(!$PackageId -and !$SkillNames.Count){throw 'Apply requires PackageId or SkillNames.'}
if($PackageId -and $SkillNames.Count){throw 'Select ONE package or selected skills per run.'}
$root=Assert-SIIsolatedRoot
if($PackageId){
    $tool=@($registry.tools | Where-Object {$_.id -ceq $PackageId})
    if($tool.Count -ne 1){throw 'Unknown package ID.'};$tool=$tool[0]
    if(@($inventory | Where-Object {$_.Id -eq $PackageId -and $_.State -eq 'DETECTED'}).Count){Write-Host 'SKIPPED existing tool. Verify version manually.';return}
    if($r.FreeRAMBytes -lt 1.5GB){throw 'Available RAM below proposed gate.'}
    if(!$tool.portable){throw "Manual review required: $($tool.source)"}
    if(!$ArchivePath -or !(Test-Path -LiteralPath $ArchivePath -PathType Leaf)){throw 'Supply an approved local official ZIP.'}
    if($ExpectedSha256 -notmatch '^[A-Fa-f0-9]{64}$'){throw 'Supply independently sourced official SHA256 (64 hex).'}
    $archive=Get-Item -LiteralPath $ArchivePath
    if($archive.Extension -ine '.zip'){throw 'ZIP only.'}
    if((Get-FileHash -LiteralPath $archive.FullName -Algorithm SHA256).Hash -ine $ExpectedSha256){throw 'Checksum mismatch.'}
    $dest=Join-Path $root ('tools\'+$PackageId)
    Assert-SINoReparse -Path $dest
    if(Test-Path -LiteralPath $dest){throw 'Destination exists: refusing overwrite.'}
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip=[IO.Compression.ZipFile]::OpenRead($archive.FullName)
    try{
      if($zip.Entries.Count -gt 20000){throw 'ZIP has too many entries.'}
      $total=[int64]0
      $base=[IO.Path]::GetFullPath($dest).TrimEnd('\')+'\'
      $seen=New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
      foreach($entry in $zip.Entries){
        $name=$entry.FullName.Replace('/','\')
        if(!$name -or [IO.Path]::IsPathRooted($name) -or $name.Contains(':')){throw 'Unsafe ZIP path.'}
        foreach($part in $name.TrimEnd('\').Split('\')){
          if(!$part -or $part -in @('.','..') -or $part.EndsWith('.') -or $part.EndsWith(' ') -or $part -match '^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)' -or $part.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0){throw "Unsafe ZIP component: $part"}
        }
        $target=[IO.Path]::GetFullPath((Join-Path $dest $name))
        if(!$target.StartsWith($base,[StringComparison]::OrdinalIgnoreCase)){throw 'ZIP traversal rejected.'}
        if(!$seen.Add($target.TrimEnd('\'))){throw 'Duplicate ZIP entry.'}
        if(((($entry.ExternalAttributes -shr 16) -band 0xF000) -eq 0xA000) -or ($entry.ExternalAttributes -band 0x400)){throw 'ZIP link/reparse entry.'}
        $total+=$entry.Length;if($total -gt 8GB){throw 'Uncompressed ZIP exceeds cap.'}
      }
      $drive=Get-PSDrive -Name ([IO.Path]::GetPathRoot($dest).Substring(0,1)) -ErrorAction Stop
      if($drive.Free -lt ($total+1GB)){throw 'Insufficient free disk (1 GiB reserve).'}
      Write-Host "Source: $($tool.source) ; destination: $dest"
      if(!$PSCmdlet.ShouldProcess($dest,"Extract verified local $PackageId ZIP; no execution")){return}
      if((Read-Host 'Type YES to confirm approved source, license and extraction') -cne 'YES'){Write-Host 'Canceled';return}
      Assert-SINoReparse -Path $dest
      if(Test-Path -LiteralPath $dest){throw 'Destination changed.'}
      $parent=Split-Path -Parent $dest
      New-Item -ItemType Directory -Path $parent -Force | Out-Null
      $staging=Join-Path $parent ('.staging-'+[guid]::NewGuid().ToString('N'))
      New-Item -ItemType Directory -Path $staging | Out-Null
      try{
        [IO.Compression.ZipFileExtensions]::ExtractToDirectory($zip,$staging)
        if(Test-Path -LiteralPath $dest){throw 'Destination changed.'}
        [IO.Directory]::Move($staging,$dest)
      }catch{Write-Warning "Extraction failed; inspect isolated staging manually: $staging";throw}
      Write-Host 'STAGED; no tool execution. Verify path/version manually.'
    }finally{$zip.Dispose()}
}else{
    $plans=@()
    foreach($name in ($SkillNames | Select-Object -Unique)){
      if($name -cnotmatch '^si-[a-z0-9-]+$'){throw 'Invalid skill name.'}
      $skill=@($registry.skills | Where-Object {$_.name -ceq $name})
      if($skill.Count -ne 1){throw "Not allowlisted: $name"}
      $source=Join-Path $root $skill[0].source
      $dest=Join-Path $root ('.agents\skills\'+$name+'\SKILL.md')
      Assert-SINoReparse -Path $source;Assert-SINoReparse -Path $dest
      if(!(Test-Path -LiteralPath $source -PathType Leaf)){throw "Missing source: $source"}
      if(Test-Path -LiteralPath $dest){
        if((Get-FileHash -LiteralPath $source).Hash -eq (Get-FileHash -LiteralPath $dest).Hash){Write-Host "SKIPPED exact existing: $name";continue}
        throw "Refusing overwrite: $dest"
      }
      $plans+=@{Name=$name;Source=$source;Dest=$dest}
    }
    if(!$plans.Count){return}
    if(!$PSCmdlet.ShouldProcess($root,"Stage selected text skills: $($plans.Name -join ', ')")){return}
    if((Read-Host 'Type YES to confirm toolkit-only staging') -cne 'YES'){Write-Host 'Canceled';return}
    foreach($plan in $plans){
      Assert-SINoReparse -Path $plan.Dest
      New-Item -ItemType Directory -Path (Split-Path -Parent $plan.Dest) -Force | Out-Null
      [IO.File]::Copy($plan.Source,$plan.Dest,$false)
      Write-Host "STAGED $($plan.Name); live discovery NOT_TESTED."
    }
}
