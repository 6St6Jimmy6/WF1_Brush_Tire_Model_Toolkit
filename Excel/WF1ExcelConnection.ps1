# Locate a workbook in any accessible Excel desktop instance, not only the ROT instance.
if(-not ('WF1NativeExcel' -as [type])){
 Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
public static class WF1NativeExcel {
 delegate bool EnumProc(IntPtr h, IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc cb, IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr l);
 [DllImport("user32.dll", CharSet=CharSet.Auto)] static extern int GetClassName(IntPtr h, StringBuilder b, int n);
 [DllImport("oleacc.dll")] static extern int AccessibleObjectFromWindow(IntPtr h, uint id, ref Guid iid, [MarshalAs(UnmanagedType.IDispatch)] out object result);
 static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
 public static object[] NativeWindows() {
  var found=new List<object>();
  EnumWindows((h,l)=>{ if(ClassName(h)=="XLMAIN") EnumChildWindows(h,(c,k)=>{
    if(ClassName(c)=="EXCEL7") { try { var iid=new Guid("00020400-0000-0000-C000-000000000046"); object o; if(AccessibleObjectFromWindow(c,0xFFFFFFF0,ref iid,out o)==0 && o!=null) found.Add(o); } catch {} }
    return true;
  },IntPtr.Zero); return true; },IntPtr.Zero);
  return found.ToArray();
 }
}
'@
}
function Find-WF1Workbook([string]$target,[bool]$allowRenamed=$false){
 $apps=New-Object System.Collections.ArrayList
 try{[void]$apps.Add([Runtime.InteropServices.Marshal]::GetActiveObject('Excel.Application'))}catch{}
 try{foreach($win in [WF1NativeExcel]::NativeWindows()){try{[void]$apps.Add($win.Application)}catch{}}}catch{}
 $renamed=@{};$dir=[IO.Path]::GetDirectoryName($target)
 foreach($app in $apps){
  try{
   foreach($b in $app.Workbooks){
    try{
     $full=[string]$b.FullName
     if([string]::Equals($full,$target,[StringComparison]::OrdinalIgnoreCase)){return @{excel=$app;book=$b}}
     if($allowRenamed -and [string]::Equals([IO.Path]::GetDirectoryName($full),$dir,[StringComparison]::OrdinalIgnoreCase) -and $full.EndsWith('.xlsm',[StringComparison]::OrdinalIgnoreCase)){
      $null=$b.Worksheets.Item('Tire Setup');$null=$b.Worksheets.Item('Chart Rules')
      $renamed[$full]=@{excel=$app;book=$b}
     }
    }catch{}
   }
  }catch{}
 }
 if($renamed.Count -eq 1){return @($renamed.Values)[0]}
 if($renamed.Count -gt 1){throw 'Several WF1 workbooks are open in this folder. Close the unwanted copies or rename the intended file WF1 Tire Model.xlsm.'}
 return $null
}
