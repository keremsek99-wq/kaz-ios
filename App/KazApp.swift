import SwiftUI

@main
struct KazApp: App {
    @State private var ayarlar = Ayarlar.oku()
    @AppStorage("kurulumBitti") private var kurulumBitti = false
    @AppStorage("acilisSayisi") private var acilisSayisi = 0

    var body: some Scene {
        WindowGroup {
            Group {
                if kurulumBitti {
                    AnaEkran(ayarlar: $ayarlar)
                } else {
                    KurulumEkrani { kurulumBitti = true }
                }
            }
            .preferredColorScheme(.light)
            .onChange(of: ayarlar) { _, yeni in yeni.kaydet() }
            .task { acilisSayisi += 1 }
        }
    }
}
