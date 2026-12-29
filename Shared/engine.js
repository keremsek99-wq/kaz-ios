// Kaz kural motoru. Tek doğru kaynak bu dosya; test sayfası tools/test_page.py ile bundan güncellenir.
// Değiştirince: node tools/fixtures.js && node tools/koruma_testi.js
/*ENGINE*/

const INST=[
['Garanti BBVA',['garanti','garantibbva'],['garantibbva.com.tr','garanti.com.tr','bonus.com.tr']],['İş Bankası',['isbank','isbankasi','is bankasi'],['isbank.com.tr']],['Akbank',['akbank'],['akbank.com','akbank.com.tr']],['Yapı Kredi',['yapikredi','yapi kredi','ykb'],['yapikredi.com.tr','ykb.com.tr']],['Ziraat',['ziraat'],['ziraatbank.com.tr','ziraat.com.tr']],['Halkbank',['halkbank'],['halkbank.com.tr']],['VakıfBank',['vakifbank'],['vakifbank.com.tr']],['QNB',['qnb','finansbank'],['qnb.com.tr','qnbfinansbank.com','qnbfinansbank.com.tr']],['Enpara',['enpara'],['enpara.com']],['DenizBank',['denizbank'],['denizbank.com']],['TEB',['teb'],['teb.com.tr']],['ING',['ing'],['ing.com.tr','ingbank.com.tr']],['Kuveyt Türk',['kuveytturk','kuveyt turk'],['kuveytturk.com.tr']],
['PTT',['ptt','pttkargo','ptt kargo','pttavm'],['ptt.gov.tr','pttavm.com']],['Yurtiçi Kargo',['yurtici kargo','yurticikargo','yurtici'],['yurticikargo.com']],['Aras Kargo',['aras kargo','araskargo'],['araskargo.com.tr','aras.la']],['MNG Kargo',['mng kargo','mngkargo','mng'],['mngkargo.com.tr']],['Sürat Kargo',['surat kargo','suratkargo'],['suratkargo.com.tr']],['DHL',['dhl'],['dhl.com','dhl.com.tr','dhlecommerce.com.tr']],['Kolay Gelsin',['kolay gelsin','kolaygelsin'],['kolaygelsin.com','klyglsn.com']],['TurkNet',['turknet'],['turk.net','tnn.li']],['Pegasus',['pegasus','flypgs'],['flypgs.com']],['THY',['thy','turkish airlines','turk hava yollari'],['turkishairlines.com','thy.com']],
['Fibabanka',['fibabanka'],['fibabanka.com.tr']],['Şekerbank',['sekerbank'],['sekerbank.com.tr']],['HSBC',['hsbc'],['hsbc.com.tr']],['Odeabank',['odeabank'],['odeabank.com.tr']],['Alternatif Bank',['alternatifbank','alternatif bank'],['alternatifbank.com.tr']],['Burgan Bank',['burgan'],['burgan.com.tr']],['Anadolubank',['anadolubank'],['anadolubank.com.tr']],
['HepsiJet',['hepsijet'],['hepsijet.com','hpj.im']],['Trendyol',['trendyol','tyexpress'],['trendyol.com','ty.gl']],['Hepsiburada',['hepsiburada'],['hepsiburada.com']],['Getir',['getir'],['getir.com']],
['Turkcell',['turkcell'],['turkcell.com.tr']],['Vodafone',['vodafone'],['vodafone.com.tr']],['Türk Telekom',['turktelekom','turk telekom'],['turktelekom.com.tr','turktelekom.ly']],
['e-Devlet',['e-devlet','edevlet','turkiye.gov'],['turkiye.gov.tr']],['Gelir İdaresi',['gib','gelir idaresi'],['gib.gov.tr']],['TÜVTÜRK',['tuvturk'],['tuvturk.com.tr']],['MHRS',['mhrs'],['mhrs.gov.tr']]
];
const CARD={bonus:'Garanti BBVA',maximum:'İş Bankası',world:'Yapı Kredi',axess:'Akbank',paraf:'Halkbank',cardfinans:'QNB',bankkart:'Ziraat'}; // yalnızca gönderen adı olarak
const KIRIL={а:'a',с:'c',е:'e',о:'o',р:'p',х:'x',у:'y',і:'i',ѕ:'s',в:'b',н:'h',к:'k',м:'m',т:'t'};
const fold=s=>(s||'').normalize('NFKC').toLocaleLowerCase('tr').replace(/[а-яіѕ]/g,c=>KIRIL[c]||c).replace(/[\p{Extended_Pictographic}\u200b-\u200f\ufe0f]/gu,' ').normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/ı/g,'i');
const leet=s=>fold(s).replace(/0/g,'o').replace(/[1!|]/g,'i').replace(/3/g,'e').replace(/[4@]/g,'a').replace(/\$/g,'s').replace(/\b(?:[a-z][\s.\-_*]){2,}[a-z]\b/g,m=>m.replace(/[^a-z]/g,''));
const TLD='com|net|org|tr|info|biz|xyz|top|online|site|shop|club|link|live|app|icu|vip|pro|me|co|io|cc|ly|gl|gd|to|click|store|bet|casino|win|fun|life|world|space|help|support|vu|ws|pw|tk|cfd|sbs|cyou|buzz|rest|bond|example';
// "Siparişiniz hazır.Site üzerinden": noktadan sonra boşluk unutulmuş, adres değil
const links=s=>[...fold((s||'').replace(/([a-zçğıöşü]*[çğıöşü][a-zçğıöşü]*)\.(?=[A-ZÇĞİÖŞÜ][a-zçğıöşü]+ )/g,'$1. ')).matchAll(new RegExp('(https?://)?((?:[a-z0-9-]+\\.)+[a-z]{2,})(?=[/:?\\s,;!)]|\\.?$|\\.\\s)','g'))].filter(m=>m[1]||new RegExp('\\.('+TLD+')$').test(m[2])).map(m=>m[2]);
const word=(t,w)=>new RegExp('(^|[^a-z0-9])'+w.replace(/[.\-]/g,'\\$&')+'(?=$|[^a-z0-9])').test(t);
const hits=(t,re)=>new Set(t.match(re)||[]).size;
const BETOK=/^(sohbet|diyabet|tibet|alfabet|elizabet|nobet|muhabbet|serbet|rekabet|musibet|gurbet|ebet|isabet|nispet|kisbet|rutubet|mahabet|cebet|akibet|ilelebet|gumbet|ziraatbet)$/;
const KOTUTLD=/\.(top|xyz|site|online|click|live|shop|info|link|icu|club|vip|store|fun|life|world|space|win|buzz|cfd|sbs|cyou|rest|bond|help|support|vu|ws|pw|tk)$/;
const resmiAdres=h=>INST.some(i=>i[2].some(d=>h===d||h.endsWith('.'+d)))||/\.(gov|edu|pol|bel|k12)\.tr$/.test(h);
// Kurum adını taşıyan ama kurumun olmayan adres: ptt-teslimat.top, garanti-iptal.info
const taklitAdres=h=>!resmiAdres(h)&&INST.some(i=>i[1].some(a=>{const k=a.replace(/\s/g,'');return k.length>=3&&(h.split(/[.\-]/).includes(k)||k.length>=6&&h.includes(k));}));
const telefonMu=s=>/^\+?[\d\s()\-]+$/.test(s)&&s.replace(/\D/g,'').length>=10;
// Mesajla şifre, kod, kart ya da kimlik bilgisi isteyen cümle. Kuryeye söylenen teslimat kodu hariç.
const bilgiIster=t=>!/(kurye|teslimat kod|gorevli|\b\d{4} ?['’]? ?(e|a|ye|ya) (sms |ucretsiz )?gonder)/.test(t)&&t.split(/[.!?;]\s/).some(c=>!/(paylasma|vermeyin|gondermeyin|iletmeyin|soylemeyin|istemez|istemeyiz)/.test(c)
  &&/(\bkod(u|unu|unuzu)\b|\bsifre(yi|ni|nizi)\b|cvv|kart (bilgi|numara|no\b)\w*|son kullanma tarih\w*|kimlik (no|numara)\w*)/.test(c)&&/\b(gonder|ilet|oku|yaz|soyle|paylas|bildir)(in|yin|un|yun|iniz|yiniz|unuz|yunuz)\b/.test(c));

// KORUMA KATMANI: somut kanıtı olan gerçek mesaj türü. Bunlar Gereksiz'e gitmez.
// Tanınmayan link ya da bilgi isteme varsa koruma yoktur; gönderen adı tek başına kanıt sayılmaz.
function koruma(sender,text){
  const t=fold(text),s=fold(sender).trim();
  const isyeri=/\d{4} ile biten/.test(t)&&/(harcama|provizyon|islem|odeme)\w* [^.]{0,40}(yapildi|yapilmis|yaptiniz|alinmis|gerceklesti|gerceklesmis)|provizyon alin/.test(t)&&!/(https?:|www\.|tikla|giris|iptal icin|itiraz|onayla|\/)/.test(t);
  if(links(text).some(h=>!resmiAdres(h)&&!(isyeri&&!taklitAdres(h)&&!KOTUTLD.test(h)))||bilgiIster(t))return'';
  // Kart harcamasında geçen "NESINE.COM işyerinde" link değil, işyeri adıdır
  const vaat=/(bonus|freebet|free ?spin|cevrim|deneme bonus|hediye|bedava|kazandin)/.test(t);
  const para=/\d[\d.,]* ?(tl|try|usd|eur)\b/.test(t),tarih=/(\d{1,2}[.\/]\d{1,2}([.\/]\d{2,4})?|\d{1,2}[:.]\d{2}|\bbugun\b|\byarin\b)/.test(t);
  if(!vaat&&(/(\bkod|sifre|parola|\bpin\b|token)/.test(t)&&/(^|[^\d.,])(\d{4,8}|\d{3}[- ]\d{3})(?![\d,]|\.\d| ?tl)/.test(t)&&/(dogrulama|onay|giris|tek kullanim|paylas|secure|aktivasyon|teslimat|whatsapp|instagram|google|token|\bkod\w* ?:|\bpin\b)/.test(t)
    ||/kod\w* ?: ?(?=[a-z0-9]*\d)(?=[a-z0-9]*[a-z])[a-z0-9]{5,8}\b/.test(t)))return'kod';
  if(!vaat&&/(\d{4} ile biten|\*{2,} ?\d{3,4}|son (4|dort) hane)/.test(t)&&/(harcama|islem|iade|provizyon|cekim|ekstre|havale|eft|fast|odeme)/.test(t)&&!/(hukuk|uzlas|dosya|savci|evrak|icra)/.test(t))return'banka';
  if(!vaat&&para&&/hesabini?z(a|dan)\b/.test(t)&&/(bakiye\w* ?:|havale|\beft\b|\bfast\b|tahsil edil|virman)/.test(t)&&!/(uye|oyna|bahis|casino|site|giris)/.test(t))return'banka';
  if(/(takip|gonderi|siparis|barkod|kargo)\w*/.test(t)&&/(^|[^\d+])(?!0|90\d|444|850)(\d{8,}|[a-z]{2}\d{8,}|1z\w{12,})/.test(t)&&/(teslim|dagitim|yola cik|sube|kurye|gumruk|hazirlan|iade edil|kargoya)/.test(t)&&!/(icra|dava|savci|yasal islem|hukuk)/.test(t))return'kargo';
  if(/(\bpnr\b|(randevu|bilet|ucus|muayene|rezervasyon)\w*)/.test(t)&&tarih&&!/(uzlas|arabulu|icra|dava|dosya)/.test(t)&&!vaat)return'randevu';
  if(/(tahlil|recete|protokol no)/.test(t)&&!vaat&&/(sonuc|hazir|cikti|ilac)/.test(t))return'randevu';
  if(/(fatura|aidat borc|tesisat no|abone no|sozlesme hesap)\w*/.test(t)&&para&&/(son odeme|donem|odenmemis|tesisat|abone)/.test(t)&&!/(icra|avukat|hukuk|dava|iade)/.test(t))return'fatura';
  if(/(internet|paket|tarife|\bhat|kota)\w*/.test(t)&&/(\d ?(gb|dk|mb)\b[^.]{0,40}(kullan|kald|bit|tuket|tanimlan)|yuklenmistir|ariza kayd|kalan \d)/.test(t)&&!vaat)return'operator';
  if(!telefonMu(s)&&/^(uyap|adalet|sgk|gib|mhrs|afad|egm|nvi|e-?devlet|icra dairesi|vergi daire)/.test(s)&&!/\b0[258]\d{2} ?\d{3}/.test(t))return'kamu';
  return'';
}
const KORUMAAD={kod:'doğrulama kodu',banka:'banka işlemi',kargo:'kargo takibi',randevu:'randevu ya da bilet',fatura:'fatura',operator:'operatör bilgisi',kamu:'kamu bildirimi'};
// Son söz koruma katmanında: ısırma kararı korunan bir türe denk gelirse mesaj ana kutuda kalır.
function judge(sender,text){
  const r=kurallar(sender,text),k=koruma(sender,text);
  if(k&&(r[0]==='bahis'||r[0]==='sahte'||r[1]==='CINSEL')){
    if(k==='kod')return['gecer','KOD','Doğrulama kodu, hep geçer.',k];
    return['emin','KORUMA','Gerçek bir '+KORUMAAD[k]+' mesajına benziyor, o yüzden ısırmadım. Şüphen varsa kurumu kendin ara.',k];
  }
  return[r[0],r[1],r[2],k];
}
function kurallar(sender,text){
  const s=fold(sender).trim(),t=fold(text),L=leet(text+' '+sender),u=links(text);
  const byS=s&&!/^\+?[\d\s()]+$/.test(s)?INST.find(i=>i[1].some(a=>a.length<4?word(s,a):s.replace(/\s/g,'').includes(a.replace(/\s/g,'')))||(CARD[s]&&INST.find(i=>i[0]===CARD[s]))):null;
  const byT=INST.find(i=>i[1].some(a=>word(t,a)));
  const inst=byS||byT,nm=inst&&inst[0];
  const official=resmiAdres;
  const foreign=u.filter(h=>!official(h)),fl=foreign[0];
  const strong=hits(L,/\b(bahis|bahsin|kumar|\w*casino|casi\w*pop|kasino|rulet|jackpot|freebet|freespin|free spin|bonanza|sweet bonanza|aviator|deneme bonusu|iddaa|kacak bahis|cevrimsiz|canli bahis|yatirim bonusu|hosgeldin bonusu|hos geldin bonusu)/g)
    +((fl||/(\d ?tl|bonus|oran|cekim|yatir|giris|uye|kazan|freebet|spor)/.test(t))&&L.match(/[a-z0-9]*bet\d*\b/g)||[]).filter(w=>w.length>4&&!BETOK.test(w)).length+u.filter(h=>/bet|casino|slot|bahis/.test(h)&&!official(h)).length;
  const slot=/\bslot(lar)?\b/.test(L)&&(fl||/(bonus|spin|\d ?tl|kazan|oyna|site)/.test(L));
  if(slot&&!byS)return['bahis','SLOT','Slot oyunu reklamı.'];
  if(!byS){
    const kesin=hits(L,/(ayni site|farkli isim|isim farkli|cekim (ver|yap)\b|ekstra kod|kktc lisans\w*|bonuslar\w*|oynamaya|\buyemiz)/g);
    const para=hits(t,/(\d ?tl|nakit|bedaa*va|hesabini?z?d?a|limit\w*|havale|sifre\w* gir)/g);
    if((kesin&&para>=2)||(kesin>=1&&para&&fl))return['bahis','BAHIS3','Hesabında para var deyip siteye çekiyor, bahis kalıbı.'];
    if(/kredi/.test(t)&&/(kefilsiz|sicil\w* bak|kara liste|evraksiz|kkb.{0,6} takil|belgesiz)/.test(t))return['sahte','KREDI','Kefilsiz, sicile bakmadan kredi vaadi: yasa dışı kredi kalıbı.'];
    if(/(garantili kazanc|garanti kazanc|gunluk %|hisse oneri|borsa vip|vip grub|sinyal|pasif gelir)/.test(t)&&/(grup|grub|t\.me|whatsapp|telegram|katil)/.test(t))return['sahte','YATIRIM','Garantili kazanç vaadiyle gruba çağırıyor.'];
    if(/(\bevden|\bgunde|gunluk|begen\w*|ek is|ek gelir|gorev basi)/.test(t)&&/kazan/.test(t)&&/\d ?tl/.test(t)&&/(calis|begen|gorev|whatsapp|wa\.me|t\.me)/.test(t))return['sahte','IS','Kolay para vaat eden sahte iş ilanı kalıbı.'];
  }
  const mild=hits(L,/\b(bonus|kazandin|sans|spin|cevrim|hediye bakiye|yatirimsiz|jeton)/g);
  // işlem kanıtı: somut kart sonu, takip/abone no, PNR, gerçekleşmiş işlem
  const kanit=/(ile biten|\bpnr\b|takip no|no'?lu (kargo|gonder|siparis|fatura)|(^|[^\d+])(?!0|5\d{9}|90|444|850)\d{7,}(?!\d)|asgari (odeme|varlik)|son odeme tarihi|ekstre|temassiz teslim|teslim (ettik|edilecek|edildi|edilmistir)|isleminizden|faturaniz(a| \d| bulunuyor)|biletiniz|siparis no|bakiyeniz|cekim yapil|harcama yapil|provizyon|randevunuz)/.test(t);
  const uyari=/(bahis|kumar|sans oyun)/.test(t)&&/(reddedil|yasa ?disi|suc(tur|u| )|yasak|kanun)/.test(t)&&!fl;
  if(strong&&!uyari&&!(byS&&!fl))return['bahis','BAHIS','Bahis veya kumar mesajı.'];
  // kısa/yabancı link + bedava para dili
  const kisa=/(cutt\.ly|tinyurl\.com|bit\.ly|\bt\.ly|t2m\.(io|co)|\bt\.me|is\.gd|kisalt\.|rebrand\.ly|shorturl|egelink|\.vip\b|\.xyz\b|\.top\b)/.test(t);
  const para=hits(t,/(\d ?(tl|try|dolar|bin)\b[^.!?]{0,40}(bedava|nakit|hediye|hesab|al\b|kazan|yatir|yap\b|deneme)|\b(bedava|sartsiz|kuralsiz|belgesiz)\b|sart (kural |kosul )?yok|yatir\w* \d|\brtp\b|\d+ ?fs\b|cevir ve cek|anlik cekim|cekim (garanti|ver|yap|guvence|panel)|(sinirsiz|limitsiz) (cekim|kazanc)|tek (aktif )?site|havale ile (min|\d)|min\.? \d+ ?(tl|try)|yatirim (aktif|alan|alabilen)|b.?nus|kodu? (yaz|gir)|sende (kazan|yaz)|sans(ini|a|i)\b|yatirimlar)/g);
  if(!kanit&&!byS&&!uyari&&kisa&&para>=2)return['bahis','BEDAVA','Kısa link ve bedava para vaadi bir arada. Bahis reklamı kalıbı.'];
  if(!byS&&/(viagra|cialis|ereksiyon|geciktirici|penis|azdirici|cinsel performans|performans set)/.test(t))return['reklam','CINSEL','İzinsiz ilaç/ürün reklamı.'];
  if(!byS&&!inst&&!kanit&&/kazandini?z/.test(t)&&/(aray|cagri at)/.test(t)&&/(hediye|ucretsiz|bedava|firsat|takim|iphone)/.test(t))return['sahte','ODUL','Katılmadığın bir çekilişten ödül çıkmaz.'];
  if(mild>=2&&!kanit&&!byS&&!(byT&&!fl))return['bahis','BAHIS2','Bonus vaadi var, göndereni tanımıyorum.'];
  // sahte hukuk bürosu: konu + büro + baskı + "ara"
  const resmi=byS||/^(uyap|adalet|adalet bakanligi|icra dairesi)/.test(s)||(u.length&&!fl);
  if(!resmi&&!/(kredi|abonelik|uyelik|is) basvuru/.test(t)){
    const konu=hits(t,/(dosya(niz|nin|niza|si|da)\w*|\bevrak\w*|\bbelge(niz|leri)\w*|\binfaz\w*|cezai (islem|yaptirim)|tebligat\w*|sorusturma\w*|uzlas\w*|arabulu\w*|\bceza(i|niz| )|\bdava\w*|\bifade\w* sure\w*|haciz\w*|\bicra\w*|yasal sure\w*|karar oncesi|savcili\w*|\badli\b|yasal islem|yakalama karar\w*|hukuk(i|sal) (islem|surec|takip)\w*|basvuru kayd\w*)/g);
    const buro=/(hukuk|\bh\. ?b\b|\bhb\b|\bav\.|avukat|(uzlas\w*|arabulu\w*|danismanlik|haciz|icra) (ve \w+ )?(buro|birim|ofis)\w*|birimimize|buromuza)/.test(t);
    const baski=/(son (onay|islem|uzlas\w*)? ?gun|sure\w* (sona|son|dol|gec)|magdur\w*|acil(en)?\b|ivedi|isleme alin|aksi (halde|takdirde)|devredil|sonuclan|baslatil|dusmemesi|ulastirilamam|iletilemem|teslim edilemem|bitmis|sevk edil|saglanamam)/.test(t);
    const ara=/(\baray|\birtibat|iletisim|\bulas(in|iniz|abilir|mak)|donus (yap|sagla)|basvurunuz|0\d{9}|0\d{3} \d{3}|0\d{5,}\*)/.test(t);
    if(konu&&fl&&/(dosya|tebligat|icra|haciz|dava|sorusturma|savci)/.test(t))return['sahte','HUKUKLINK','Hukuki bir konuyla korkutup '+fl+' adresine yolluyor. Resmî tebligat e-Devlet ve UYAP’tan gelir.'];
    const p=Math.min(konu,2)+buro+baski+ara;
    const guclu=/(dosya|tebligat|uzlas|arabulu|icra|haciz|savci|\bdava|sorusturma|infaz|evrak|belge|ifade\w* sure|hukuk|yasal sure|karar oncesi)/.test(t);
    if(konu&&guclu&&(p>=3&&(buro||ara)||baski&&/(uzlas|arabulu|ceza dosya|infaz|tebligat\w* (iliskin|dair|sure))/.test(t)))return['sahte','HUKUK','Sahte hukuk bürosu kalıbı: dosya, süre baskısı ve “hemen ara”. Gerçek dosyan varsa e-Devlet ve UYAP’ta görünür.'];
    if(konu&&p>=2&&/(dosya|tebligat|uzlas|arabulu|icra|haciz|savci|dava|sorusturma)/.test(t))return['emin','HUKUK2','Hukuki bir konudan söz ediyor, göndereni tanımıyorum. Numarayı arama, e-Devlet ya da UYAP’tan bak.'];
  }
  if(!byS&&/(baglantiya tikla|linke tikla|linkten|asagidaki (link|baglanti))/.test(t)&&/(iade|bloke|kilit|askiya|dogrula|hak kazan|odul|guncelle)/.test(t))return['sahte','TIKLA','Para ya da hesap bahanesiyle linke tıklatmak istiyor.'];
  if(!byS&&/imei/.test(t)&&/(klon|kapatil)/.test(t))return['sahte','IMEI','Telefonun kapatılacak diye korkutuyor. IMEI durumunu e-Devlet’ten sorgula.'];
  if(!byS&&/tahkikat/.test(t))return['sahte','TAHKIKAT','Hakkında soruşturma var diye korkutuyor. Resmî işlem WhatsApp’tan yürütülmez.'];
  if(!byS&&!kanit&&(fl||!u.length)){
    if(/(karayollari|\bkgm\b|otoyol|\bhgs\b|\bogs\b|gecis (ucret|odeme|ihlal|borc))/.test(t)&&/(ihlal|gecik|odenmem|tamamlanmam|yasal islem|ek ucret|aksi (halde|takdirde)|hemen ode|borc\w* (var|bulun)|islenmedi)/.test(t))return['sahte','HGS','Sahte geçiş borcu kalıbı. Borcunu yalnızca e-Devlet, PTT ya da KGM’den sorgula.'];
    if(/adres\w*/.test(t)&&/(hatali|eksik)/.test(t)&&/(duzelt|guncelle|saat icinde|onayla)/.test(t))return['sahte','ADRES','Adresin hatalı deyip bilgi girdirmek istiyor. Kargonu şirketin uygulamasından sorgula.'];
    if(/(siparis|gonderi|teslimat|kargo)/.test(t)&&/(bilgilerinizi (dogrula|onayla)|iadeyi onlemek)/.test(t))return['sahte','TESLIMAT','Teslimat bahanesiyle bilgi istiyor.'];
    if(/magdur\w*/.test(t)&&/(aray|arama yap|ulas|irtibat|iletisim|donus)/.test(t))return['sahte','MAGDUR','Ne olduğunu söylemeden “mağdur olmamak için ara” diyor.'];
    if(/(sigorta|police)/.test(t)&&/(iade|geri odeme|alacag)/.test(t))return['sahte','SIGORTA','Sigorta iadesi vaadi, yaygın bir dolandırıcılık.'];
    if(/tarafini?z/.test(t)&&/(sure\w* dol|surec\w* sona|gun icinde tarafimiza)/.test(t)&&/(aray|ulas|iletisim|irtibat|gorusme)/.test(t))return['sahte','SUREC','Belirsiz bir süreçten söz edip kendini aratıyor.'];
  }
  if(!byS&&bilgiIster(t)&&(/(hesab|kart|banka|iptal|bloke|guvenlik|kargo|iade|transfer|giris)/.test(t)))return['sahte','BILGIISTE','Şifre, kod ya da kart bilgisi istiyor. Hiçbir kurum bunu mesajla istemez.'];
  const tel=/(\baray(in|iniz)|iletisim ?:|\bulasin|irtibat|0\d{3} ?\d{3} ?\d{2})/.test(t);
  if(!byS&&/(iade(niz|si)|geri odeme\w*|yardimi?\b)/.test(t)&&/(son gun|aksi halde|kesinti yap|son saat)/.test(t)&&tel)return['sahte','IADE','İade var deyip süre baskısıyla kendini aratıyor.'];
  if(!byS&&/kart\w* (bilgi\w*|numara\w*)[^.]{0,30}(\bat(in|iniz)\b|gonder(in|iniz)|\byaz(in|iniz)|\bilet(in|iniz))/.test(t)&&!/(paylasma|gondermeyin|vermeyin)/.test(t))return['sahte','KART','Kart bilgini istiyor. Banka bunu mesajla istemez.'];
  if(!byS&&/(usdt|usd|btc|bakiye)/.test(t)&&/sifre ?:/.test(t)&&/(hesap|kullanici)/.test(t))return['sahte','CUZDAN','Sahte kripto cüzdanı yemi: şifreyi verip seni siteye çekiyor.'];
  if(!byS&&/kargo/.test(t)&&/(teslim alinma|almadi)/.test(t)&&/(icra|ceza|yasal islem|dava)/.test(t))return['sahte','KARGOCEZA','Alınmayan kargo için ceza ya da icra tehdidi.'];
  if(!byS&&/masak/.test(t)&&/(kilit|bloke|askiya|aktivasyon|dondur)/.test(t))return['sahte','MASAK','MASAK adıyla hesabını kilitlemekle korkutuyor.'];
  const ad=hits(t,/(indirim\w*|kampanya\w*|firsat\w*|kupon\w*|hediye\w*|sepette|%\s?\d+|\d+\s?%|magaza\w*|kacirma\w*|bedava|sadece|taksit\w*|uzeri|ozel teklif|hemen al\w*|\d al \d ode|avantaj\w*|sezon\w*|bekliyor|davetlisiniz|acilis\w*|satista|tl.?ye|yerine|kutlar\w*|kutlu olsun)/g)
    +2*/(\bret\b|iptal icin|sms (almak )?istemi|almak istemi|smsiptal|yaz(ip)?[ ,]+\d{4}|\d{4}.{0,4} (gonder|sms|mesaj)|\bred icin)/.test(t);
  const kamp=ad>=3&&!/(askiya|bloke|haciz|icra\w*|iade|dogrula|eksik|gumruk|ceza|kapatil|edileme|hak kazan|destek|guncelle|supheli|borc|vergi|basvuru)/.test(t);
  const lure=hits(t,/(adres\w*|eksik|teslim edileme\w*|askiya|bloke|guncelle\w*|son gun|son saat|son odeme|odeme yap\w*|odeyin\w*|oden\w*|borc\w*|icra\w*|haciz|dogrula(?!ma)\w*|iade\w*|hak kazan\w*|onayla\w*|kapatil\w*|ceza\w*|gumruk|basvuru\w*|destek odeme\w*|supheli|zam fark\w*|yatirilmis\w*|prim\w*)/g);
  const topic=/(kargo|paket|gonderi|hgs|ogs|trafik ceza|e-devlet|vergi|sgk|emekli|maas|icra|banka|kart|aidat iade|mahkeme|dava)/.test(t);
  const kotu=foreign.find(h=>taklitAdres(h)||KOTUTLD.test(h));
  const lure2=lure||/((?<!sms )(?<!iletisim )iptal icin|tiklayin|kesinti yap|silinecek|itiraz|kart bilgi|kimlik numara|giris yapin)/.test(t);
  if(kotu&&taklitAdres(kotu)&&KOTUTLD.test(kotu))return['sahte','SAHTEADRES','Kurum adını taklit eden bir adrese yolluyor: '+kotu+'.'];
  if(kotu&&lure2&&!kamp&&(taklitAdres(kotu)||inst||topic||/(elektrik|dogal ?gaz|fatura|hattiniz|hesab|randevu|yardim\w* basvuru)/.test(t)))return['sahte','SAHTEADRES',taklitAdres(kotu)?'Kurum adını taklit eden bir adrese yolluyor: '+kotu+'.':'Acele ettirip güvenilmez bir adrese yolluyor: '+kotu+'.'];
  if(fl&&lure&&kanit)return['emin','ISLEMLINK','Gerçek bir işleme benziyor ama linki tanımıyorum: '+fl+'. Kurumun kendi uygulamasından bak.'];
  if(fl&&lure&&inst&&!kamp)return['sahte','TAKLIT',nm+' adını kullanıyor ama link '+fl+' adresine gidiyor.'];
  const kurye=/(geliyoruz|kurye|paketle|teslim alaca)/.test(t)&&!/(odeyin|ode |odeme|guncelle|eksik)/.test(t);
  if(fl&&lure&&topic&&!kurye&&!kamp)return['sahte','SAHTELINK','Acele ettiriyor ve link tanımadığım '+fl+' adresine gidiyor.'];
  if(!fl&&(koruma(sender,text)==='kod'||/(kod|sifre|parola|dogrulama)/.test(t)&&/(^|\D)\d{4,8}(\D|$)/.test(t)))return['gecer','KOD','Doğrulama kodu, hep geçer.'];
  const tx=/(kargonuz|siparis\w*|harcama|hesabiniza|hesabinizdan|randevu\w*|faturaniz|dagitim|teslim|ekstre\w*|isleminiz|islem yap|kartiniz|havale|eft|fast|bakiye|muayene|tahlil|rezervasyon|basvurunuz\w*|talebini\w*|iadeni\w*|reddedil\w*|iptal edil\w*|degerlendir\w*|alinamamakta\w*|almamakta\w*|sona erdi|tanimlan\w*|yuklen\w*|yapilandir\w*|hesabini\w*|\w*(kazandin\w*) )/.test(t+' ');
  if(ad>=3&&(!tx||ad>=5)&&!/^bilgilendirme/.test(t)&&!(kanit&&ad<6)){
    if(inst&&!fl)return['gecer','KURUMREKLAM',nm+' reklamı. Tanıdık kurumu ısırmam, istersen reklamını ayrıca kapatırsın.'];
    return['reklam','REKLAM','Toplu reklam.'];
  }
  if(!byS&&/cekilis/.test(t)&&/kazandin/.test(t))return['emin','CEKILIS','Çekiliş kazandığını söylüyor. Katılmadıysan sahtedir, para ya da bilgi verme.'];
  if(!fl&&/(icra|haciz|mahkeme|dava|savci)/.test(t)&&!byS)return['emin','BORC','Göndereni tanımıyorum ve borç, dava gibi bir konu var. Verdiği numarayı arama, kurumu kendin bul.'];
  if(!byS&&!fl&&/\bkod\w*\b/.test(t)&&/(whatsapp|yanlislikla|dogrulama)/.test(t)&&/kod\w* (bana|bize) (yaz|at|gonder|ilet|soyle)(?!ma)/.test(t))return['sahte','KODISTE','Telefonuna gelen kodu istiyor. Verirsen hesabını ele geçirir.'];
  if(s&&!byS&&byT&&!fl&&/(siz degilseniz|size ait degilse|iptal)/.test(t)&&/\b0[258]\d{2} ?\d{3}/.test(t))return['emin','NUMARA','Kurum adına yazıyor ama göndereni o kurum değil. Verdiği numarayı arama, kurumu kendin bul.'];
  if(telefonMu(s)&&!fl&&(byT||/(ile biten|hesabini?z(a|dan)\b)/.test(t)))return['emin','NUMARA','Kurum adına yazıyor ama sıradan bir telefon numarasından gelmiş. Verdiği numarayı arama, kurumu kendin bul.'];
  if(inst&&!fl)return['gecer','TANIDIK',nm+(u.length?' ve link kendi sitesi.':' adı geçiyor, şüpheli bir şey yok.')];
  // Gönderenin kendi sitesi: adı mesajda ya da gönderende geçen, sıradan uzantılı adres
  const kendi=h=>/\.(com|net|org)(\.tr)?$/.test(h)&&!taklitAdres(h)&&(m=>m.length>=5&&!/-/.test(m)&&(word(t.replace(/https?:\S+|\S+\.(com|net|org)\S*/g,' '),m)||s.replace(/\s/g,'').includes(m)))(h.replace(/\.(com|net|org)(\.tr)?$/,'').split('.').pop());
  if(fl&&kanit&&foreign.every(h=>kendi(h)))return['gecer','KENDI','Link gönderenin kendi sitesine benziyor: '+fl+'.'];
  if(fl&&folder(text,['gecer','SADE'])[0]==='Promosyonlar')return['reklam','REKLAMLINK','Reklama benziyor. Linki tanımıyorum: '+fl+'.'];
  if(fl)return['emin','LINK','Linki tanımıyorum: '+fl+'. Açmadan önce göndereni doğrula.'];
  return['gecer','SADE','Şüpheli bir şey görmedim.'];
}
// Klasör: iPhone Mesajlar'daki karşılığı. Kararsız kalınan her şey ana gelen kutusunda kalır.
function folder(text,r){
  const t=fold(text),v=r[0],c=r[1];
  if(v==='bahis'||v==='sahte'||c==='CINSEL')return['Gereksiz',''];
  if(v==='reklam'||c==='KURUMREKLAM')return['Promosyonlar',''];
  if(c==='KOD')return['Mesajlar',''];
  if(v==='emin')return['Mesajlar',''];
  const uyar=/(itibar etme|dolandiric|paylasmayin|supheli|sahte|guvenliginiz|bilginiz disinda|^bilgilendirme|itibaren[^.]{0,80}(ucret|oran|kosul|guncellen)|uygulanacak ucret|onaylamiyorsan)/.test(t);
  if(uyar)return['Mesajlar',''];
  const no=/(\d{4,}|\d[.,]?\d* ?(tl|try|gb|dk)\b|\d{1,2}[.:\/]\d{2})/.test(t);
  const F=[
   ['Siparişler',/(kargonuz|kargon\b|gonderiniz|siparisini?z?\b|kuryeniz|siparis no|takip no|teslimat|dagitima? cik|kurye|(kargo|gonderi)\w*[^.]{0,60}teslim|teslim (edildi|edilmistir|edilecek|ettik)|subemizden teslim|iade talebiniz)/],
   ['Hatırlatmalar',/(randevu\w*|\bpnr\b|biletiniz|ucusunuz|rezervasyonunuz|check-?in|muayene\w*|tahlil sonuc|seferiniz)/],
   ['Operatör',/(\d ?(gb|dk|sms)\b[^.]{0,60}(kullan|kald|bit|tuket|tanimlan|yuklen)|(paketiniz|tarifeniz|hattiniz|kotaniz|numarali hizmet)\w*|(internet|fatura)\w*[^.]{0,40}(turkcell|vodafone|turk telekom|turknet)|arıza kayd|ariza kayd)/],
   ['Finans',/(ile biten|hesabini?z(a|dan)\b|harcama|ekstre|asgari odeme|\b(eft|havale|fast)\b[^.]{0,40}(gonder|gercek|yapil|geldi|gelen|alic)|kartiniz\w*|kredi karti\w* (borc|odeme|ile)|son odeme|faturaniz|otomatik odeme|provizyon|tahsil edil|cekim yapil|para transferi|islem referans|kredi(niz|si)\w*[^.]{0,30}(vade|taksit)|\w*kredinizin|ode[mn]\w* (alin|gercekles)|odemeniz (alin|gercek))/],
   ['Kamu',/(e-?devlet|\bsgk\b|vergi dairesi|\bgib\b|uyap|belediye\w*[^.]{0,40}(borc|basvuru)|nufus mudur|\bafad\b|\bmhrs\b)/]];
  const ad=hits(t,/(indirim\w*|kampanya\w*|firsat\w*|kupon\w*|hediye\w*|sepette|%\s?\d+|\d+\s?%|kacirma\w*|bedava|avantaj\w*|hemen al\b|davetlisiniz|kazan(in|ma|din|iyor)\w*|ozel (teklif|fiyat)|kesfet\w*|varan|sezon\w*|ucretsiz)/g);
  const red=/(\bret\b|\bred\b|iptal icin|smsiptal|sms (almak )?istemi|almak istemi|mersis|yaz(ip)?[ ,]+\d{4}|\d{4}.{0,4} gonder)/.test(t);
  const olmus=/(yuklenmistir|yapilmistir|gerceklesti|gerceklesmistir|aktarildi|gecmistir|yaptiniz|teslim edil|yola cik|alinmistir|onaylandi|olusturul|kesilen)/.test(t);
  const davet=hits(t,/(uzeri\w*|ekstra|toplam\w* \d+ ?tl|yapacagin\w*|alisverisin\w*|yaz\w* \w*[^.]{0,30}\d{4}|son gun|\bpuan\w*|\bmil\b|bonus ?!|katil\w*|yararlan\w*|ister misin\w*|sadece|tasarruf|hemen|\w*puan)/g);
  const f=F.find(x=>x[1].test(t));
  if(!f&&/(kalan (puan|bakiye)|puan\w* [^.]{0,40}silin|uyelig\w* iptal ettin)/.test(t))return['Mesajlar',''];
  if(f&&!olmus&&(davet>=2||ad>=2||davet&&ad))return['Promosyonlar',''];
  if(f&&(no||c==='TANIDIK'||f[0]==='Finans'&&olmus)&&ad+(red?1:0)<3)return['İşlemler',f[0]];
  if(!f&&(ad>=2||ad&&(red||davet)||davet>=3)||f&&ad+(red?1:0)>=3)return['Promosyonlar',''];
  return['Mesajlar',''];
}

/*END*/

// ---- iPhone girişi ----
// opts: {gecenler:[gönderen], gecKelime:[kelime], atGonderen:[gönderen], atKelime:[kelime], kodlar:"Mesajlar"|"İşlemler", kapali:[klasör]}
const GENEL=new Set('merhaba sayin icin mesaj mesaji mesajiniz mesajlar kargo kargonuz banka bankasi bankaniz hesap hesabiniz hesabiniza hesabinizdan kart kartiniz kartinizla sifre sifreniz kodu kodunuz dogrulama onay siparis siparisiniz fatura faturaniz odeme odemeniz randevu randevunuz tarihi tarihinde tarih saat bugun yarin islem isleminiz teslim gonderi gonderiniz takip bilgi bilgilendirme detay musteri musterimiz degerli lutfen olarak edilmistir edilecektir yapilmistir bulunmaktadir uzerinden https http html sizin size kadar daha ile veya'.split(' '));
const duzKelime=k=>fold(k).replace(/\s+/g,' ').trim();
// Boş dize: uygun. Değilse nedenini söyler.
function kelimeHatasi(k){
  const d=duzKelime(k),h=d.replace(/[^a-z0-9]/g,'');
  if(!h)return'Bir kelime yaz.';
  if(h.length<4)return'En az 4 harf olmalı. Kısa kelimeler alakasız mesajları da yakalar.';
  if(d.length>40)return'En fazla 40 karakter olabilir.';
  if(/^\d+$/.test(h)&&h.length<7)return'Kısa sayılar kural olamaz.';
  if(d.split(' ').every(w=>GENEL.has(w)||w.length<4))return'Bu kelime çok genel, gerçek mesajları da yakalar.';
  return'';
}
const kelimeVar=(t,k)=>{const d=duzKelime(k);return !kelimeHatasi(k)&&new RegExp('(^|[^a-z0-9])'+d.replace(/[^a-z0-9 ]/g,'\\$&').replace(/ /g,'\\s+')).test(t);};
// Kullanıcıya kural önerisi olarak gösterilecek kelimeler
function kelimeAdaylari(text){
  const g=new Set(),l=[];
  for(const w of (text||'').normalize('NFC').match(/[\p{L}\d][\p{L}\d.\-]*[\p{L}\d]/gu)||[]){const d=duzKelime(w);if(g.has(d)||/^[\d.\-]+$/.test(d)||kelimeHatasi(w))continue;g.add(d);l.push(w);}
  return JSON.stringify(l.slice(0,24));
}
const ayniGonderen=(g,s)=>{const f=fold(g).trim(),d=f.replace(/\D/g,'').slice(-10),num=/^[+\d\s()\-]+$/;
  return !!f&&!!s&&(f===s||(num.test(f)&&num.test(s)&&d.length>=7&&d===s.replace(/\D/g,'').slice(-10)));};
// Öncelik: 1) doğrulama kodu asla Gereksiz olmaz 2) kullanıcının "geçsin" kuralı 3) kullanıcının "gereksiz" kuralı 4) motor
function kaz(sender,text,opts){
  const o=opts?JSON.parse(opts):{},r=judge(sender||'',text||''),t=fold(text||''),s=fold(sender||'').trim();
  let k=folder(text||'',r),neden=r[2],karar=r[0],kural=r[1];
  const kod=r[1]==='KOD'||r[3]==='kod',disari=k[0]==='Gereksiz'||k[0]==='Promosyonlar';
  const gecG=(o.gecenler||[]).some(g=>ayniGonderen(g,s)),gecK=(o.gecKelime||[]).find(w=>kelimeVar(t,w));
  if(gecG){if(disari){k=['Mesajlar',''];neden='Bu göndereni sen geçenler listesine ekledin.';kural='BENIMGEC';if(karar!=='sahte')karar='gecer';}}
  else if(gecK&&karar!=='sahte'){if(disari){k=['Mesajlar',''];neden='“'+gecK+'” geçen mesajları sen geçirdin.';kural='BENIMGEC';karar='gecer';}}
  else if(!kod){
    const atK=!r[3]&&(o.atKelime||[]).find(w=>kelimeVar(t,w));
    if((o.atGonderen||[]).some(g=>ayniGonderen(g,s))){k=['Gereksiz',''];neden='Bu göndereni sen gereksize attın.';kural='BENIMAT';if(karar!=='bahis'&&karar!=='sahte')karar='reklam';}
    else if(atK){k=['Gereksiz',''];neden='“'+atK+'” geçen mesajları sen gereksize attın.';kural='BENIMAT';if(karar!=='bahis'&&karar!=='sahte')karar='reklam';}
  }
  if(kod&&o.kodlar==='İşlemler')k=['İşlemler',''];
  if((o.kapali||[]).includes(k[0]))k=['Mesajlar',''];
  return JSON.stringify({karar,kural,neden,klasor:k[0],alt:k[1],koruma:kod?'kod':r[3]||''});
}
