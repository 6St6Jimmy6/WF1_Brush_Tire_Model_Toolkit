'use strict';
const fs=require('fs'),path=require('path'),R=require('./WF1Reader.js');
try{
 const file=process.argv[2]; if(!file)throw Error('Supply a file path');
 const result=R.parse(fs.readFileSync(file),path.basename(file));
 if(result.kind==='vpdp'&&result.version===0&&result.profileVersion===19){
   const expected=['Stiffness Lat Curve','Stiffness Lon Curve','Sensitivity Camber Lat Curve','Sensitivity Camber Lon Curve'];
   for(const p of result.profiles)for(const n of expected){const c=p.curves[n];if(!c||![0,1].includes(c.type)||!c.knots.length||c.knots.length>64)throw Error(p.name+' / '+n+': unsupported type or knot count (1–64 supported)');for(let i=0;i<c.knots.length;i++){const k=c.knots[i];if([...k.position,...k.left,...k.right].some(v=>!Number.isFinite(v))||(i>0&&k.position[0]<c.knots[i-1].position[0]))throw Error(p.name+' / '+n+': invalid knot data');}}
 } else if(!['vtif','vtir'].includes(result.kind)||result.version!==4)throw Error('Unsupported WF1 format: '+result.kind+' / '+result.version+' / '+result.profileVersion);
 console.log(JSON.stringify(result));
}catch(e){console.error(e.stack||e.message);process.exit(1)}
