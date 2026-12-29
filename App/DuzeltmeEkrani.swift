import SwiftUI

/// "Kaza sor" sonucunu tek dokunuşla kurala çevirir.
struct DuzeltmeEkrani: View {
    enum Yon { case gecsin, gereksiz }

    let yon: Yon
    let gonderen: String
    let metin: String
    let karar: Karar
    @Binding var ayarlar: Ayarlar
    var bitti: () -> Void

    @Environment(\.dismiss) private var kapat
    @State private var kelime = ""
    @State private var hata: String?

    private var temizGonderen: String { gonderen.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var gonderenTuru: KuralTuru { yon == .gecsin ? .gecGonderen : .atGonderen }
    private var kelimeTuru: KuralTuru { yon == .gecsin ? .gecKelime : .atKelime }

    /// Motorun uygulamayacağı kelime kuralı önerilmez.
    static func kelimeOlur(_ yon: Yon, _ k: Karar) -> Bool {
        yon == .gecsin ? k.karar != "sahte" : k.koruma.isEmpty
    }

    var body: some View {
        NavigationStack {
            List {
                if yon == .gecsin, karar.karar == "sahte" {
                    Section { Text("Kaz bu mesajı sahte buldu: \(karar.neden) Göndereni geçirmeden önce kurumu kendi numarasından ara.") }
                }
                Section {
                    if temizGonderen.isEmpty {
                        Text("Gönderen adını yazarsan ona kural koyabilirim.")
                    } else {
                        Button(temizGonderen) { yaz(temizGonderen, gonderenTuru) }.font(.body.weight(.semibold))
                    }
                } header: { Text(yon == .gecsin ? "Bu gönderen hep geçsin" : "Bu göndereni gereksize at") }

                if Self.kelimeOlur(yon, karar) {
                    Section {
                        ForEach(KazMotoru.ortak.kelimeAdaylari(metin), id: \.self) { k in
                            Button(k) { yaz(k, kelimeTuru) }
                        }
                        HStack {
                            TextField("Başka kelime", text: $kelime).autocorrectionDisabled()
                                .onSubmit { yaz(kelime, kelimeTuru) }
                            Button("Ekle") { yaz(kelime, kelimeTuru) }.disabled(kelime.isEmpty)
                        }
                    } header: {
                        Text(yon == .gecsin ? "Ya da bu kelime geçenler geçsin" : "Ya da bu kelime geçenleri gereksize at")
                    } footer: {
                        Text("Yalnızca bu tür mesajlarda geçen bir kelime seç. Kurallar telefonunda kalır.")
                    }
                } else if yon == .gereksiz {
                    Section { Text("Bu mesaj gerçek bir banka, kargo ya da kurum mesajına benziyor. Kelimeyle atmıyorum, benzerleri de gider.") }
                }
            }
            .foregroundStyle(Color.kazSiyah)
            .navigationTitle(yon == .gecsin ? "Gereksiz değildi" : "Bu spam’di")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { kapat() } } }
            .alert("Kural eklenmedi", isPresented: .init(get: { hata != nil }, set: { if !$0 { hata = nil } })) {
                Button("Tamam", role: .cancel) {}
            } message: { Text(hata ?? "") }
        }
        .tint(Color.kazSiyah)
    }

    private func yaz(_ deger: String, _ tur: KuralTuru) {
        hata = ayarlar.kuralYaz(deger, tur)
        guard hata == nil else { return }
        bitti()
        kapat()
    }
}
