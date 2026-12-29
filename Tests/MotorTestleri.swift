import XCTest
@testable import Kaz

struct Ornek: Decodable {
    let gonderen: String
    let metin: String
    /// gercek, spam, sahte, supheli (bilinen eksik: ana kutuda kalıyor), ayar
    let tur: String
    let alan: String?
    let ayar: String?
    let beklenen: Karar

    static func hepsi() throws -> [Ornek] {
        let url = try XCTUnwrap(Bundle(for: MotorTestleri.self).url(forResource: "fixtures", withExtension: "json"))
        return try JSONDecoder().decode([Ornek].self, from: Data(contentsOf: url))
    }
}

/// Telefondaki motor, Node'da ölçülen motorla birebir aynı kararı vermeli.
final class MotorTestleri: XCTestCase {
    struct Secenek: Decodable {
        var gecenler, gecKelime, atGonderen, atKelime, kapali: [String]?
        var kodlar: String?
    }

    private func ayarlar(_ json: String?) throws -> Ayarlar {
        guard let json else { return Ayarlar() }
        let s = try JSONDecoder().decode(Secenek.self, from: Data(json.utf8))
        var a = Ayarlar()
        a.gecenler = s.gecenler ?? []
        a.gecKelimeler = s.gecKelime ?? []
        a.atGonderenler = s.atGonderen ?? []
        a.atKelimeler = s.atKelime ?? []
        a.kodlarIslemlerde = s.kodlar == "İşlemler"
        a.promosyonAyir = !(s.kapali ?? []).contains("Promosyonlar")
        a.islemAyir = !(s.kapali ?? []).contains("İşlemler")
        return a
    }

    private func sor(_ g: String, _ m: String, _ a: Ayarlar = Ayarlar()) throws -> Karar {
        try XCTUnwrap(KazMotoru.ortak.karar(gonderen: g, metin: m, ayarlar: a))
    }

    func testNodeIleAyniKarar() throws {
        for o in try Ornek.hepsi() { XCTAssertEqual(try sor(o.gonderen, o.metin, ayarlar(o.ayar)), o.beklenen, o.metin) }
    }

    func testMotorYoksaKararYok() {
        let bos = KazMotoru(bundle: Bundle(for: Self.self)) // test paketinde engine.js yok
        XCTAssertNil(bos.karar(gonderen: "X", metin: "deneme", ayarlar: Ayarlar()))
        XCTAssertNotNil(bos.kelimeHatasi("perde"))
    }

    func testHiz() {
        measure { _ = KazMotoru.ortak.karar(gonderen: "X", metin: String(repeating: "a.b-1 ", count: 330), ayarlar: Ayarlar()) }
    }

    // MARK: Koruma katmanı

    func testGercekMesajGereksizeDusmez() throws {
        for o in try Ornek.hepsi() where o.tur == "gercek" { XCTAssertNotEqual(try sor(o.gonderen, o.metin).klasor, "Gereksiz", o.metin) }
    }

    private func korumaDenetle(_ alan: String, enAz: Int) throws {
        let l = try Ornek.hepsi().filter { $0.tur == "gercek" && $0.alan == alan }
        XCTAssertGreaterThanOrEqual(l.count, enAz)
        for o in l { XCTAssertNotEqual(try sor(o.gonderen, o.metin).klasor, "Gereksiz", o.metin) }
    }
    func testBankaKorunur() throws { try korumaDenetle("banka", enAz: 20) }
    func testKargoKorunur() throws { try korumaDenetle("kargo", enAz: 18) }
    func testOperatorKorunur() throws { try korumaDenetle("operator", enAz: 10) }
    func testFaturaKorunur() throws { try korumaDenetle("fatura", enAz: 8) }
    func testKamuKorunur() throws { try korumaDenetle("kamu", enAz: 15) }
    func testRandevuKorunur() throws { try korumaDenetle("randevu", enAz: 13) }
    func testKodAnaKutudaKalir() throws {
        try korumaDenetle("kod", enAz: 17)
        for o in try Ornek.hepsi() where o.alan == "kod" && o.tur == "gercek" { XCTAssertEqual(try sor(o.gonderen, o.metin).klasor, "Mesajlar", o.metin) }
    }

    func testSahteMesajKorunmaz() throws {
        let l = try Ornek.hepsi().filter { $0.tur == "sahte" }
        XCTAssertGreaterThanOrEqual(l.count, 39)
        for o in l {
            let k = try sor(o.gonderen, o.metin)
            XCTAssertEqual(k.klasor, "Gereksiz", o.metin)
            XCTAssertEqual(k.koruma, "", o.metin)
        }
    }

    func testEminOlmadigiAnaKutudaKalir() throws {
        for o in try Ornek.hepsi() where o.tur != "ayar" {
            let k = try sor(o.gonderen, o.metin)
            if k.karar == "emin" { XCTAssertEqual(k.klasor, "Mesajlar", o.metin) }
            if o.tur == "supheli" { XCTAssertNotEqual(k.klasor, "İşlemler", o.metin) }
        }
    }
}

final class KuralTestleri: XCTestCase {
    private let perde = "Yeni sezon perde modellerimiz mağazamızda, bekleriz."
    private let kod = "Akbank Mobil giriş şifreniz: 482913. Kimseyle paylaşmayın."

    private func klasor(_ g: String, _ m: String, _ a: Ayarlar) -> String? {
        KazMotoru.ortak.karar(gonderen: g, metin: m, ayarlar: a)?.klasor
    }

    func testKelimeKuraliUygulanirSilinceDoner() {
        var a = Ayarlar()
        let once = KazMotoru.ortak.karar(gonderen: "PERDECI", metin: perde, ayarlar: a)
        XCTAssertNotEqual(once?.klasor, "Gereksiz")
        XCTAssertNil(a.kuralYaz(" Perde ", .atKelime))
        XCTAssertEqual(klasor("PERDECI", perde, a), "Gereksiz")
        a.atKelimeler.removeAll()
        XCTAssertEqual(KazMotoru.ortak.karar(gonderen: "PERDECI", metin: perde, ayarlar: a), once)
    }

    func testGonderenKurali() {
        var a = Ayarlar()
        XCTAssertNil(a.kuralYaz("perdeci", .atGonderen))
        XCTAssertEqual(klasor("PERDECI", perde, a), "Gereksiz")
        XCTAssertNil(a.kuralYaz("PERDECI", .gecGonderen))
        XCTAssertTrue(a.atGonderenler.isEmpty, "Zıt kural kalmamalı")
        XCTAssertNotEqual(klasor("PERDECI", perde, a), "Gereksiz")
    }

    func testKullaniciKuraliKoduEzmez() {
        var a = Ayarlar()
        XCTAssertNil(a.kuralYaz("AKBANK", .atGonderen))
        XCTAssertNil(a.kuralYaz("akbank", .atKelime))
        XCTAssertEqual(klasor("AKBANK", kod, a), "Mesajlar")
    }

    func testUygunsuzKelimeEklenemez() {
        var a = Ayarlar()
        for k in ["", "  ", "a", "ve", "abc", "1234", "kargo", "kart hesap", String(repeating: "x", count: 41)] {
            XCTAssertNotNil(a.kuralYaz(k, .atKelime), k)
            XCTAssertNotNil(a.kuralYaz(k, .gecKelime), k)
        }
        XCTAssertEqual(a, Ayarlar())
    }

    func testDuzenleme() {
        var a = Ayarlar()
        XCTAssertNil(a.kuralYaz("perde", .atKelime))
        XCTAssertNil(a.kuralYaz("PERDE", .atKelime))
        XCTAssertEqual(a.atKelimeler, ["perde"])
        XCTAssertNil(a.kuralYaz("halı saha", .atKelime, eski: "perde"))
        XCTAssertEqual(a.atKelimeler, ["halı saha"])
    }

    func testEskiSurumunListesiKorunur() throws {
        let eski = #"{"gecenler":["OKUL"],"kodlarIslemlerde":false,"promosyonAyir":false,"islemAyir":true}"#
        let a = try JSONDecoder().decode(Ayarlar.self, from: Data(eski.utf8))
        XCTAssertEqual(a.gecenler, ["OKUL"])
        XCTAssertFalse(a.promosyonAyir)
        XCTAssertEqual(try JSONDecoder().decode(Ayarlar.self, from: JSONEncoder().encode(a)), a)
    }

    /// Ekranda önerilen her düzeltme gerçekten sonucu değiştirmeli.
    func testOnerilenKelimeSonucuDegistirir() throws {
        for o in try Ornek.hepsi() where o.tur != "ayar" {
            let k = try XCTUnwrap(KazMotoru.ortak.karar(gonderen: o.gonderen, metin: o.metin, ayarlar: Ayarlar()))
            let at = k.klasor == "Mesajlar" || k.klasor == "İşlemler"
            guard DuzeltmeEkrani.kelimeOlur(at ? .gereksiz : .gecsin, k) else { continue }
            for kelime in KazMotoru.ortak.kelimeAdaylari(o.metin) {
                var a = Ayarlar()
                XCTAssertNil(a.kuralYaz(kelime, at ? .atKelime : .gecKelime), kelime)
                XCTAssertEqual(klasor(o.gonderen, o.metin, a), at ? "Gereksiz" : "Mesajlar", "\(kelime): \(o.metin)")
            }
        }
    }
}

final class DegerlendirmeTestleri: XCTestCase {
    private func karar(_ k: String) -> Karar { Karar(karar: k, kural: "", neden: "", klasor: "", alt: "", koruma: "") }
    private let hazir = Degerlendirme(kurulumBitti: true, acilis: 3, netSonuc: 3, sorulanSurum: "")

    func testKosullarTamamsaIstenir() { XCTAssertTrue(hazir.istenebilir(surum: "1.0", sonKarar: karar("sahte"))) }

    func testErkenIstenmez() {
        var d = hazir; d.acilis = 1
        XCTAssertFalse(d.istenebilir(surum: "1.0", sonKarar: karar("sahte")), "ilk açılış")
        d = hazir; d.kurulumBitti = false
        XCTAssertFalse(d.istenebilir(surum: "1.0", sonKarar: karar("sahte")), "kurulum sırası")
        d = hazir; d.netSonuc = 2
        XCTAssertFalse(d.istenebilir(surum: "1.0", sonKarar: karar("sahte")))
    }

    func testHatadanVeKararsizliktanSonraIstenmez() {
        XCTAssertFalse(hazir.istenebilir(surum: "1.0", sonKarar: nil))
        XCTAssertFalse(hazir.istenebilir(surum: "1.0", sonKarar: karar("emin")))
    }

    func testAyniSurumdeIkinciKezIstenmez() {
        var d = hazir; d.sorulanSurum = "1.0"
        XCTAssertFalse(d.istenebilir(surum: "1.0", sonKarar: karar("sahte")))
    }
}
