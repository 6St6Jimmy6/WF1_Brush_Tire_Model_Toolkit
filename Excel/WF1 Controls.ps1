param([ValidateSet('Controls','ImportProfiles','ImportTire','ApplyProfile')][string]$Action='Controls')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
function Notify([string]$msg){[void][Windows.Forms.MessageBox]::Show($msg,'WF1 Controls')}
function Fail($err){$msg=$err.Exception.Message+"`r`n`r`n"+$err.ScriptStackTrace;try{$msg|Set-Content -LiteralPath (Join-Path $PSScriptRoot 'WF1ImportError.txt') -Encoding UTF8}catch{};Notify $msg}
try{
 . (Join-Path $PSScriptRoot 'WF1ExcelConnection.ps1')
 $target=Join-Path $PSScriptRoot 'WF1 Tire Model.xlsm'
 $connection=Find-WF1Workbook $target $true
 if($null -eq $connection -and !(Test-Path -LiteralPath $target -PathType Leaf)){
  $pick=New-Object Windows.Forms.OpenFileDialog
  $pick.Filter='Macro-enabled Excel workbook (*.xlsm)|*.xlsm';$pick.InitialDirectory=$PSScriptRoot;$pick.CheckFileExists=$true
  try{if($pick.ShowDialog() -ne 'OK'){exit 0};$target=$pick.FileName}finally{$pick.Dispose()}
 }
 if($null -ne $connection){$target=[string]$connection.book.FullName}
 $target=(Get-Item -LiteralPath $target).FullName
 $book=$null;$excel=$null;$openedByControls=$false
 # Try the ROT and all visible native Excel windows (including other Excel instances).
 for($attempt=0;$attempt -lt 4;$attempt++){
  $connection=Find-WF1Workbook $target $true
  if($null -ne $connection){$excel=$connection.excel;$book=$connection.book;break}
  if($attempt -lt 3){Start-Sleep -Milliseconds 350}
 }
 if($null -eq $book){
  if($Action -ne 'Controls'){throw 'Open the intended WF1 workbook first, then retry the import action.'}
  # Do not open a second writable copy if another Excel process owns the file.
  $probe=$null
  try{$probe=[System.IO.File]::Open($target,[System.IO.FileMode]::Open,[System.IO.FileAccess]::ReadWrite,[System.IO.FileShare]::None)}
  catch{throw "Cannot connect to the workbook, or it is locked: $target. Save and close it in ALL Excel windows, then restart WF1 Controls.cmd normally (not as administrator). Controls will open it automatically."}
  finally{if($null -ne $probe){$probe.Dispose()}}
  $excel=New-Object -ComObject Excel.Application
  $excel.Visible=$true
  $excel.AutomationSecurity=2 # Respect Excel Trust Center settings.
  $book=$excel.Workbooks.Open($target,0,$false)
  $openedByControls=$true
 }
 if($book.ReadOnly){throw "Workbook is read-only: $target. Close other copies before using Controls."}
 $setup=$book.Worksheets.Item('Tire Setup');$library=$book.Worksheets.Item('Import Library');$startupWarning=''
 # Workbooks.Open through COM does not invoke legacy Auto_Open automatically.
 # Wait for the UDFs and dynamic arrays to finish, then start the embedded guard once.
 if($openedByControls){
  try{
   $excel.Calculation=-4105
   $excel.CalculateFull()
   $deadline=[DateTime]::UtcNow.AddSeconds(120)
   while([int]$excel.CalculationState -ne 0){if([DateTime]::UtcNow -gt $deadline){throw 'Initial calculation did not finish.'};Start-Sleep -Milliseconds 200}
   $startMacro="'"+([string]$book.Name).Replace("'","''")+"'!WF1StartChartGuard"
   $excel.Run($startMacro)|Out-Null
   $validateMacro="'"+([string]$book.Name).Replace("'","''")+"'!WF1ValidateCharts"
   $excel.Run($validateMacro)|Out-Null
  }catch{$startupWarning='Startup chart refresh incomplete: '+$_.Exception.Message+' Enable macros and use Validate charts.'}
 }
 $schema=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'WF1Schema.json') -Raw|ConvertFrom-Json
}catch{Fail $_;exit 1}
function ReadCell($sh,[string]$addr){return $sh.Range($addr).Value2}
function WriteCell($sh,[string]$addr,$v){
 if($null -eq $v){$sh.Range($addr).ClearContents()|Out-Null;return}
 if($v -is [array]){throw "Expected scalar at $($sh.Name)!$addr"}
 if($v -is [string]){$sh.Range($addr).NumberFormat='@';$sh.Range($addr).Value2=[string]$v}else{$d=[double]$v;if([double]::IsNaN($d) -or [double]::IsInfinity($d)){throw "Invalid number at $addr"};$sh.Range($addr).Value2=$d}
}
function UpdateExcel([scriptblock]$action){
 $calc=$excel.Calculation;$screen=$excel.ScreenUpdating;$events=$excel.EnableEvents
 try{
  $excel.EnableEvents=$false;$excel.ScreenUpdating=$false;$excel.Calculation=-4135
  & $action
 }finally{
  try{
   # Restoring automatic calculation normally recalculates the dirty cells.
   # In manual mode calculate explicitly; keep events suppressed during both.
   $excel.Calculation=$calc
   if($calc -eq -4135 -or [int]$excel.CalculationState -ne 0){$excel.Calculate()}
  }finally{$excel.ScreenUpdating=$screen;$excel.EnableEvents=$events}
 }
}
function ReadNumber([string]$s){$d=0.0;$sty=[Globalization.NumberStyles]::Float;if( -not [double]::TryParse($s,$sty,[Globalization.CultureInfo]::CurrentCulture,[ref]$d)){if( -not [double]::TryParse($s,$sty,[Globalization.CultureInfo]::InvariantCulture,[ref]$d)){throw "Invalid number: $s"}};if([double]::IsNaN($d) -or [double]::IsInfinity($d)){throw "Invalid number: $s"};return $d}
function ParseFile([string]$path){$node=Get-Command node.exe -ErrorAction SilentlyContinue;if(!$node){throw 'Install Node.js LTS from nodejs.org before importing.'};$old=$ErrorActionPreference;try{$ErrorActionPreference='Continue';$out=@(& $node.Source (Join-Path $PSScriptRoot 'WF1Import.js') $path 2>&1);$code=$LASTEXITCODE}finally{$ErrorActionPreference=$old};if($code -ne 0){throw (($out|ForEach-Object {$_.ToString()})-join "`r`n")};$json=($out|ForEach-Object {$_.ToString()}) -join "`n";return ($json|ConvertFrom-Json)}
function PickFile([string]$filter){$dlg=New-Object Windows.Forms.OpenFileDialog;$dlg.Filter=$filter;$dlg.CheckFileExists=$true;try{$choice=if($Action -eq 'Controls'){$dlg.ShowDialog($form)}else{$dlg.ShowDialog()};if($choice -eq 'OK'){return $dlg.FileName}}finally{$dlg.Dispose()}}
function FieldMap($object){$map=@{};foreach($item in @($object.fields)){$map[[string]$item.name]=$item.value};return $map}
function ColumnName([int]$i){$s='';while($i -gt 0){$i--;$s=[string][char](65+$i%26)+$s;$i=[int][Math]::Floor($i/26)};return $s}
function ProfileValues($p){$m=FieldMap $p;$out=@();foreach($entry in $schema.profile.PSObject.Properties){if( -not $m.ContainsKey($entry.Name)){throw "Missing field: $($entry.Name)"};$v=@($m[$entry.Name]);$a=@($entry.Value);if($v.Count -ne $a.Count){throw "Invalid component count: $($entry.Name)"};for($i=0;$i -lt $v.Count;$i++){$out+=,@([string]$a[$i],$v[$i])}};return ,$out}
function LibraryRows { $rows=@();$last=$library.Cells.Item($library.Rows.Count,1).End(-4162).Row;for($i=2;$i -le $last;$i++){$key=[string](ReadCell $library "A$i");if($key){$rows+=@{row=$i;key=$key;source=[string](ReadCell $library "B$i");profile=[string](ReadCell $library "C$i")}}};return $rows }
function ImportProfiles{
 $path=PickFile 'WF1 tire dynamics (*.vpdp)|*.vpdp';if(!$path){return};$result=ParseFile $path;if($result.kind -ne 'vpdp'){throw 'Expected .vpdp'}
 $existing=@{};foreach($e in @(LibraryRows)){$existing[$e.key]=$e.row};$next=[Math]::Max(2,1+$library.Cells.Item($library.Rows.Count,1).End(-4162).Row);$pending=@();$source=[string]$result.name
 foreach($p in @($result.profiles)){
  $key=$source+' | '+[string]$p.name;$vals=ProfileValues $p;$json=$p|ConvertTo-Json -Compress -Depth 30;if($json.Length -gt 32767){throw "Profile $key exceeds the Excel cell limit"}
  if($existing.ContainsKey($key)){$row=$existing[$key]}else{$row=$next;$next++;$existing[$key]=$row};$pending+=@{key=$key;row=$row;source=$source;profile=[string]$p.name;json=$json;vals=$vals}
 }
 UpdateExcel {foreach($p in $pending){$r=$p.row;WriteCell $library "B$r" $p.source;WriteCell $library "C$r" $p.profile;WriteCell $library "D$r" $p.json;$j=5;foreach($pair in $p.vals){WriteCell $library ((ColumnName $j)+$r) $pair[1];$j++};WriteCell $library "A$r" $p.key}}
 RefreshProfiles $source ([string](ReadCell $setup 'B7'));if($surfaces.SelectedItem -and $profiles.SelectedItem){WriteCell $setup 'K4' (([string]$surfaces.SelectedItem)+' | '+([string]$profiles.SelectedItem))};Notify ('Imported '+$pending.Count+' profiles. Select and apply the desired profile.')
}
function ApplyProfile {
 if(!$surfaces.SelectedItem-or!$profiles.SelectedItem){throw 'Select a surface and profile.'};$source=[string]$surfaces.SelectedItem;$name=[string]$profiles.SelectedItem
 $record=@(LibraryRows|Where-Object {$_.source -eq $source -and $_.profile -eq $name})|Select-Object -First 1;if(!$record){throw 'Profile not found in Import Library.'}
 $p=([string](ReadCell $library "D$($record.row)"))|ConvertFrom-Json;$pairs=ProfileValues $p
 # Validate all curve fields before updating any active source cells.
 $curveWrites=@();foreach($entry in $schema.curves.PSObject.Properties){$c=$p.curves.PSObject.Properties[$entry.Name].Value;$layout=$entry.Value;$knots=@($c.knots);if($knots.Count -lt 1 -or $knots.Count -gt 64 -or $c.type -notin @(0,1)){throw "Unsupported curve: $($entry.Name)"};$curveWrites+=@{curve=$c;layout=$layout;knots=$knots}}
 UpdateExcel {
  foreach($pair in $pairs){WriteCell $setup $pair[0] $pair[1]}
  foreach($item in $curveWrites){$c=$item.curve;$s=[int]$item.layout.start;$first=[int]$item.layout.first;$last=$first+63;$setup.Range("A${first}:H${last}").ClearContents()|Out-Null
   WriteCell $setup ('B'+($s+1)) $c.type;WriteCell $setup ('D'+($s+1)) $item.knots.Count;WriteCell $setup ('F'+($s+1)) $c.beforeInterp;WriteCell $setup ('H'+($s+1)) $c.afterInterp
   for($j=0;$j -lt 6;$j++){WriteCell $setup ((ColumnName ($j+2))+($s+2)) $c.bounds[$j]}
   WriteCell $setup ('B'+($s+3)) $c.afterFirst[0];WriteCell $setup ('C'+($s+3)) $c.afterFirst[1];WriteCell $setup ('E'+($s+3)) $c.beforeLast[0];WriteCell $setup ('F'+($s+3)) $c.beforeLast[1]
   for($j=0;$j -lt $item.knots.Count;$j++){$k=$item.knots[$j];$r=$first+$j;$v=@(($j+1),$k.position[0],$k.position[1],$k.left[0],$k.left[1],$k.right[0],$k.right[1],$k.offset);for($i=0;$i -lt 8;$i++){WriteCell $setup ((ColumnName ($i+1))+$r) $v[$i]}}
  }
  WriteCell $setup 'B4' $source;WriteCell $setup 'B7' $name;WriteCell $setup 'K4' ($source+' | '+$name)
 };RefreshInputs
 ValidateChartsNow
}
function ImportTire{
 $path=PickFile 'WF1 tire (*.vtif;*.vtir)|*.vtif;*.vtir';if(!$path){return};$r=ParseFile $path;if($r.kind -notin @('vtif','vtir')){throw 'Expected front/rear tire'};$m=FieldMap $r
 $m['Source file']=[string]$r.name;$m['Unknown tail offset']=$r.unknownTail.offset;$m['Unknown tail byte count']=$r.unknownTail.length;$m['Unknown tail (raw hex)']=[string]$r.unknownTail.hex
 if($m['Radius'] -le 0 -or $m['Width'] -le 0 -or $m['Spring Rate'] -le 0){throw 'Invalid tire geometry or spring rate'}
 $col=if($r.kind -eq 'vtif'){'F'}else{'G'};$axle=if($r.kind -eq 'vtif'){'Front'}else{'Rear'};$writes=@()
 foreach($entry in $schema.tire.PSObject.Properties){if( -not $m.ContainsKey($entry.Name)){throw "Missing tire field $($entry.Name)"};$values=@($m[$entry.Name]);$rows=@($entry.Value);if($values.Count -ne $rows.Count){throw "Invalid tire component count $($entry.Name)"};for($i=0;$i -lt $rows.Count;$i++){$writes+=,@(($col+[string]$rows[$i]),$values[$i])}}
 UpdateExcel {foreach($pair in $writes){WriteCell $setup $pair[0] $pair[1]};WriteCell $setup 'B5' $axle};RefreshInputs
 ValidateChartsNow
 $match=[string]$r.profile;RefreshProfiles ([string](ReadCell $setup 'B4')) $match;if($surfaces.SelectedItem -and $profiles.SelectedItem){WriteCell $setup 'K4' (([string]$surfaces.SelectedItem)+' | '+([string]$profiles.SelectedItem))};Notify ('Imported '+$axle+' tire, reference '+$match+'. Apply a matching dynamics profile if needed.')
}
$form=New-Object Windows.Forms.Form;$form.Text='WF1 | Tire setup';$form.ClientSize=New-Object Drawing.Size(540,825);$form.MinimumSize=New-Object Drawing.Size(490,590);$form.TopMost=$true;$form.StartPosition='CenterScreen';$form.Font=New-Object Drawing.Font('Arial',10)
$grid=New-Object Windows.Forms.TableLayoutPanel;$grid.Dock='Fill';$grid.Padding=New-Object Windows.Forms.Padding(12);$grid.ColumnCount=2;$grid.AutoScroll=$true;$grid.RowCount=0;[void]$grid.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle([Windows.Forms.SizeType]::Percent,56)));[void]$grid.ColumnStyles.Add((New-Object Windows.Forms.ColumnStyle([Windows.Forms.SizeType]::Percent,44)));$form.Controls.Add($grid)
function AddRow($left,$right,[int]$height=32){$r=$grid.RowCount;$grid.RowCount++;[void]$grid.RowStyles.Add((New-Object Windows.Forms.RowStyle([Windows.Forms.SizeType]::Absolute,$height)));$grid.Controls.Add($left,0,$r);$grid.Controls.Add($right,1,$r);$left.Dock='Fill';$right.Dock='Fill'}
function Label($text){$x=New-Object Windows.Forms.Label;$x.Text=$text;$x.TextAlign='MiddleLeft';return $x}
function Button($text,$action){$x=New-Object Windows.Forms.Button;$x.Text=$text;$x.Add_Click($action);return $x}
function Combo {$x=New-Object Windows.Forms.ComboBox;$x.DropDownStyle='DropDownList';return $x}
function AddWideRow($control,[int]$height){$r=$grid.RowCount;$grid.RowCount++;[void]$grid.RowStyles.Add((New-Object Windows.Forms.RowStyle([Windows.Forms.SizeType]::Absolute,$height)));$grid.Controls.Add($control,0,$r);$grid.SetColumnSpan($control,2);$control.Dock='Fill'}
function Section([string]$text){$h=Label $text;$h.BackColor=[Drawing.Color]::FromArgb(225,232,239);$h.Font=New-Object Drawing.Font($form.Font,[Drawing.FontStyle]::Bold);AddWideRow $h 26}
function AddInputBox($f){$x=New-Object Windows.Forms.TextBox;$x.BackColor=[Drawing.Color]::LightYellow;$f.box=$x;AddRow (Label $f.label) $x}
function ReadBristleCount{
 $n=ReadNumber $bristles.Text
 if($n -lt 2 -or $n -gt 64 -or $n -ne [Math]::Floor($n)){throw 'Bristles per full contact patch: enter a whole number from 2 to 64.'}
 return [int]$n
}
function ValidateChartsNow{
 $status.Text='Updating charts...';$status.ForeColor=[Drawing.Color]::DimGray;$status.Refresh()
 try{
  if([int]$excel.CalculationState -ne 0){throw 'Excel is still calculating. Use Validate charts once calculation finishes.'}
  $macro="'"+([string]$book.Name).Replace("'","''")+"'!WF1ValidateCharts"
  $excel.Run($macro)|Out-Null
  $rules=$book.Worksheets.Item('Chart Rules');$guard=[string](ReadCell $rules 'B3');$mode=[string](ReadCell $rules 'B2')
  if($guard -like 'OK*' -and $mode -eq 'Protected'){$status.Text='Charts: '+$guard;$status.ForeColor=[Drawing.Color]::DarkGreen}
  else{$status.Text='Charts: '+$guard+' | Mode: '+$mode;$status.ForeColor=[Drawing.Color]::DarkOrange}
 }catch{
  $status.Text='Chart update incomplete: '+$_.Exception.Message+' Use Validate charts to retry.';$status.ForeColor=[Drawing.Color]::DarkRed;if($Action -ne 'Controls'){Notify $status.Text}
 }
 $status.Refresh()
}
function ApplyBristles{
 $n=ReadBristleCount
 UpdateExcel {WriteCell $setup 'B54' $n}
 ValidateChartsNow
}
Section 'Bristle resolution'
$bristles=New-Object Windows.Forms.TextBox;$bristles.BackColor=[Drawing.Color]::LightYellow;AddRow (Label 'Bristles per full patch (2-64)') $bristles
AddRow (Button 'Apply bristles only' {try{ApplyBristles}catch{Fail $_}}) (Label 'Recalculates + validates charts')
Section 'Operating point'

$fields=@(@{label='Vertical load (N)';cell='B10';min=1;max=100000},@{label='Slip Ratio (-1 to +1)';cell='B11';min=-1;max=1},@{label='Slip angle (deg)';cell='B12';min=-90;max=90},@{label='Signed longitudinal slide speed (m/s)';cell='B15';min=-10000;max=10000},@{label='Signed lateral slide speed (m/s)';cell='B20';min=-10000;max=10000},@{label='Reference driving speed (m/s)';cell='K18';min=0;max=1000},@{label='Wheel angular speed (RPM)';cell='K73';min=-100000;max=100000},@{label='Measured effective radius (m)';cell='K72';min=0;max=10},@{label='Surface temperature (C)';cell='B16';min=-273.15;max=1000},@{label='Camber (deg)';cell='B17';min=-88.9;max=88.9},@{label='Inner temperature (C)';cell='B18';min=-273.15;max=1000})
foreach($f in $fields){AddInputBox $f}
Section 'Wheel kinematics'
$radiusMethod=Combo;foreach($item in @('ONE THIRD','BDE','MANUAL')){[void]$radiusMethod.Items.Add($item)};AddRow (Label 'Radius method (BDE research only)') $radiusMethod
$currentVelocitySource=Combo;foreach($item in @('MANUAL','WHEEL RPM')){[void]$currentVelocitySource.Items.Add($item)};AddRow (Label 'Current slide velocity source') $currentVelocitySource
AddWideRow (Label 'MANUAL uses signed telemetry inputs. WHEEL RPM uses wheel RPM and reference speed; model slip ratio remains independent.') 42
Section 'Viscosity comparison'
$velocityMode=Combo;foreach($item in @('CALCULATED','FIXED')){[void]$velocityMode.Items.Add($item)};AddRow (Label 'Sweep lateral speed mode') $velocityMode
$viscosityDisplay=Combo;foreach($item in @('BOTH','WITHOUT','WITH')){[void]$viscosityDisplay.Items.Add($item)};AddRow (Label 'Viscosity comparison') $viscosityDisplay
AddWideRow (Label 'Calculated: Vx * tan(slip angle). Fixed: signed lateral speed. 20 m/s = 72 km/h.') 42
$enable=New-Object Windows.Forms.CheckBox;$enable.Text='WLF + load sensitivity';AddRow (Label 'Grip effects') $enable
$side=Combo;[void]$side.Items.Add('Front');[void]$side.Items.Add('Rear');AddRow (Label 'Active tire') $side
$surfaces=Combo;AddRow (Label 'Dynamics surface file') $surfaces;$profiles=Combo;AddRow (Label 'Tire dynamics profile') $profiles
$script:Refreshing=$false
function FillProfileList([string]$preferred){$profiles.Items.Clear();foreach($e in @(LibraryRows)){if($e.source -eq [string]$surfaces.SelectedItem){[void]$profiles.Items.Add($e.profile)}};$i=$profiles.Items.IndexOf($preferred);if($i -ge 0){$profiles.SelectedIndex=$i}elseif($profiles.Items.Count){$profiles.SelectedIndex=0}}
function RefreshProfiles([string]$source,[string]$profile){$script:Refreshing=$true;try{$surfaces.Items.Clear();foreach($s in @(LibraryRows|ForEach-Object {$_.source}|Sort-Object -Unique)){[void]$surfaces.Items.Add([string]$s)};$i=$surfaces.Items.IndexOf($source);if($i -ge 0){$surfaces.SelectedIndex=$i}elseif($surfaces.Items.Count){$surfaces.SelectedIndex=0};FillProfileList $profile}finally{$script:Refreshing=$false}}
$surfaces.Add_SelectedIndexChanged({if( -not $script:Refreshing){try{FillProfileList ([string](ReadCell $setup 'B7'))}catch{Fail $_}}})
function RefreshInputs{$bristles.Text=[Convert]::ToString((ReadCell $setup 'B54'),[Globalization.CultureInfo]::CurrentCulture);foreach($f in ($fields+$ellipseFields)){$f.box.Text=[Convert]::ToString((ReadCell $setup $f.cell),[Globalization.CultureInfo]::CurrentCulture)};$radiusMethod.SelectedItem=[string](ReadCell $setup 'K71');if($radiusMethod.SelectedIndex -lt 0){$radiusMethod.SelectedIndex=0};$currentVelocitySource.SelectedItem=[string](ReadCell $setup 'K74');if($currentVelocitySource.SelectedIndex -lt 0){$currentVelocitySource.SelectedIndex=0};$velocityMode.SelectedItem=[string](ReadCell $setup 'K19');if($velocityMode.SelectedIndex -lt 0){$velocityMode.SelectedIndex=0};$viscosityDisplay.SelectedItem=[string](ReadCell $setup 'K20');if($viscosityDisplay.SelectedIndex -lt 0){$viscosityDisplay.SelectedIndex=0};$enable.Checked=((ReadCell $setup 'B22') -eq 1);$side.SelectedItem=[string](ReadCell $setup 'B5');RefreshProfiles ([string](ReadCell $setup 'B4')) ([string](ReadCell $setup 'B7'))}
function ReadInputFields($items){$v=@();foreach($f in $items){$d=ReadNumber $f.box.Text;if($d -lt $f.min -or $d -gt $f.max){throw "$($f.label): allowed $($f.min) to $($f.max)"};$v+=,$d};return ,$v}
function ApplyInputs{
 $n=ReadBristleCount;$v=ReadInputFields $fields
 UpdateExcel {WriteCell $setup 'B54' $n;for($i=0;$i -lt $fields.Count;$i++){WriteCell $setup $fields[$i].cell $v[$i]};WriteCell $setup 'K71' ([string]$radiusMethod.SelectedItem);WriteCell $setup 'K74' ([string]$currentVelocitySource.SelectedItem);WriteCell $setup 'K19' ([string]$velocityMode.SelectedItem);WriteCell $setup 'K20' ([string]$viscosityDisplay.SelectedItem);WriteCell $setup 'B22' ([int]$enable.Checked);if($side.SelectedItem){WriteCell $setup 'B5' ([string]$side.SelectedItem)}}
 ValidateChartsNow
}
function ApplyEllipse{
 $v=ReadInputFields $ellipseFields
 UpdateExcel {for($i=0;$i -lt $ellipseFields.Count;$i++){WriteCell $setup $ellipseFields[$i].cell $v[$i]}}
 ValidateChartsNow
}
AddRow (Button 'Apply operating point' {try{ApplyInputs}catch{Fail $_}}) (Button 'Refresh from workbook' {try{RefreshInputs}catch{Fail $_}})
AddRow (Button 'Import .vpdp' {try{ImportProfiles}catch{Fail $_}}) (Button 'Import .vtif / .vtir' {try{ImportTire}catch{Fail $_}})
AddRow (Button 'Apply surface / profile' {try{ApplyProfile}catch{Fail $_}}) (Button 'Open Tire Setup' {try{$setup.Activate()}catch{Fail $_}})
AddRow (Button 'Validate charts' {ValidateChartsNow}) (Button 'Chart Rules' {try{$book.Worksheets.Item('Chart Rules').Activate()}catch{Fail $_}})
AddRow (Button 'Thermal Model' {try{$book.Worksheets.Item('Thermal Model').Activate()}catch{Fail $_}}) (Button 'Viscosity' {try{$book.Worksheets.Item('Viscosity').Activate()}catch{Fail $_}})
AddRow (Button 'Local Combined Sweep' {try{$book.Worksheets.Item('Combined Sweep').Activate()}catch{Fail $_}}) (Label 'Anisotropic local solver')
AddRow (Button 'Effective Radius' {try{$book.Worksheets.Item('Effective Radius').Activate()}catch{Fail $_}}) (Button 'Relaxation' {try{$book.Worksheets.Item('Relaxation').Activate()}catch{Fail $_}})
AddRow (Button 'Speed & Friction Curves' {try{$book.Worksheets.Item('Speed & Friction Curves').Activate()}catch{Fail $_}}) (Button 'Temperature Sweeps' {try{$book.Worksheets.Item('Temperature Sweeps').Activate()}catch{Fail $_}})
AddRow (Button 'Target-slip Stiffness' {try{$book.Worksheets.Item('Target-slip Stiffness').Activate()}catch{Fail $_}}) (Button 'Rolling Resistance' {try{$book.Worksheets.Item('Rolling Resistance').Activate()}catch{Fail $_}})
AddRow (Button 'Parameter Matrix' {try{$book.Worksheets.Item('Parameter Matrix').Activate()}catch{Fail $_}}) (Button 'Model Math' {try{$book.Worksheets.Item('Model Math').Activate()}catch{Fail $_}})
Section 'Friction ellipse (separate operating point)'
$ellipseFields=@(@{label='Ellipse signed slip ratio (%)';cell='B13';min=-100;max=100},@{label='Ellipse slip angle (deg)';cell='B14';min=-45;max=45})
foreach($f in $ellipseFields){AddInputBox $f}
AddRow (Button 'Apply ellipse inputs' {try{ApplyEllipse}catch{Fail $_}}) (Label 'Only ellipse slip settings')
$status=Label 'Apply buttons recalculate and validate charts automatically.';AddWideRow $status 64
$pin=New-Object Windows.Forms.CheckBox;$pin.Text='Always on top';$pin.Checked=$true;$pin.Add_CheckedChanged({$form.TopMost=$pin.Checked});AddRow $pin (Button 'Close' {$form.Close()})
$note=Label 'Thermal Model uses both temperatures; signed speeds feed heating, viscosity and local combined research. Static grip: log-quadratic; DSF bypasses WLF/static temperature when Static Peak Grip > 0. See Speed & Friction Curves.';AddWideRow $note 48
try{
 RefreshInputs
 if($Action -eq 'Controls'){
  if($startupWarning){$status.Text=$startupWarning;$status.ForeColor=[Drawing.Color]::DarkOrange}
  elseif($openedByControls){$status.Text='Initial calculation and chart guard complete.';$status.ForeColor=[Drawing.Color]::DarkGreen}
  [void]$form.ShowDialog()
 }else{
  # One-shot actions launched from Tire Setup; never show the floating window.
  switch($Action){
   'ImportProfiles'{ImportProfiles}
   'ImportTire'{ImportTire}
   'ApplyProfile'{
    $key=[string](ReadCell $setup 'K4')
    $matches=@(LibraryRows | Where-Object {$_.key -eq $key})
    if($matches.Count -ne 1){throw 'Select one imported surface | profile in Tire Setup K4 first.'}
    $record=$matches[0]
    RefreshProfiles ([string]$record.source) ([string]$record.profile)
    ApplyProfile
    Notify ('Applied profile: '+$key)
   }
  }
  $form.Dispose()
 }
}catch{Fail $_;exit 1}

