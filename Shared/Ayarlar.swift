import Foundation

enum KuralTuru: String, CaseIterable, Identifiable {
    case gecGonderen, gecKelime, atGonderen, atKelime
    var id: String { rawValue }

    var kelimeMi: Bool { self == .gecKelime || self == .atKelime }

    /// Aynı değer iki zıt listede birden durmaz.
    var karsiti: KuralTuru {
        switch self {
        case .gecGonderen: return .atGonderen
        case .atGonderen: return .gecGonderen
        case .gecKelime: return .atKelime
        case .atKelime: return .gecKelime
        }
    }

    var yol: WritableKeyPath<Ayarlar, [String]> {
        switch self {
        case .gecGonderen: return \.gecenler
        case .gecKelime: return \.gecKelimeler
        case .atGonderen: return \.atGonderenler
        case .atKelime: return \.atKelimeler
        }
    }
}

/// Uygulama yazar, filtre uzantısı yalnızca okur (iOS uzantının yazmasına izin vermez).
struct Ayarlar: Codable, Equatable {
    var gecenler: [String] = []
    var gecKelimeler: [String] = []
    var atGonderenler: [String] = []
    var atKelimeler: [String] = []
    /// Doğrulama kodları ana kutuda mı kalsın, İşlemler klasörüne mi gitsin
    var kodlarIslemlerde = false
    var promosyonAyir = true
    var islemAyir = true

    static let anahtar = "ayarlar"
    static let enFazlaKural = 200

    init() {}

    /// Eksik alan varsayılanını alır; yoksa sürüm güncellemesi kullanıcının eski listesini silerdi.
    init(from decoder: Decoder) throws {
        let k = try decoder.container(keyedBy: CodingKeys.self)
        gecenler = try k.decodeIfPresent([String].self, forKey: .gecenler) ?? []
        gecKelimeler = try k.decodeIfPresent([String].self, forKey: .gecKelimeler) ?? []
        atGonderenler = try k.decodeIfPresent([String].self, forKey: .atGonderenler) ?? []
        atKelimeler = try k.decodeIfPresent([String].self, forKey: .atKelimeler) ?? []
        kodlarIslemlerde = try k.decodeIfPresent(Bool.self, forKey: .kodlarIslemlerde) ?? false
        promosyonAyir = try k.decodeIfPresent(Bool.self, forKey: .promosyonAyir) ?? true
        islemAyir = try k.decodeIfPresent(Bool.self, forKey: .islemAyir) ?? true
    }

    static var depo: UserDefaults? {
        guard let grup = Bundle.main.object(forInfoDictionaryKey: "KazAppGroup") as? String else { return nil }
        return UserDefaults(suiteName: grup)
    }

    static func oku() -> Ayarlar {
        guard let veri = depo?.data(forKey: anahtar),
              let a = try? JSONDecoder().decode(Ayarlar.self, from: veri) else { return Ayarlar() }
        return a
    }

    func kaydet() {
        guard let veri = try? JSONEncoder().encode(self) else { return }
        Self.depo?.set(veri, forKey: Self.anahtar)
    }

    /// Kural ekler ya da `eski` verilirse onu değiştirir. Olmazsa kullanıcıya gösterilecek nedeni döner.
    mutating func kuralYaz(_ deger: String, _ tur: KuralTuru, eski: String? = nil) -> String? {
        let d = deger.trimmingCharacters(in: .whitespacesAndNewlines)
        if tur.kelimeMi {
            if let hata = KazMotoru.ortak.kelimeHatasi(d) { return hata }
        } else if d.count < 2 {
            return "Gönderen adını ya da numarasını yaz."
        }
        var liste = self[keyPath: tur.yol]
        if let eski, let i = liste.firstIndex(of: eski) {
            if !liste.contains(where: { $0 != eski && Self.ayni($0, d) }) { liste[i] = d } else { liste.remove(at: i) }
        } else if !liste.contains(where: { Self.ayni($0, d) }) {
            if liste.count >= Self.enFazlaKural { return "Bu listeye en fazla \(Self.enFazlaKural) kural eklenebilir." }
            liste.append(d)
        }
        self[keyPath: tur.yol] = liste
        self[keyPath: tur.karsiti.yol].removeAll { Self.ayni($0, d) }
        return nil
    }

    private static func ayni(_ a: String, _ b: String) -> Bool {
        duz(a) == duz(b)
    }

    /// Motordaki sadeleştirmeyle aynı: PERDECI ile perdeci (I/ı) aynı gönderendir.
    private static func duz(_ s: String) -> String {
        let tr = Locale(identifier: "tr_TR")
        return s.lowercased(with: tr).folding(options: .diacriticInsensitive, locale: tr).replacingOccurrences(of: "ı", with: "i")
    }

    var motorJSON: String {
        struct M: Encodable {
            let gecenler, gecKelime, atGonderen, atKelime: [String]
            let kodlar: String
            let kapali: [String]
        }
        var kapali: [String] = []
        if !promosyonAyir { kapali.append("Promosyonlar") }
        if !islemAyir { kapali.append("İşlemler") }
        let m = M(gecenler: gecenler, gecKelime: gecKelimeler, atGonderen: atGonderenler, atKelime: atKelimeler,
                  kodlar: kodlarIslemlerde ? "İşlemler" : "Mesajlar", kapali: kapali)
        guard let veri = try? JSONEncoder().encode(m) else { return "" }
        return String(decoding: veri, as: UTF8.self)
    }
}
