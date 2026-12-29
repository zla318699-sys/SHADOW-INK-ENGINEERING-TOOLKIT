# Windows PowerShell 5.1+; read-only functions.
$script:SIToolkitRoot = Split-Path -Parent $PSScriptRoot
function Get-SIToolkitRoot { return $script:SIToolkitRoot }
function Get-SIResources {
    $os=Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    [pscustomobject]@{
      Windows=$os.Caption; TotalRAMGiB=[math]::Round($os.TotalVisibleMemorySize/1MB,2)
      FreeRAMGiB=[math]::Round($os.FreePhysicalMemory/1MB,2); FreeRAMBytes=[int64]$os.FreePhysicalMemory*1024
      CPU=@(Get-CimInstance Win32_Processor | Select-Object Name,NumberOfLogicalProcessors)
      GPU=@(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion,AdapterRAM)
      Disks=@(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID,@{n='FreeGiB';e={[math]::Round($_.FreeSpace/1GB,2)}})
    }
}
function Find-SIFile {
    param([string[]]$Roots,[string[]]$Patterns)
    foreach($r in $Roots){
      if(!$r -or !(Test-Path -LiteralPath $r -PathType Container)){continue}
      $queue=New-Object 'System.Collections.Generic.Queue[object]'
      $queue.Enqueue(@{Path=$r;Depth=0});$seen=0
      while($queue.Count -gt 0 -and $seen -lt 400){
        $entry=$queue.Dequeue();$seen++
        $item=Get-Item -LiteralPath $entry.Path -Force -ErrorAction SilentlyContinue
        if(!$item -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){continue}
        foreach($p in $Patterns){
          $hit=Get-ChildItem -LiteralPath $entry.Path -Filter $p -File -ErrorAction SilentlyContinue |
            Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } | Select-Object -First 1
          if($hit){return $hit.FullName}
        }
        if($entry.Depth -lt 3){
          Get-ChildItem -LiteralPath $entry.Path -Directory -ErrorAction SilentlyContinue | Select-Object -First 100 |
            Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
            ForEach-Object { $queue.Enqueue(@{Path=$_.FullName;Depth=$entry.Depth+1}) }
        }
      }
    }
}
function Get-SIToolInventory {
    param([hashtable]$ToolPaths=@{})
    $root=Get-SIToolkitRoot
    $registry=Get-Content -LiteralPath (Join-Path $root 'TOOLKIT_REGISTRY.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $pf=$env:ProgramFiles;$local=$env:LOCALAPPDATA
    foreach($tool in $registry.tools){
      $path=$null;$origin='';$version=$null
      if($ToolPaths.ContainsKey($tool.id)){
        if(Test-Path -LiteralPath $ToolPaths[$tool.id] -PathType Leaf){
          $candidate=Get-Item -LiteralPath $ToolPaths[$tool.id]
          if(@($tool.executables | Where-Object {$candidate.Name -like $_}).Count -gt 0){$path=$candidate.FullName;$origin='Explicit path'}
        }
        if(!$path){$origin='Explicit path invalid'}
      }else{
        foreach($pattern in $tool.executables){
          if($pattern -match '[*?]'){continue}
          $cmd=Get-Command -Name $pattern -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
          if($cmd){$path=$cmd.Source;$origin='PATH';break}
        }
        if(!$path){
          $roots=@((Join-Path $root ('tools\'+$tool.id)))
          switch($tool.id){
            'godot' {$roots+=@('D:\Tools\Godot','D:\Godot','D:\SHADOW-INK\tools\godot',"$pf\Godot","$local\Godot")}
            'git' {$roots+=@("$pf\Git\cmd",'D:\Tools\Git','D:\Git')}
            'blender' {$roots+=@("$pf\Blender Foundation",'D:\Tools\Blender')}
            'krita' {$roots+=@("$pf\Krita (x64)",'D:\Tools\Krita')}
            'inkscape' {$roots+=@("$pf\Inkscape",'D:\Tools\Inkscape')}
            'audacity' {$roots+=@("$pf\Audacity",'D:\Tools\Audacity')}
            'material-maker' {$roots+=@('D:\Tools\MaterialMaker')}
            'jdk' {$roots+=@("$pf\Eclipse Adoptium","$pf\Java",'D:\Tools\Java');if($env:JAVA_HOME){$roots+="$env:JAVA_HOME\bin"}}
            'android-sdk' {$roots+=@("$local\Android\Sdk",'D:\Android\Sdk');if($env:ANDROID_HOME){$roots+=$env:ANDROID_HOME};if($env:ANDROID_SDK_ROOT){$roots+=$env:ANDROID_SDK_ROOT}}
            'adb' {$roots+=@("$local\Android\Sdk\platform-tools",'D:\Android\Sdk\platform-tools','D:\Tools\platform-tools');if($env:ANDROID_HOME){$roots+="$env:ANDROID_HOME\platform-tools"};if($env:ANDROID_SDK_ROOT){$roots+="$env:ANDROID_SDK_ROOT\platform-tools"}}
            'antigravity' {$roots+=@("$local\Programs\Antigravity","$pf\Antigravity")}
            'node' {$roots+=@("$pf\nodejs",'D:\Tools\nodejs')}
          }
          $path=Find-SIFile -Roots $roots -Patterns $tool.executables
          if($path){$origin='Known location'}
        }
      }
      if($path){$version=(Get-Item -LiteralPath $path -ErrorAction SilentlyContinue).VersionInfo.FileVersion}
      [pscustomobject]@{Id=$tool.id;Priority=$tool.priority;State=$(if($path){'DETECTED'}else{'NOT_DETECTED'});Path=$path;FileVersion=$version;Origin=$origin;Runtime='NOT_TESTED';Source=$tool.source}
    }
}
function Assert-SINoReparse {
    param([string]$Path)
    $p=[IO.Path]::GetFullPath($Path)
    while($p){
      if(Test-Path -LiteralPath $p){
        if((Get-Item -LiteralPath $p -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Reparse point rejected: $p"}
      }
      $parent=Split-Path -Parent $p
      if(!$parent -or $parent -eq $p){break};$p=$parent
    }
}
function Assert-SIIsolatedRoot {
    $root=[IO.Path]::GetFullPath((Get-SIToolkitRoot)).TrimEnd('\')
    $game='D:\SHADOW-INK'
    if($root.Equals($game,[StringComparison]::OrdinalIgnoreCase) -or $root.StartsWith($game+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Toolkit must be OUTSIDE D:\SHADOW-INK.'}
    if(Test-Path -LiteralPath (Join-Path $root 'project.godot')){throw 'Root is a Godot project; refusing writes.'}
    Assert-SINoReparse -Path $root
    return $root
}
