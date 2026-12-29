import XCTest
@testable import Kaz

/// Telefondaki motor, Node'da ölçülen motorla birebir aynı kararı vermeli.
final class MotorTestleri: XCTestCase {
    struct Ornek: Decodable {
        let gonderen: String
        let metin: String
        let tur: String
        let ayar: String?
        let beklenen: Karar
    }
    struct Secenek: Decodable { var gecenler: [String]?; var kodlar: String?; var kapali: [String]? }

    private func ornekler() throws -> [Ornek] {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "fixtures", withExtension: "json"))
        return try JSONDecoder().decode([Ornek].self, from: Data(contentsOf: url))
    }

    private func ayarlar(_ json: String?) throws -> Ayarlar {
        guard let json else { return Ayarlar() }
        let s = try JSONDecoder().decode(Secenek.self, from: Data(json.utf8))
        var a = Ayarlar()
        a.gecenler = s.gecenler ?? []
        a.kodlarIslemlerde = s.kodlar == "İşlemler"
        a.promosyonAyir = !(s.kapali ?? []).contains("Promosyonlar")
        a.islemAyir = !(s.kapali ?? []).contains("İşlemler")
        return a
    }

    func testNodeIleAyniKarar() throws {
        for o in try ornekler() {
            let k = try XCTUnwrap(KazMotoru.ortak.karar(gonderen: o.gonderen, metin: o.metin, ayarlar: ayarlar(o.ayar)))
            XCTAssertEqual(k, o.beklenen, o.metin)
        }
    }

    func testGercekMesajGereksizeDusmez() throws {
        for o in try ornekler() where o.tur == "gercek" {
            XCTAssertNotEqual(o.beklenen.klasor, "Gereksiz", o.metin)
        }
    }

    func testMotorYoksaKararYok() {
        let bos = KazMotoru(bundle: Bundle(for: Self.self)) // test paketinde engine.js yok
        XCTAssertNil(bos.karar(gonderen: "X", metin: "deneme", ayarlar: Ayarlar()))
    }

    func testHiz() {
        measure { _ = KazMotoru.ortak.karar(gonderen: "X", metin: String(repeating: "a.b-1 ", count: 330), ayarlar: Ayarlar()) }
    }
}
