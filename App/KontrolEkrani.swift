import SwiftUI

struct KontrolEkrani: View {
    @Binding var ayarlar: Ayarlar
    @State private var sonuclar: [String: Karar] = [:]

    static let ornekler: [(ad: String, gonderen: String, metin: String)] = [
        ("Banka harcaması", "BANKAM", "1234 ile biten kartınızla 250,00 TL harcama yapılmıştır."),
        ("Doğrulama kodu", "UYGULAMA", "Doğrulama kodunuz: 482913. Kimseyle paylaşmayın."),
        ("Sahte kargo", "PTT", "Paketiniz teslim edilemedi. Adresinizi güncelleyin: ptt-adres.top"),
        ("Bahis", "0850 000 00 00", "500 TL deneme bonusu hesabında. Hemen gir: betornek.live")
    ]

    var body: some View {
        List {
            Section {
                ForEach(Self.ornekler, id: \.ad) { o in
                    Button {
                        sonuclar[o.ad] = KazMotoru.ortak.karar(gonderen: o.gonderen, metin: o.metin, ayarlar: ayarlar)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(o.ad).font(.body.weight(.semibold))
                            Text(o.metin).font(.subheadline).foregroundStyle(Color.kazGri)
                            if let k = sonuclar[o.ad] {
                                Text("Gideceği yer: \(k.alt.isEmpty ? k.klasor : "\(k.klasor) › \(k.alt)")").font(.kaz(18, .headline))
                            }
                        }
                    }
                }
            } header: { Text("Örneğe dokun, Kaz karar versin") } footer: {
                Text("Bu deneme Kaz’ın kurallarını gösterir. Filtrenin iPhone’da açık olup olmadığını uygulama göremez.")
            }
            Section("Filtre açık mı?") {
                Text("Ayarlar’da Mesajlar’ın filtre bölümünde Kaz’ın açık olduğuna bak. Açıksa Mesajlar uygulamasındaki filtre menüsünde İşlemler ve Promosyonlar görünür.")
                Text("Kişilerinde kayıtlı olanlar ve birkaç kez yanıt verdiklerin filtreye girmez.")
            }
            Section { IkiFiltreNotu().listRowInsets(EdgeInsets()) }
        }
        .foregroundStyle(Color.kazSiyah)
        .navigationTitle("Kurulumu kontrol et")
        .navigationBarTitleDisplayMode(.inline)
    }
}
