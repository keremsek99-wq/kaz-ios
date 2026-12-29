import StoreKit // yalnızca değerlendirme penceresi için; satın alma yok
import SwiftUI

struct AnaEkran: View {
    @Binding var ayarlar: Ayarlar
    @AppStorage("kurulumBitti") private var kurulumBitti = true
    @State private var gonderen = ""
    @State private var metin = ""
    @State private var karar: Karar?
    @State private var bakilamadi = false
    @FocusState private var yaziyor: Bool
    @State private var duzeltme: DuzeltmeEkrani.Yon?
    @State private var sorulan = (gonderen: "", metin: "")
    @AppStorage("acilisSayisi") private var acilisSayisi = 0
    @AppStorage("netSonucSayisi") private var netSonucSayisi = 0
    @AppStorage("degerlendirmeSurumu") private var degerlendirmeSurumu = ""
    @State private var istek: Task<Void, Never>?
    @Environment(\.requestReview) private var degerlendirmeIste
    @Environment(\.dynamicTypeSize) private var yazi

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
            .sheet(isPresented: .init(get: { duzeltme != nil }, set: { if !$0 { duzeltme = nil } })) {
                if let duzeltme, let karar {
                    DuzeltmeEkrani(yon: duzeltme, gonderen: sorulan.gonderen, metin: sorulan.metin, karar: karar, ayarlar: $ayarlar) {
                        self.karar = KazMotoru.ortak.karar(gonderen: sorulan.gonderen, metin: sorulan.metin, ayarlar: ayarlar)
                    }
                }
            }
            .onDisappear { istek?.cancel() }
        }
        .tint(Color.kazSiyah)
    }

    @ViewBuilder private var baslik: some View {
        if yazi.isAccessibilitySize {
            mansetYazisi.padding(22).frame(maxWidth: .infinity, alignment: .leading).background(zemin)
        } else {
            HStack(alignment: .top) {
                mansetYazisi.padding(.top, 28)
                Spacer(minLength: 0)
                KazResmi(hal: hal).frame(width: 180)
            }
            .padding(.leading, 22)
            .frame(height: 230, alignment: .top)
            .clipped()
            .background(zemin)
        }
    }

    private var mansetYazisi: some View {
        Text(mansset).font(.kaz(yazi > .xLarge ? 38 : 46, .largeTitle))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(hal == .isirdi ? Color.white : Color.kazSiyah)
            .fixedSize(horizontal: false, vertical: true)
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
            Text(k.alt.isEmpty ? k.klasor : "\(k.klasor) › \(k.alt)").font(.kaz(26)).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(k.neden)
            if k.klasor == "Gereksiz" || k.klasor == "Promosyonlar" {
                Button("Bu mesaj gereksiz değildi") { duzelt(.gecsin) }.buttonStyle(KazDugmesi())
            } else if k.koruma == "kod" {
                Text("Doğrulama kodları hiçbir kuralla Gereksiz’e gitmez.").font(.subheadline).foregroundStyle(Color.kazGri)
            } else {
                Button("Bu spam’di") { duzelt(.gereksiz) }.buttonStyle(KazDugmesi())
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.kazSis, in: RoundedRectangle(cornerRadius: 24))
    }

    private var satirlar: some View {
        VStack(spacing: 0) {
            NavigationLink { KurallarEkrani(ayarlar: $ayarlar) } label: {
                satir("Kurallarım", kuralSayisi == 0 ? "Henüz yok" : "\(kuralSayisi) kural")
            }
            Divider()
            NavigationLink { KlasorEkrani(ayarlar: $ayarlar) } label: { satir("Klasörler", "") }
            Divider()
            NavigationLink { KontrolEkrani(ayarlar: $ayarlar) } label: { satir("Kurulumu kontrol et", "") }
            Divider()
            Button { kurulumBitti = false } label: { satir("Kurulum adımları", "") }
            Divider()
            NavigationLink { GizlilikEkrani() } label: { satir("Gizlilik", "") }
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

    private var kuralSayisi: Int { KuralTuru.allCases.reduce(0) { $0 + ayarlar[keyPath: $1.yol].count } }

    private func sor() {
        yaziyor = false
        sorulan = (gonderen, metin)
        karar = KazMotoru.ortak.karar(gonderen: gonderen, metin: metin, ayarlar: ayarlar)
        bakilamadi = karar == nil
        degerlendirmeyiDusun()
    }

    private func duzelt(_ yon: DuzeltmeEkrani.Yon) {
        istek?.cancel()
        duzeltme = yon
    }

    /// Sonuç okunduktan sonra ve kullanıcı itiraz etmediyse. Sıklığa son sözü iOS söyler.
    private func degerlendirmeyiDusun() {
        istek?.cancel()
        guard let karar, Degerlendirme.net(karar) else { return }
        netSonucSayisi += 1
        let surum = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let durum = Degerlendirme(kurulumBitti: kurulumBitti, acilis: acilisSayisi, netSonuc: netSonucSayisi, sorulanSurum: degerlendirmeSurumu)
        guard durum.istenebilir(surum: surum, sonKarar: karar) else { return }
        istek = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            degerlendirmeSurumu = surum
            degerlendirmeIste()
        }
    }
}
