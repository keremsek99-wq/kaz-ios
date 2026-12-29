// Tests/fixtures.json üretir: yalnızca kendi yazdığımız mesajlar + motorun Node'daki sonucu.
const fs=require('fs'),p=require('path').join(__dirname,'..');
const kaz=new Function(fs.readFileSync(p+'/Shared/engine.js','utf8')+';return kaz')();
const M=JSON.parse(fs.readFileSync(p+'/Tests/messages.json','utf8'));
fs.writeFileSync(p+'/Tests/fixtures.json',JSON.stringify(M.map(m=>({...m,beklenen:JSON.parse(kaz(m.gonderen,m.metin,m.ayar||''))})),null,1));
console.log(M.length,'mesaj');
