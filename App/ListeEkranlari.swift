import SwiftUI

struct GecenlerEkrani: View {
    @Binding var gecenler: [String]
    @State private var yeni = ""

    var body: some View {
        List {
            Section {
                HStack {
                    TextField("Gönderen adı ya da numara", text: $yeni)
                        .autocorrectionDisabled().onSubmit(ekle)
                    Button("Ekle", action: ekle)
                        .disabled(yeni.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            } footer: {
                Text("Buradaki gönderenler hiç ısırılmaz. Dolandırıcılar banka adını taklit edebilir; yalnızca yanlış ısırılanları ekle.")
            }
            Section {
                ForEach(gecenler, id: \.self) { Text($0) }
                    .onDelete { gecenler.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("Hep geçer")
    }

    private func ekle() {
        let g = yeni.trimmingCharacters(in: .whitespaces)
        if !g.isEmpty, !gecenler.contains(g) { gecenler.append(g) }
        yeni = ""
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
                Text("Kapattığın klasörün mesajları ana kutuda kalır. Bahis ve sahte mesajlar her zaman Gereksiz’e gider.")
            }
        }
        .navigationTitle("Klasörler")
    }
}
