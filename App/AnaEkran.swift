import SwiftUI

struct AnaEkran: View {
    @Binding var ayarlar: Ayarlar
    @AppStorage("kurulumBitti") private var kurulumBitti = true
    @State private var gonderen = ""
    @State private var metin = ""
    @State private var karar: Karar?
    @State private var bakilamadi = false
    @FocusState private var yaziyor: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    baslik
                    VStack(alignment: .leading, spacing: 14) {
                        if let karar { sonuc(karar) }
                        if bakilamadi {
                            Text("Kaz bu mesaja bakamadı. Uygulamayı kapatıp aç, olmazsa yeniden yükle.")
                        }
                        Text("Mesajdan emin değil misin?").font(.kaz(26))
                        TextField("Gönderen, isteğe bağlı", text: $gonderen)
                            .autocorrectionDisabled().focused($yaziyor)
                            .padding(16).background(Color.kazSis, in: RoundedRectangle(cornerRadius: 22))
                        TextField("Mesajı buraya yapıştır", text: $metin, axis: .vertical)
                            .lineLimit(4...10).focused($yaziyor)
                            .padding(16).background(Color.kazSis, in: RoundedRectangle(cornerRadius: 22))
                        Button("Kaza sor", action: sor)
                            .buttonStyle(KazDugmesi())
                            .disabled(metin.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        satirlar
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white, in: UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34))
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .foregroundStyle(Color.kazSiyah)
            .background { VStack(spacing: 0) { zemin; Color.white }.ignoresSafeArea() }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(Color.kazSiyah)
    }

    private var baslik: some View {
        HStack(alignment: .top) {
            Text(mansset).font(.kaz(46, .largeTitle))
                .foregroundStyle(hal == .isirdi ? Color.white : Color.kazSiyah)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 28)
            Spacer(minLength: 0)
            KazResmi(hal: hal).frame(width: 180)
        }
        .padding(.leading, 22)
        .frame(height: 230, alignment: .top)
        .clipped()
        .background(zemin)
    }

    private var hal: KazHali {
        switch karar?.karar {
        case "bahis", "sahte": return .isirdi
        case "emin", "reklam": return .bakiyor
        default: return .sakin
        }
    }

    private var mansset: String {
        switch karar?.karar {
        case "bahis": return "Isırırım!"
        case "sahte": return "Bu sahte!"
        case "reklam": return "Reklam bu"
        case "emin": return "Emin değilim"
        case "gecer": return "Geçsin"
        default: return "Kaz nöbette"
        }
    }

    private var zemin: Color {
        switch karar?.karar {
        case "bahis", "sahte": return .kazAlarm
        case "emin": return .kazSari
        case "gecer": return .kazNane
        default: return .kazPembe
        }
    }

    private func sonuc(_ k: Karar) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(k.alt.isEmpty ? k.klasor : "\(k.klasor) › \(k.alt)").font(.kaz(26))
            Text(k.neden)
            if !gonderen.isEmpty, k.klasor == "Gereksiz" || k.klasor == "Promosyonlar", k.karar != "sahte" {
                Button("Bu gönderen hep geçsin") {
                    let g = gonderen.trimmingCharacters(in: .whitespaces)
                    if !ayarlar.gecenler.contains(g) { ayarlar.gecenler.append(g) }
                    sor()
                }
                .buttonStyle(KazDugmesi())
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.kazSis, in: RoundedRectangle(cornerRadius: 24))
    }

    private var satirlar: some View {
        VStack(spacing: 0) {
            NavigationLink { GecenlerEkrani(gecenler: $ayarlar.gecenler) } label: {
                satir("Hep geçer", ayarlar.gecenler.isEmpty ? "Kimse yok" : "\(ayarlar.gecenler.count) gönderen")
            }
            Divider()
            NavigationLink { KlasorEkrani(ayarlar: $ayarlar) } label: { satir("Klasörler", "") }
            Divider()
            Button { kurulumBitti = false } label: { satir("Kurulum adımları", "") }
        }
        .padding(.top, 10)
    }

    private func satir(_ ad: String, _ yan: String) -> some View {
        HStack {
            Text(ad).font(.body.weight(.semibold))
            Spacer()
            Text(yan).foregroundStyle(Color.kazGri)
        }
        .frame(minHeight: 54)
        .contentShape(Rectangle())
    }

    private func sor() {
        yaziyor = false
        karar = KazMotoru.ortak.karar(gonderen: gonderen, metin: metin, ayarlar: ayarlar)
        bakilamadi = karar == nil
    }
}
