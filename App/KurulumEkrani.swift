import SwiftUI

struct KurulumEkrani: View {
    var bitti: () -> Void
    @State private var gizlilik = false

    var body: some View {
        ScrollView {
            KurulumIcerik(bitti: bitti) { gizlilik = true }
        }
        .foregroundStyle(Color.kazSiyah)
        .background(Color.kazPembe.ignoresSafeArea())
        .sheet(isPresented: $gizlilik) {
            NavigationStack { GizlilikEkrani() }.tint(Color.kazSiyah)
        }
    }
}

/// Kurulum adımları. iOS 26'da menü adı değişti: "Bilinmeyen Gönderenler" altında "Mesaj Filtresi".
struct KurulumAdimi: Identifiable {
    let id: Int
    let metin: String
    let satirlar: [AyarCizimi.Satir]

    static var hepsi: [KurulumAdimi] {
        if #available(iOS 26, *) { return liste(yeniMenu: true) }
        return liste(yeniMenu: false)
    }

    static func liste(yeniMenu: Bool) -> [KurulumAdimi] {
        [
            .init(id: 1, metin: "Ayarlar’ı aç, en altta Uygulamalar’a dokun.",
                  satirlar: [.init("Genel"), .init("Uygulamalar", secili: true)]),
            .init(id: 2, metin: "Listeden Mesajlar’ı seç.",
                  satirlar: [.init("Kişiler"), .init("Mesajlar", secili: true)]),
            yeniMenu
                ? .init(id: 3, metin: "Aşağı kaydır. Bilinmeyen Gönderenler bölümünde Mesaj Filtresi’ne gir.",
                        satirlar: [.init("Bilinmeyen Gönderenler", baslik: true), .init("Mesaj Filtresi", secili: true)])
                : .init(id: 3, metin: "Aşağı kaydır, Bilinmeyen ve İstenmeyen’e gir.",
                        satirlar: [.init("Mesaj Filtreleme", baslik: true), .init("Bilinmeyen ve İstenmeyen", secili: true)]),
            .init(id: 4, metin: yeniMenu ? "Mesaj Filtresi’ni ve Kaz’ı aç." : "Filtre olarak Kaz’ı seç.",
                  satirlar: yeniMenu ? [.init("Mesaj Filtresi", acik: true), .init("Kaz", secili: true, acik: true)]
                                     : [.init("Yok"), .init("Kaz", secili: true, onay: true)])
        ]
    }
}

struct KurulumIcerik: View {
    var adimlar = KurulumAdimi.hepsi
    var bitti: () -> Void
    var gizlilik: () -> Void
    @Environment(\.dynamicTypeSize) private var yazi

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            if yazi > .xLarge { // kaz yanında durunca "Yolunacak" küçük ekrana sığmıyor
                slogan
            } else {
                HStack(alignment: .top) {
                    slogan
                    Spacer(minLength: 0)
                    KazResmi(hal: .bakiyor).frame(width: 130)
                }
            }
            VStack(alignment: .leading, spacing: 22) {
                Text("Kazı nöbete koy").font(.kaz(28))
                ForEach(adimlar) { a in
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(a.id). \(a.metin)").font(.body.weight(.semibold))
                        AyarCizimi(satirlar: a.satirlar)
                    }
                    .accessibilityElement(children: .combine)
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Menü adları iOS sürümüne göre biraz değişebilir. Bunu senin yerine açamıyoruz, iPhone izin vermiyor.")
                    Text("Başka bir filtre uygulaman varsa aynı yerden kapat. İki filtre bir arada kararı karıştırır.")
                }
                .font(.subheadline).foregroundStyle(Color.kazGri)

                IkiFiltreNotu()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Mesajların telefondan çıkmaz. Filtreleme ücretsiz, hesap istemez.")
                    Button("Gizlilik", action: gizlilik).font(.body.weight(.semibold)).underline().frame(minHeight: 44)
                }
                Button("Kaz’ı açtım", action: bitti).buttonStyle(KazDugmesi())
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 34))
        }
        .padding(16)
    }

    private var slogan: some View {
        Text("Yolunacak kaz değilsin.")
            .font(.kaz(42, .largeTitle))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct IkiFiltreNotu: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("iPhone’un kendi filtresi de var").font(.kaz(22))
            Text("iOS 26 ve sonrasında iPhone da istenmeyen saydığı mesajları ayırıyor. Bu filtre Kaz’dan bağımsız çalışır.")
            Text("Bir mesaj beklemediğin klasöre düştüyse Kaz’a sor. Kaz “Mesajlar” diyorsa büyük olasılıkla iPhone ayırmıştır. O filtreyi Ayarlar’daki aynı bölümden kapatabilirsin.")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.kazSis, in: RoundedRectangle(cornerRadius: 22))
    }
}

/// Ayarlar ekranının sade çizimi. Metin adımda da yazdığı için ekran okuyucuya kapalı.
struct AyarCizimi: View {
    struct Satir: Identifiable {
        let id = UUID()
        let ad: String
        var baslik = false, secili = false, acik = false, onay = false
        init(_ ad: String, baslik: Bool = false, secili: Bool = false, acik: Bool = false, onay: Bool = false) {
            self.ad = ad; self.baslik = baslik; self.secili = secili; self.acik = acik; self.onay = onay
        }
    }
    let satirlar: [Satir]

    var body: some View {
        VStack(spacing: 6) {
            ForEach(satirlar) { s in
                if s.baslik {
                    Text(s.ad).font(.footnote).foregroundStyle(Color.kazGri)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 12)
                } else {
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 7).fill(s.secili ? Color.kazPembe : Color.kazGri.opacity(0.25))
                            .frame(width: 28, height: 28)
                        Text(s.ad).fontWeight(s.secili ? .semibold : .regular)
                        Spacer(minLength: 4)
                        if s.acik {
                            Capsule().fill(Color.kazYesil).frame(width: 44, height: 26)
                                .overlay(alignment: .trailing) { Circle().fill(.white).padding(3) }
                        } else {
                            Image(systemName: s.onay ? "checkmark" : "chevron.right").font(.footnote.weight(.bold))
                        }
                    }
                    .padding(.horizontal, 12).padding(.vertical, 9)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                    .overlay { if s.secili { RoundedRectangle(cornerRadius: 14).strokeBorder(Color.kazSiyah, lineWidth: 2.5) } }
                }
            }
        }
        .padding(10)
        .background(Color.kazSis, in: RoundedRectangle(cornerRadius: 20))
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }
}
