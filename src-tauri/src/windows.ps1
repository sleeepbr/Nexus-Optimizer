$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
[Console]::InputEncoding=[Text.UTF8Encoding]::new($false)
$q=[Console]::ReadLine() | ConvertFrom-Json
$power="$env:SystemRoot\System32\powercfg.exe"
function row($id,$label,$before,$after,$undo=$true) {
  [pscustomobject]@{id=$id;label=$label;before="$before";after="$after";undo=$undo}
}
function guidOf($s) { [regex]::Match("$s",'[a-fA-F0-9-]{36}').Value }
$settings=@{
 game=@('HKCU:\Software\Microsoft\GameBar','AutoGameModeEnabled')
 visual=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize','EnableTransparency')
 background=@('HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications','GlobalUserDisabled')
}
$optional=@('Microsoft.MicrosoftSolitaireCollection','Microsoft.BingWeather','Microsoft.ZuneMusic','Microsoft.ZuneVideo')
$approved='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
function inventory {
 switch($q.page){
 'protection' {
   if(Test-Path -LiteralPath "$env:SystemRoot\System32\SystemPropertiesProtection.exe"){
     row 'protection' 'SystemPropertiesProtection.exe' 'closed' 'open' $false
   }
 }
 'gpu' {
   $gpu=Get-CimInstance Win32_VideoController | Select-Object -First 1
   $usage=$null
   $mem=$null
   try {
     $engines=Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine
     $usage=($engines | Group-Object { $_.Name -replace '^pid_\d+_', '' } | ForEach-Object {($_.Group | Measure-Object UtilizationPercentage -Sum).Sum} | Measure-Object -Maximum).Maximum
     $mem=(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUAdapterMemory | Measure-Object DedicatedUsage -Sum).Sum
   } catch {}
   [pscustomobject]@{name=$gpu.Name;driver=$gpu.DriverVersion;usage=$usage;memory=$mem}
 }
 'gaming' {
   $active=guidOf (& $power /getactivescheme)
   if($active){
     foreach($line in (& $power /list)){
       $g=guidOf $line
       if($g){row "power:$g" ($line.TrimEnd([char[]]' *').Trim()) $active $g}
     }
   }
 }
 'windows' {
   $bad=@(Get-CimInstance Win32_Service -Filter "StartMode='Auto' AND State='Stopped'")
   row 'services' ($bad.Name -join ', ') $bad.Count '' $false
 }
 'apps' {
   foreach($a in Get-AppxPackage){
     $action=''
     if($a.Name -in $optional -and !$a.NonRemovable -and !$a.IsFramework -and $a.PublisherId -eq '8wekyb3d8bbwe'){$action='remove'}
     row "app:$($a.PackageFullName)" $a.Name $a.PackageFullName $action $false
   }
 }
 'startup' {
   $run=Get-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue
   $key=Get-Item $approved -ErrorAction SilentlyContinue
   if($run){foreach($n in $run.GetValueNames()){
     if(!$n){continue}
     $cmd=$run.GetValue($n)
     $exe=[regex]::Match($cmd,'(?i)^"?(.+?\.exe)(?:"|\s|$)').Groups[1].Value
     $vendor=''
     if($exe -match '^[a-zA-Z]:\\'){ $vendor=(Get-Item -LiteralPath $exe -ErrorAction SilentlyContinue).VersionInfo.CompanyName }
     $old='unset'
     if($key -and $null -ne $key.GetValue($n)){
       $data=$key.GetValue($n)
       if($data -isnot [byte[]] -or $data.Length -ne 12 -or $data[0] -notin 2,3 -or $data[1] -ne 0){continue}
       $old=[Convert]::ToBase64String($data)
     }
     $new=if($old -like 'Aw*'){'AgAAAAAAAAAAAAAA'}else{'AwAAAAAAAAAAAAAA'}
     row "start:$n" "$n | $vendor | $exe" $old $new
   }}
 }
 }
 foreach($id in $settings.Keys){
   if(($q.page -eq 'gaming' -and $id -eq 'game') -or ($q.page -eq 'windows' -and $id -ne 'game')){
     $path,$name=$settings[$id]
     $k=Get-Item $path -ErrorAction SilentlyContinue
     $v='unset'
     if($k -and $null -ne $k.GetValue($name)){
       if($k.GetValueKind($name) -ne 'DWord'){continue}
       $v=$k.GetValue($name)
     }
     $next=if($v -eq '1'){'0'}elseif($id -eq 'visual' -and $v -eq 'unset'){'0'}else{'1'}
     row $id "$path\$name" $v $next
   }
 }
}
$rows=@(inventory)
if($null -eq $q.change){ConvertTo-Json -InputObject $rows -Compress; exit 0}
$c=$q.change
$r=@($rows | Where-Object id -CEQ $c.id)
if($r.Count -ne 1 -or $r[0].before -cne $c.before -or $r[0].label -cne $c.label){throw 'State changed'}
$id=$c.id
$v=$c.after
if($id -eq 'protection' -and $v -eq 'open'){
 Start-Process -FilePath "$env:SystemRoot\System32\SystemPropertiesProtection.exe"
 exit 0
}elseif($id -like 'power:*'){
 if($v -notmatch '^[a-fA-F0-9-]{36}$'){throw 'Invalid profile'}
 & $power /setactive $v
 if($LASTEXITCODE -ne 0){throw 'powercfg failed'}
}elseif($id -like 'app:*' -and $r[0].after -eq 'remove' -and $v -eq 'remove'){
 Remove-AppxPackage -Package $c.before
}elseif($settings.ContainsKey($id) -or $id -like 'start:*'){
 if($id -like 'start:*'){
   $path=$approved; $name=$id.Substring(6); $kind='Binary'
   if($v -ne 'unset'){$v=[Convert]::FromBase64String($v); if($v.Length -ne 12){throw 'Invalid binary'}}
 }else{
   $path,$name=$settings[$id]; $kind='DWord'
   if($v -ne 'unset'){$v=[int]$v}
 }
 $k=[Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($path.Substring(6))
 try {
   if($c.after -eq 'unset'){$k.DeleteValue($name)}else{$k.SetValue($name,$v,[Microsoft.Win32.RegistryValueKind]$kind)}
 }finally{$k.Close()}
}else{throw 'Denied'}
$check=@(inventory | Where-Object id -CEQ $id)
if($v -is [string] -and $v -eq 'remove'){if($check.Count){throw 'Still installed'}}
elseif($check.Count -ne 1 -or $check[0].before -cne $c.after){throw 'Verification failed'}
