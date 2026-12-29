"""Test sayfasındaki motoru Shared/engine.js dosyasına çıkarır. Tek doğru kaynak: test sayfası.
Kullanım: python3 tools/build_engine.py <test.html>"""
import sys, pathlib
src = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
eng = src.split("/*ENGINE*/")[1].split("/*END*/")[0]
wrap = r'''
// iPhone girişi. opts: {gecenler:[...], kodlar:"Mesajlar"|"İşlemler", kapali:[klasör...]}
function kaz(sender,text,opts){
  const o=opts?JSON.parse(opts):{},r=judge(sender||'',text||'');
  let k=folder(text||'',r),neden=r[2],karar=r[0];
  const s=fold(sender||'').trim(),rakam=s.replace(/\D/g,'').slice(-10);
  const izin=!!s&&(o.gecenler||[]).some(g=>{const f=fold(g).trim(),d=f.replace(/\D/g,'').slice(-10);
    return !!f&&(f===s||(/^[+\d\s()\-]+$/.test(f)&&/^[+\d\s()\-]+$/.test(s)&&d.length>=7&&d===rakam));});
  if(izin&&(k[0]==='Gereksiz'||k[0]==='Promosyonlar')){k=['Mesajlar',''];neden='Bu göndereni sen geçenler listesine ekledin.';if(karar!=='sahte')karar='gecer';}
  if(r[1]==='KOD'&&o.kodlar==='İşlemler')k=['İşlemler',''];
  if((o.kapali||[]).includes(k[0]))k=['Mesajlar',''];
  return JSON.stringify({karar,kural:r[1],neden,klasor:k[0],alt:k[1]});
}
'''
pathlib.Path(__file__).parent.parent.joinpath("Shared/engine.js").write_text("// Otomatik üretildi: tools/build_engine.py. Elle değiştirme.\n" + eng + wrap, encoding="utf-8")
