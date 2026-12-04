/**
 * WF1 Brush Tire Model Toolkit — binary file reader.
 * Original toolkit code: MIT (see repository LICENSE).
 * Wreckfest bagfile format and decompression reference: gmazy/bag-decompress
 * https://github.com/gmazy/bag-decompress — CC0-1.0.
 * LZ4 block format: https://github.com/lz4/lz4/blob/dev/doc/lz4_Block_format.md
 * Breckfest by MaxxWyndham is credited as upstream inspiration, not a bundled dependency.
 * Third-party material retains its applicable licensing status; see THIRD_PARTY_NOTICES.md.
 */
(function(root){
'use strict';
const LIMIT=64*1024*1024;
const rev=s=>s.split('').reverse().join('');
function unpack(input){
 const b=input instanceof Uint8Array?input:new Uint8Array(input);
 if(b.length<12||b.length>LIMIT)throw Error('Invalid file size');
 const v=new DataView(b.buffer,b.byteOffset,b.byteLength),method=v.getUint32(0,true);
 if(method===1)return {bytes:b,method,chunks:0};
 if(method!==4&&method!==7)throw Error('Unsupported packing method '+method);
 let out=new Uint8Array(Math.min(LIMIT,Math.max(4096,b.length*2))),q=12,p=12,chunks=0;
 out.set(b.subarray(0,12));out[0]=1;
 function room(n){if(n>LIMIT-q)throw Error('Decompressed size limit exceeded');if(q+n>out.length){let a=new Uint8Array(Math.min(LIMIT,Math.max(q+n,out.length*2)));a.set(out);out=a;}}
 while(p<b.length){if(p+(method===4?4:8)>b.length)throw Error('Truncated chunk header');let size=v.getUint32(p,true);p+=method===4?4:8;let end=p+size;if(!size||end>b.length)throw Error('Invalid chunk size');chunks++;
  function byte(){if(p>=end)throw Error('Truncated LZ4 sequence');return b[p++];}
  function length(n){if(n===15){let x;do{x=byte();n+=x;}while(x===255);}return n;}
  while(p<end){let t=byte(),n=length(t>>4);if(p+n>end)throw Error('Literal exceeds chunk');room(n);out.set(b.subarray(p,p+n),q);q+=n;p+=n;if(p===end)break;let off=byte()|(byte()<<8);if(!off||off>q-12)throw Error('Invalid LZ4 back-reference');n=length(t&15)+4;room(n);for(let i=0;i<n;i++){out[q]=out[q-off];q++;}}
 }
 return {bytes:out.slice(0,q),method,chunks};
}
class Reader{
 constructor(b){this.b=b;this.v=new DataView(b.buffer,b.byteOffset,b.byteLength);this.p=0;}
 need(n){if(n<0||this.p+n>this.b.length)throw Error('Unexpected EOF at 0x'+this.p.toString(16));}
 u(){this.need(4);let x=this.v.getUint32(this.p,true);this.p+=4;return x;}
 i(){this.need(4);let x=this.v.getInt32(this.p,true);this.p+=4;return x;}
 f(){this.need(4);let x=this.v.getFloat32(this.p,true);this.p+=4;if(!Number.isFinite(x))throw Error('Invalid float at 0x'+(this.p-4).toString(16));return x;}
 text(n){this.need(n);let x=new TextDecoder('utf-8',{fatal:true}).decode(this.b.subarray(this.p,this.p+n));this.p+=n;return x;}
 str(){let n=this.u();if(n>1048576)throw Error('String length limit');return this.text(n);}
 tag(){return rev(this.text(4));}
 expect(n,what){if(this.u()!==n)throw Error('Unsupported '+what+' at 0x'+(this.p-4).toString(16));}
 expectTag(t){let a=this.tag();if(a!==t)throw Error('Expected '+t+', got '+a+' at 0x'+(this.p-4).toString(16));}
 count(max){let n=this.u();if(n>max)throw Error('Count limit at 0x'+(this.p-4).toString(16));return n;}
}
const before=[['Rolling Resistance (Base, Velsq, Sa)',3],['Induced Drag Coeff',1],['Viscous Force',1],['Max Viscous Force',1],['Slow Down',1],['Friction Boost',1],['Lat Friction (Static, Slide)',2],['Lon Friction (Static, Slide)',2],['Friction Curve Static (Peak Grip, At Vel, H, N)',4],['Friction Curve Slide (Peak Grip, At Vel, H, N)',4],['Static Friction Temperatures (Cold, Peak, Max)',3],['Static Friction Grip',3],['Sliding Adhesion Points (Log10atv)',3],['Sliding Adhesion Grip',3],['Sliding Micro Points (Log10atv)',3],['Sliding Micro Grip',3],['Sliding Macro Points (Log10atv)',3],['Sliding Macro Grip',3],['Glass Transition Temperature',1],['Operating Temperature',1],['Lat Load Sensitivity (Power, Offset)',2],['Lon Load Sensitivity (Power, Offset)',2],['Pressure Distribution Exponent',1],['Pressure Distribution Bias',1],['Optimal Slipangle, Load Gain K',2],['Eff Radius Nominal Load',1],['Eff Radius B D E',3],['Stiffness Carcass (Lat, Lon, Twist, Bend)',4]];
const after=[['Relaxation (Lat, Lon, Elem)',3],['Speed Sensitivity',1],['Thermal Friction Constant',1]];
const tire=[['Radius',1],['Width',1],['Thermal Air Transfer',1],['Thermal Inner Transfer',1],['Spring Rate',1],['Damper Rate',1],['Max Deflection',1],['Mass',1],['Moment Of Inertia',1],['Wheel Inertia',3]];
const chassis=[['Special Restitution',1],['Front Mass Distribution',1],['Center Of Mass Height',1],['Moment Of Inertia',3],['Mass',1],['Aero Drag',1],['Aero Drag Loc',3],['Aero Torque',3],['Front Lift',1],['Rear Lift',1]];
const suspension=[["Ride Height", 1], ["Bump Stop Up", 1], ["Bump Stop Down", 1], ["Spring Rate", 1], ["Progressive Rate", 1], ["Bump Stop Length", 1], ["Bump Stop Rate", 1], ["Bump Stop Damp", 1], ["Bump Stop Rate Gain (Deflection Squared)", 1], ["Bump Stop Damp Gain (Deflection Squared)", 1], ["Rebound Length", 1], ["Rebound Rate", 1], ["Bump Limits", 2], ["Bump Damp", 2], ["Rebound Limits", 2], ["Rebound Damp", 2], ["Rollbar Stiffness", 1], ["Camber Angle", 1]];
const geometry=[["Spindle Upper Arm", 3], ["Body Upper Front Arm", 3], ["Body Upper Rear Arm", 3], ["Spindle Lower Arm", 3], ["Body Lower Front Arm", 3], ["Body Lower Rear Arm", 3], ["Spindle Steering Rod", 3], ["Body Steering Rod", 3], ["Spindle Push Rod", 3], ["Body Push Rod", 3], ["Body Y-Offset", 1]];
function field(r,fields,name,fn){let offset=r.p,value=fn();fields.push({name,offset,value,end:r.p});return value;}
function floats(r,fields,schema){for(let [n,c] of schema)field(r,fields,n,()=>c===1?r.f():Array.from({length:c},()=>r.f()));}
function curve(r){let offset=r.p;r.expectTag('curv');r.expect(2,'curv version');r.expect(1,'embedded curve marker');r.expectTag('knot');r.expect(1,'knot version');let n=r.count(100000);let knots=[];r.need(24*n+52);for(let i=0;i<n;i++){let offset=r.p;knots.push({offset,position:[r.f(),r.f()],left:[r.f(),r.f()],right:[r.f(),r.f()]});}let metadataOffset=r.p;let type=r.u(),beforeInterp=r.u(),afterInterp=r.u(),bounds=Array.from({length:6},()=>r.f()),afterFirst=[r.f(),r.f()],beforeLast=[r.f(),r.f()];return {offset,end:r.p,knots,metadataOffset,type,beforeInterp,afterInterp,bounds,afterFirst,beforeLast};}
// WF2 v29: structural alignment verified on three profiles. Semantic labels
// marked candidate are hypotheses based on WF1 field order and value ranges.
function candidate(r,f,name,count=1){let value=field(r,f,name,()=>count===1?r.f():Array.from({length:count},()=>r.f()));f.at(-1).confidence='candidate';return value;}
function unknownWords(r,f,count){for(let i=0;i<count;i++){let offset=r.p;let raw=r.u(),value=r.v.getFloat32(offset,true);f.push({name:'Unknown word @ 0x'+offset.toString(16).toUpperCase().padStart(4,'0'),offset,end:r.p,value:Number.isFinite(value)?value:null,uint32:raw,hex:raw.toString(16).padStart(8,'0'),confidence:'unknown'});}}
function wf2Profile(r){let p={offset:r.p,fields:[],curves:{},schema:'vptd 29',interpretation:'Candidate field names, not runtime verified.'},f=p.fields;
 p.name=field(r,f,'Profile Name',()=>r.str());field(r,f,'Unknown profile word (UInt32)',()=>r.u());f.at(-1).confidence='unknown';
 candidate(r,f,'Rolling Resistance (Base, Velsq, Sa)',3);unknownWords(r,f,4);
 for(const [n,c] of before.slice(6,12))candidate(r,f,n,c);
 candidate(r,f,'Sliding Friction Temperatures (candidate)',3);candidate(r,f,'Sliding Friction Grip (candidate)',3);
 for(const [n,c] of before.slice(12,22))candidate(r,f,n,c);
 p.curves['Load multiplier Curve 1 (candidate)']=curve(r);p.curves['Load multiplier Curve 2 (candidate)']=curve(r);
 candidate(r,f,'Pressure Distribution Exponent');candidate(r,f,'Pressure Distribution Bias');candidate(r,f,'Nominal Load (candidate)');
 candidate(r,f,'Carcass Lateral Stiffness (candidate)');candidate(r,f,'Carcass Longitudinal Stiffness (candidate)');candidate(r,f,'Carcass Twist Stiffness (cross-version match)');candidate(r,f,'Carcass Bend Stiffness (cross-version match)');unknownWords(r,f,4);
 p.curves['Stiffness Lat Curve (candidate)']=curve(r);p.curves['Stiffness Lon Curve (candidate)']=curve(r);
 candidate(r,f,'Stiffness Camber');p.curves['Sensitivity Camber Lat Curve (candidate)']=curve(r);p.curves['Sensitivity Camber Lon Curve (candidate)']=curve(r);
 unknownWords(r,f,1);candidate(r,f,'Thermal Friction Constant');unknownWords(r,f,15);p.end=r.p;return p;
}
// WF2 suspension: v10 retains the WF1 sequence with one extra word after
// Progressive Rate and no identifiable Rollbar Stiffness at the old position.
function axleFields(r,result,axle,key,schema,tag,version){
 const block=result.suspension[axle],prefix=axle[0].toUpperCase()+axle.slice(1)+' ';
 block[key+'Offset']=r.p;r.expectTag(tag);r.expect(version,tag+' version');r.expect(1,tag+' marker');
 let fields=[];for(const [n,c] of schema){if(n===null)unknownWords(r,fields,c);else candidate(r,fields,n,c);}
 block[key]=fields;block[key+'End']=r.p;result.fields.push(...fields.map(v=>({...v,name:prefix+v.name})));
}
const wf2Suspension=[...suspension.slice(0,5),[null,1],...suspension.slice(5,-2),['Camber Angle (rad)',1]];
function readWf2Upgrade(r,result){
 let f=result.fields;result.game='WF2';result.interpretation='UPGR v56 suspension subset: versioned prefix, two axle blocks and references; remainder retained. Field meanings provisional.';
 unknownWords(r,f,1);
 function tran(label){r.expectTag('tran');r.expect(2,'tran version');r.expect(1,'tran marker');field(r,f,label+' localization key',()=>r.str());field(r,f,label,()=>r.str());}
 tran('Upgrade name');field(r,f,'Upgrade icon',()=>r.str());tran('Upgrade description');unknownWords(r,f,3);
 r.expectTag('upgf');r.expect(0,'upgf version');r.expect(1,'upgf marker');unknownWords(r,f,3);
 const subtype=r.tag();result.upgradeType=subtype;if(subtype==='veti'){readTireUpgrade(r,result);readTuningRef(r,result);retainTail(r,result);return;}if(subtype==='verb'||subtype==='veri'){readNewPart(r,result,subtype,true);readTuningRef(r,result);retainTail(r,result);return;}if(subtype!=='vesu')throw Error('Unsupported upgrade subtype '+subtype);r.expect(14,'vesu version');r.expect(1,'vesu marker');result.suspension={front:{},rear:{}};
 for(const axle of ['front','rear'])axleFields(r,result,axle,'parameters',wf2Suspension,'vesl',10);
 r.expectTag('vesg');result.geometryReference=field(r,f,'Suspension geometry reference',()=>r.str());unknownWords(r,f,2);
 readTuningRef(r,result);retainTail(r,result);
}
function retainTail(r,result){result.physicsEnd=r.p;result.unknownTail={offset:r.p,length:r.b.length-r.p,hex:Array.from(r.b.subarray(r.p),x=>x.toString(16).padStart(2,'0')).join(' ')};r.p=r.b.length;}
function readTuningRef(r,result){r.expectTag('ctst');r.expect(0,'ctst version');r.expect(1,'ctst marker');if(r.v.getUint32(r.p,true)===0){field(r,result.fields,'Empty tuning reference',()=>r.u());result.tuningReference=null;}else{r.expectTag('ctms');result.tuningReference=field(r,result.fields,'Tuning settings reference',()=>r.str());}}
function readTireUpgrade(r,result){let f=result.fields;result.interpretation='VETI v15 tire upgrade; dimensions corroborated by size-labelled samples. Embedded VTPR candidate values may be overridden; effective merge rules unknown.';
 if(result.kind==='upgr'){r.expect(15,'veti version');r.expect(1,'veti marker');}result.tireReference=field(r,f,'Tire name / reference',()=>r.str());candidate(r,f,'Radius');candidate(r,f,'Width');
 readClass(r,f);
 r.expectTag('vtpr');r.expect(5,'vtpr version');r.expect(1,'vtpr marker');readVtprFields(r,result);unknownWords(r,f,2);r.expectTag('vptd');r.expect(29,'vptd version');field(r,f,'Embedded vptd value (raw)',()=>r.u());
}
function readClass(r,f){r.expectTag('vtcl');r.expect(0,'vtcl version');r.expect(1,'vtcl marker');candidate(r,f,'Rim diameter (in, candidate)');candidate(r,f,'Class width (mm, candidate)');field(r,f,'Tire class string',()=>r.str());}
function readNewPart(r,result,subtype,embedded){let f=result.fields;result.game='WF2';if(embedded){r.expect(subtype==='verb'?9:2,subtype+' version');r.expect(1,subtype+' marker');}if(subtype==='verb'){result.interpretation='VERB anti-roll bar: single stiffness value, units not runtime verified.';candidate(r,f,'Rollbar Stiffness');}else{result.interpretation='VERI rim classification: diameter and class width, not necessarily physical rim width.';readClass(r,f);}}
function readVpdl(r,result){let f=result.fields;result.interpretation='Ordered surface references. Zero-based indices are candidate runtime IDs, not explicit IDs.';r.expectTag('vpdt');r.expect(0,'list vpdt version');let n=field(r,f,'Surface count',()=>r.count(10000));result.surfaceEntries=[];for(let i=0;i<n;i++){let offset=r.p,ref;if(r.v.getUint32(r.p,true)===0){r.expect(0,'empty reference');r.expect(0,'empty reference length');ref=null;f.push({name:'Surface slot '+i,offset,end:r.p,value:'(empty)'});}else{r.expectTag('vpdp');ref=field(r,f,'Surface slot '+i,()=>r.str());}result.surfaceEntries.push({index:i,reference:ref,offset,end:r.p});}}
function readVtprFields(r,result){let f=result.fields;candidate(r,f,'Thermal Air Transfer');candidate(r,f,'Thermal Inner Transfer');candidate(r,f,'Spring Rate');candidate(r,f,'Damper Rate');unknownWords(r,f,1);candidate(r,f,'Max Deflection');candidate(r,f,'Mass');candidate(r,f,'Moment Of Inertia');candidate(r,f,'Wheel Inertia',3);result.profile=field(r,f,'Profile',()=>r.str());unknownWords(r,f,4);}
function readCtms(r,result){let f=result.fields;result.game='WF2';result.interpretation='CTMS adjustment records: ranges and IDs decoded; labels, adjustment modes and interval interpretation provisional.';r.expectTag('ctmc');r.expect(2,'ctmc version');let count=field(r,f,'Adjustment count',()=>r.count(10000));result.adjustments=[];
 for(let i=0;i<count;i++){let offset=r.p,prefix='Adjustment '+(i+1)+' ';let group=field(r,f,prefix+'Group / flags (unknown)',()=>r.u());let id=field(r,f,prefix+'Parameter ID',()=>r.u());let type=field(r,f,prefix+'Type',()=>r.tag());if(!['tmra','tmrp','tmrr'].includes(type))throw Error('Unsupported tuning type '+type);r.expect(0,'tuning type version');r.expect(1,'tuning marker');let min=field(r,f,prefix+'Minimum',()=>r.f()),max=field(r,f,prefix+'Maximum',()=>r.f()),steps=field(r,f,prefix+'Step-count field',()=>r.u());result.adjustments.push({offset,end:r.p,group,id,type,min,max,steps});}
}
function inspectVsas(r,result){result.game='WF2';result.interpretation='VSAS visual asset: length-prefixed ASCII mount-name candidates only; no physical geometry inferred. Full binary preserved.';let b=r.b;result.mountNames=[];for(let i=r.p;i+4<=b.length;i++){let n=r.v.getUint32(i,true);if(n<5||n>200||i+4+n>b.length)continue;let a=b.subarray(i+4,i+4+n);if(!a.every(x=>x>=32&&x<=126))continue;let name=new TextDecoder().decode(a);if(!name.startsWith('susp_'))continue;result.mountNames.push({offset:i,name});result.fields.push({name:'Mount name candidate',offset:i,end:i+4+n,value:name,confidence:'candidate'});i+=3+n;}retainTail(r,result);}

function parse(input,name=''){
 let {bytes,method,chunks}=unpack(input),r=new Reader(bytes);r.expect(1,'raw method');let kind=r.tag(),version=r.u();let result={name,kind,version,method,chunks,rawSize:bytes.length,fields:[],profiles:[]};let f=result.fields;
 if(kind==='vpdp'&&version===0){r.expectTag('vptd');let pv=r.u();if(pv!==19&&pv!==29)throw Error('Unsupported vptd version '+pv);let count=r.count(10000);result.profileCount=count;result.profileVersion=pv;if(pv===29){result.game='WF2';result.interpretation='Provisional semantic mapping';for(let i=0;i<count;i++)result.profiles.push(wf2Profile(r));}else for(let i=0;i<count;i++){let p={offset:r.p,fields:[],curves:{}};let fs=p.fields;p.name=field(r,fs,'Profile Name',()=>r.str());floats(r,fs,before);for(let n of ['Stiffness Lat Curve','Stiffness Lon Curve','Sensitivity Camber Lat Curve','Sensitivity Camber Lon Curve']){if(n==='Sensitivity Camber Lat Curve')floats(r,fs,[['Stiffness Camber',1]]);p.curves[n]=curve(r);}floats(r,fs,after);p.end=r.p;result.profiles.push(p);}}
 else if((kind==='vtif'||kind==='vtir')&&version===4){field(r,f,'Tire Texture Path',()=>r.str());field(r,f,'Rim Texture Path',()=>r.str());r.expectTag('veti');r.expect(10,'veti version');field(r,f,'Tire marker (raw)',()=>r.u());floats(r,f,tire);result.profile=field(r,f,'Profile',()=>r.str());r.expectTag('vptd');r.expect(19,'tire vptd version');field(r,f,'Embedded vptd value (raw)',()=>r.u());result.physicsEnd=r.p; // upgrade block retained, not interpreted beyond confirmed physics fields
 result.unknownTail={offset:r.p,length:bytes.length-r.p,hex:Array.from(bytes.subarray(r.p),x=>x.toString(16).padStart(2,'0')).join(' ')};
 r.p=bytes.length;
 }else if(kind==='vesu'&&version===10){
 // VESU v10, observed two axle blocks followed by two geometry blocks.
 result.suspension={front:{},rear:{}};
 for(let axle of ['front','rear']){
  let block=result.suspension[axle];block.parametersOffset=r.p;
  r.expectTag('vesl');r.expect(8,'vesl version');r.expect(1,'vesl marker');
  let fields=[];floats(r,fields,suspension);block.parameters=fields;block.parametersEnd=r.p;
  f.push(...fields.map(v=>({...v,name:axle[0].toUpperCase()+axle.slice(1)+' '+v.name})));
 }
 for(let axle of ['front','rear']){
  let block=result.suspension[axle];block.geometryOffset=r.p;
  r.expectTag('vesg');r.expect(3,'vesg version');r.expect(1,'vesg marker');
  let fields=[];floats(r,fields,geometry);block.geometry=fields;block.geometryEnd=r.p;
  f.push(...fields.map(v=>({...v,name:axle[0].toUpperCase()+axle.slice(1)+' '+v.name})));
 }
 result.physicsEnd=r.p;
 r.expectTag('upgr');r.expect(35,'upgr version');r.expect(1,'upgr marker');
 result.unknownTail={offset:result.physicsEnd,length:bytes.length-result.physicsEnd,hex:Array.from(bytes.subarray(result.physicsEnd),x=>x.toString(16).padStart(2,'0')).join(' ')};
 r.p=bytes.length;
  }else if(kind==='vesg'&&version===4){
 result.game='WF2';result.interpretation='Standalone geometry: same 31-float layout as WF1; axle and hardpoint labels inferred from order.';result.suspension={front:{},rear:{}};
 for(const axle of ['front','rear'])axleFields(r,result,axle,'geometry',geometry,'vegd',0);
 }else if(kind==='upgr'&&version===56){readWf2Upgrade(r,result);
 }else if(kind==='vesv'&&(version===0||version===2)){
 result.visualSuspension={front:{},rear:{}};
 for(const axle of ['front','rear']){
  const prefix=axle[0].toUpperCase()+axle.slice(1)+' ';
  const offset=field(r,f,prefix+'Visual Offset',()=>[r.f(),r.f()]);
  const camberRadians=field(r,f,prefix+'Visual Camber Offset (rad)',()=>r.f());
  result.visualSuspension[axle]={offset,camberRadians,camberDegrees:camberRadians*180/Math.PI};
 }
 if(version===2){result.game='WF2';result.interpretation='Visual offsets use WF1-prefix candidate mapping; referenced visual suspension asset retained.';f.forEach(x=>x.confidence='candidate');r.expectTag('vsas');result.visualAssetReference=field(r,f,'Visual suspension asset reference',()=>r.str());}
 }else if(kind==='vest'&&version===5){
 result.game='Shared WF1/WF2 schema';
 const lockToLockDegrees=field(r,f,'Steering Wheel Lock-To-Lock (deg)',()=>r.i());
 const ratio=field(r,f,'Steering Ratio',()=>r.f());
 const frontToeRadians=field(r,f,'Toe In Front (rad)',()=>r.f());
 const rearToeRadians=field(r,f,'Toe In Rear (rad)',()=>r.f());
 result.steering={lockToLockDegrees,ratio,frontToeRadians,rearToeRadians,frontToeDegrees:frontToeRadians*180/Math.PI,rearToeDegrees:rearToeRadians*180/Math.PI,nominalHalfLockDegrees:ratio>0?lockToLockDegrees/(2*ratio):null};
 }else if(kind==='vtpr'&&version===5){result.game='WF2';result.interpretation='Candidate physical field names; unknowns retained.';readVtprFields(r,result);}
 else if(kind==='vpdl'&&version===0){readVpdl(r,result);result.game='WF2';}
 else if(kind==='veti'&&version===15){result.game='WF2';readTireUpgrade(r,result);}
 else if((kind==='verb'&&version===9)||(kind==='veri'&&version===2)){readNewPart(r,result,kind,false);}
 else if(kind==='ctms'&&version===0){readCtms(r,result);}
 else if(kind==='vsas'&&version===0){inspectVsas(r,result);}
 else if(kind==='vstt'&&version===3){result.game='WF2';result.interpretation='Tire temperature structure: all field meanings unknown.';field(r,f,'Unknown leading word (UInt32)',()=>r.u());f.at(-1).confidence='unknown';unknownWords(r,f,23);}
 else if(kind==='vecs'&&version===4){result.game='WF2';result.interpretation='WF1-prefix candidate mapping; four extra words unknown.';field(r,f,'Collision Behaviour Flags (candidate)',()=>r.u());f.at(-1).confidence='candidate';for(const [n,c] of chassis)candidate(r,f,n,c);unknownWords(r,f,4);}
 else if(kind==='vecs' &&version===3){field(r,f,'Collision Behaviour Flags',()=>r.u());floats(r,f,chassis);}
 else throw Error('Unsupported schema '+kind+' v'+version+'; no guessed offsets');
 if(r.p!==bytes.length)throw Error('Unparsed bytes at 0x'+r.p.toString(16)+' ('+(bytes.length-r.p)+' bytes)');result.parsedSize=result.physicsEnd??r.p;if(result.game==='WF2')result.rawHex=Array.from(bytes,x=>x.toString(16).padStart(2,'0')).join(' ');return result;
}
// Create a new raw v0 VESV; never modify input. All offsets and camber = zero.
function zeroVisualSuspension(input){const f=parse(input);if(f.kind!=='vesv'||![0,2].includes(f.version))throw Error('Expected vesv v0 or v2');const b=Uint8Array.from(unpack(input).bytes);b.fill(0,12,36);return b;}
// Keep original lock and ratio bytes, clear only the toe fields in a fresh raw copy.
function zeroSteeringToe(input){const f=parse(input);if(f.kind!=='vest'||f.version!==5)throw Error('Expected vest v5');const b=Uint8Array.from(unpack(input).bytes);b.fill(0,20,28);return b;}
function values(record){return Object.fromEntries(record.fields.map(f=>[f.name,f.value]));}
function shift(T,Tg){let d=T-Tg;if(51.5+d<=0)return NaN;return Math.exp(-8.86*(d-50)/(51.5+d));}
function loadSensitivity(load,power,offset){return offset>0?Math.pow((load+offset)/offset,power):NaN;}
function effectiveRadius(load,radius,spring,nominal,B,D,E){if(spring<=0||nominal<=0)return NaN;let d0=nominal/spring,z=load/nominal;return radius-d0*(D*Math.atan(B*z)+E*z);}
// WF1 Bag Edit reference: the segment parameter is linear in X. The stored
// absolute handle X coordinates are editor geometry, not used in Y evaluation
// for the observed type-1 curves. Endpoint metadata confirms this rule.
function segmentY(a,b,type,t){
 if(type===0)return a.position[1]+(b.position[1]-a.position[1])*t;
 if(type!==1)return NaN;
 let u=1-t;return u**3*a.position[1]+3*u*u*t*a.right[1]+3*u*t*t*b.left[1]+t**3*b.position[1];
}
function evaluateCurve(c,x){
 let k=c.knots;if(!k.length||!Number.isFinite(x)||(c.type!==0&&c.type!==1))return NaN;
 if(x<k[0].position[0])return c.beforeInterp===0?k[0].position[1]:NaN;
 if(x>k[k.length-1].position[0])return c.afterInterp===0?k[k.length-1].position[1]:NaN;
 for(let i=0;i<k.length;i++){
  let a=k[i];if(x===a.position[0])return a.position[1];
  if(i+1<k.length){let b=k[i+1],dx=b.position[0]-a.position[0];if(dx>0&&x>a.position[0]&&x<b.position[0])return segmentY(a,b,c.type,(x-a.position[0])/dx);}
 }
 return NaN;
}
function curvePoints(c,range,steps=100){
 let k=c.knots,pts=[];if(!k.length||(c.type!==0&&c.type!==1))return pts;
 let first=k[0].position,last=k[k.length-1].position;
 if(range[0]<first[0]&&c.beforeInterp===0)pts.push([range[0],first[1]]);
 pts.push(first);
 for(let i=1;i<k.length;i++){let a=k[i-1],b=k[i],dx=b.position[0]-a.position[0];
  if(c.type===0||dx<=0){pts.push(b.position);continue;}
  for(let j=1;j<=steps;j++){let t=j/steps;pts.push([a.position[0]+dx*t,segmentY(a,b,c.type,t)]);}
 }
 if(range[1]>last[0]&&c.afterInterp===0)pts.push([range[1],last[1]]);return pts;
}
const api={parse,unpack,zeroVisualSuspension,zeroSteeringToe,values,shift,loadSensitivity,effectiveRadius,evaluateCurve,curvePoints,segmentY};if(typeof module!=='undefined')module.exports=api;else root.WFReader=api;
})(globalThis);
