// Node'da hızlı denetim: koruma katmanı, sahte mesajlar, kullanıcı kuralları. CI'da da çalışır.
const fs=require('fs'),assert=require('assert'),p=require('path').join(__dirname,'..');
const {kaz,kelimeHatasi,kelimeAdaylari}=new Function(fs.readFileSync(p+'/Shared/engine.js','utf8')+';return{kaz,kelimeHatasi,kelimeAdaylari}')();
const F=JSON.parse(fs.readFileSync(p+'/Tests/messages.json','utf8')),K=(g,m,o)=>JSON.parse(kaz(g,m,o?JSON.stringify(o):''));
const say={};
for(const f of F.filter(f=>f.tur!=='ayar')){
  const r=K(f.gonderen,f.metin),a=f.tur+'/'+(f.alan||'genel');(say[a]??={})[r.klasor]=(say[a][r.klasor]||0)+1;
  if(f.tur==='gercek')assert.notStrictEqual(r.klasor,'Gereksiz',f.metin);
  if(f.tur==='sahte'){assert.strictEqual(r.klasor,'Gereksiz',f.metin);assert.strictEqual(r.koruma,'',f.metin);}
  if(f.tur==='supheli')assert.notStrictEqual(r.klasor,'İşlemler',f.metin);
  if(r.karar==='emin')assert.strictEqual(r.klasor,'Mesajlar',f.metin);
  if(r.kural==='KOD')assert.strictEqual(K(f.gonderen,f.metin,{atGonderen:[f.gonderen],atKelime:kelimeAdaylariListe(f.metin)}).klasor,'Mesajlar',f.metin);
}
function kelimeAdaylariListe(m){return JSON.parse(kelimeAdaylari(m));}
const duz='Yeni sezon perde modellerimiz mağazamızda, bekleriz.',once=K('PERDECI',duz);
assert.notStrictEqual(once.klasor,'Gereksiz');
assert.strictEqual(K('PERDECI',duz,{atKelime:['perde']}).klasor,'Gereksiz');
assert.deepStrictEqual(K('PERDECI',duz,{atKelime:[]}),once);
for(const k of ['','  ','a','ve','abc','1234','kargo','kart hesap','x'.repeat(41)])assert.ok(kelimeHatasi(k),k);
for(const k of ['perde','kupon yeni','Betlife','İNDİRİM'])assert.strictEqual(kelimeHatasi(k),'',k);
console.table(say);console.log('koruma ve kural denetimi geçti:',F.length,'örnek');
