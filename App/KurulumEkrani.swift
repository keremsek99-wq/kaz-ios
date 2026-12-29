import SwiftUI

struct KurulumEkrani: View {
    var bitti: () -> Void

    private let adimlar = [
        "iPhone’da Ayarlar’ı aç.",
        "Uygulamalar içinden Mesajlar’a gir.",
        "Bilinmeyen gönderenler ve mesaj filtresi bölümünü bul.",
        "Filtre olarak Kaz’ı seç."
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack(alignment: .top) {
                    Text("Yolunacak kaz değilsin.")
                        .font(.kaz(46, .largeTitle))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    KazResmi(hal: .bakiyor).frame(width: 150)
                }
                VStack(alignment: .leading, spacing: 16) {
                    Text("Kazı nöbete koy").font(.kaz(28))
                    ForEach(Array(adimlar.enumerated()), id: \.offset) { i, a in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("\(i + 1)").font(.kaz(22)).frame(width: 24, alignment: .leading)
                            Text(a)
                        }
                    }
                    Text("Bunu senin yerine açamıyoruz, iPhone izin vermiyor. Aynı anda tek filtre çalışır; Kaz’ı seçince eskisi kapanır.")
                        .font(.subheadline).foregroundStyle(Color.kazGri)
                    Text("Mesajların telefondan çıkmaz.")
                        .font(.subheadline).foregroundStyle(Color.kazGri)
                    Button("Kaz’ı seçtim", action: bitti).buttonStyle(KazDugmesi())
                }
                .padding(22)
                .background(.white, in: RoundedRectangle(cornerRadius: 34))
            }
            .padding(20)
        }
        .foregroundStyle(Color.kazSiyah)
        .background(Color.kazPembe.ignoresSafeArea())
    }
}
