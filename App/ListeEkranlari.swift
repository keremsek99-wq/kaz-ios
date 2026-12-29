import SwiftUI

struct KurallarEkrani: View {
    @Binding var ayarlar: Ayarlar
    @State private var duzenlenen: Duzenleme?
    @State private var yazi = ""
    @State private var hata: String?

    struct Duzenleme: Equatable { let tur: KuralTuru; let eski: String? }

    var body: some View {
        List {
            ForEach(KuralTuru.allCases) { tur in
                Section {
                    ForEach(ayarlar[keyPath: tur.yol], id: \.self) { k in
                        Button { ac(tur, k) } label: {
                            HStack {
                                Text(k)
                                Spacer()
                                Image(systemName: "pencil").foregroundStyle(Color.kazGri)
                            }
                        }
                        .accessibilityHint("Düzenle")
                    }
                    .onDelete { ayarlar[keyPath: tur.yol].remove(atOffsets: $0) }
                    Button { ac(tur, nil) } label: { Label("Ekle", systemImage: "plus") }
                } header: {
                    Text(baslik(tur))
                } footer: {
                    Text(aciklama(tur))
                }
            }
        }
        .foregroundStyle(Color.kazSiyah)
        .navigationTitle("Kurallarım")
        .toolbar { EditButton() }
        .alert(duzenlenen?.eski == nil ? "Kural ekle" : "Kuralı düzenle", isPresented: .init(
            get: { duzenlenen != nil }, set: { if !$0 { duzenlenen = nil } }
        ), presenting: duzenlenen) { d in
            TextField(d.tur.kelimeMi ? "Kelime" : "Gönderen adı ya da numara", text: $yazi).autocorrectionDisabled()
            Button("Kaydet") { hata = ayarlar.kuralYaz(yazi, d.tur, eski: d.eski) }
            Button("Vazgeç", role: .cancel) {}
        }
        .alert("Kural kaydedilmedi", isPresented: .init(get: { hata != nil }, set: { if !$0 { hata = nil } })) {
            Button("Tamam", role: .cancel) {}
        } message: { Text(hata ?? "") }
    }

    private func ac(_ tur: KuralTuru, _ eski: String?) {
        yazi = eski ?? ""
        duzenlenen = Duzenleme(tur: tur, eski: eski)
    }

    private func baslik(_ t: KuralTuru) -> String {
        switch t {
        case .gecGonderen: return "Hep geçsin: gönderen"
        case .gecKelime: return "Hep geçsin: kelime"
        case .atGonderen: return "Gereksize at: gönderen"
        case .atKelime: return "Gereksize at: kelime"
        }
    }

    private func aciklama(_ t: KuralTuru) -> String {
        switch t {
        case .gecGonderen: return "Dolandırıcılar banka adını taklit edebilir. Yalnızca yanlış ısırılanları ekle."
        case .gecKelime: return "Kaz’ın sahte dediği mesajlar kelime yüzünden geçmez."
        case .atGonderen: return "Doğrulama kodları yine de ana kutuda kalır."
        case .atKelime: return "Doğrulama kodu, banka işlemi, kargo takibi, randevu ve fatura mesajlarına uygulanmaz."
        }
    }
}

struct KlasorEkrani: View {
    @Binding var ayarlar: Ayarlar

    var body: some View {
        List {
            Section {
                Toggle("Kampanyaları Promosyonlar’a ayır", isOn: $ayarlar.promosyonAyir)
                Toggle("Banka ve kargoyu İşlemler’e ayır", isOn: $ayarlar.islemAyir)
                Toggle("Doğrulama kodları da İşlemler’e", isOn: $ayarlar.kodlarIslemlerde)
                    .disabled(!ayarlar.islemAyir)
            } footer: {
                Text("Kapattığın klasörün mesajları ana kutuda kalır. Bahis ve sahte mesajlar Gereksiz’e gider.")
            }
        }
        .navigationTitle("Klasörler")
    }
}
