import SwiftUI

struct GizlilikEkrani: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                parca("Mesajların telefonda kalır", "Kaz mesajı telefonunda okur, klasörüne karar verir ve unutur. Hiçbir yere göndermez.")
                parca("İnternet bağlantısı kurmaz", "Kaz’da sunucu, reklam ya da izleme kodu yok. Hesap ve telefon numarası istemez.")
                parca("Doğrulama kodların", "Kod içeren mesajları ana kutuda bırakır. Kodu kaydetmez, kimseye iletmez.")
                parca("Ne saklanır", "Yalnızca senin eklediğin kurallar, klasör ayarların ve uygulamayı kaç kez kullandığın. Hepsi telefonunda ve varsa kendi iPhone yedeğinde durur. Kaza sor’a yapıştırdığın mesaj saklanmaz.")
                parca("iPhone’un uyarısı", "Filtreyi açarken iPhone, filtre uygulamalarının mesajlarına erişebileceğini hatırlatabilir. Bu her filtre için geçerlidir. Kaz okuduğunu dışarı göndermez.")
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Color.kazSiyah)
        .navigationTitle("Gizlilik")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func parca(_ baslik: String, _ metin: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(baslik).font(.kaz(22))
            Text(metin)
        }
    }
}
