import SwiftUI
import XCTest
@testable import Kaz

/// iPhone SE genişliğinde (375 pt), normal ve en büyük yazıda taşma denetimi + ekran görüntüleri.
@MainActor
final class EkranTestleri: XCTestCase {
    private let genislik: CGFloat = 375

    private func boy(_ v: some View, _ yazi: DynamicTypeSize) -> CGSize {
        UIHostingController(rootView: v.environment(\.dynamicTypeSize, yazi))
            .sizeThatFits(in: CGSize(width: genislik, height: .greatestFiniteMagnitude))
    }

    func testKurulumTasmaz() {
        for yeni in [true, false] {
            for yazi in [DynamicTypeSize.large, .xxxLarge, .accessibility3, .accessibility5] {
                let b = boy(KurulumIcerik(adimlar: KurulumAdimi.liste(yeniMenu: yeni), bitti: {}, gizlilik: {}), yazi)
                XCTAssertLessThanOrEqual(b.width, genislik + 0.5, "\(yazi)")
            }
        }
    }

    func testEkranGoruntuleri() throws {
        for (ad, yazi) in [("normal", DynamicTypeSize.large), ("buyuk", .accessibility3)] {
            let icerik = KurulumIcerik(adimlar: KurulumAdimi.liste(yeniMenu: true), bitti: {}, gizlilik: {})
            let h = boy(icerik, yazi).height
            try cek("kurulum-\(ad)", icerik.foregroundStyle(Color.kazSiyah).background(Color.kazPembe), yazi, h)
            try cek("ana-\(ad)", AnaEkran(ayarlar: .constant(Ayarlar())), yazi, yazi == .large ? 1000 : 1700)
            try cek("kontrol-\(ad)", NavigationStack { KontrolEkrani(ayarlar: .constant(Ayarlar())) }, yazi, yazi == .large ? 1250 : 3000)
            try cek("gizlilik-\(ad)", NavigationStack { GizlilikEkrani() }, yazi, yazi == .large ? 900 : 2300)
            var a = Ayarlar()
            a.gecenler = ["OKUL"]; a.atKelimeler = ["perde"]
            try cek("kurallar-\(ad)", NavigationStack { KurallarEkrani(ayarlar: .constant(a)) }, yazi, yazi == .large ? 1000 : 2100)
            let metin = "Efsane indirim! Perde modellerinde sepette %50, kupon YENI. RET yaz 1234 gönder"
            let k = try XCTUnwrap(KazMotoru.ortak.karar(gonderen: "MODA", metin: metin, ayarlar: Ayarlar()))
            try cek("duzeltme-\(ad)", DuzeltmeEkrani(yon: .gecsin, gonderen: "MODA", metin: metin, karar: k, ayarlar: .constant(Ayarlar()), bitti: {}), yazi, yazi == .large ? 900 : 1700)
        }
    }

    private func cek(_ ad: String, _ v: some View, _ yazi: DynamicTypeSize, _ h: CGFloat) throws {
        let sahne = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let w = UIWindow(windowScene: sahne)
        w.frame = CGRect(x: 0, y: 0, width: genislik, height: h)
        w.rootViewController = UIHostingController(rootView: v.environment(\.dynamicTypeSize, yazi).preferredColorScheme(.light))
        w.isHidden = false
        w.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        let bicim = UIGraphicsImageRendererFormat()
        bicim.scale = 2
        let resim = UIGraphicsImageRenderer(bounds: w.bounds, format: bicim).image { _ in
            w.drawHierarchy(in: w.bounds, afterScreenUpdates: true)
        }
        w.isHidden = true
        let ek = XCTAttachment(image: resim)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
    }
}
