# Kaz (iPhone)

Bilinmeyen gönderenlerden gelen SMS'leri Mesajlar, İşlemler, Promosyonlar ve Gereksiz klasörlerine ayırır. Mesajlar telefondan çıkmaz, ağ erişimi yoktur.

**Durum: taslak.** Simülatörde derlenip testlerden geçti; telefonda henüz denenmedi.

## Yapı

- `Shared/engine.js`: kurallar. Test sayfasından üretilir, elle değiştirilmez.
- `Shared/KazMotoru.swift`: kuralları JavaScriptCore ile çalıştırır. Hata olursa mesaj ana kutuda kalır.
- `Filter/`: iOS mesaj filtresi uzantısı.
- `App/`: kurulum, mesaj sorma, "Hep geçer" listesi, klasör ayarları.
- `Tests/`: 49 örnek mesajda telefondaki kararın Node'daki kararla aynı olduğunu denetler. Mesajların hepsi bu proje için yazıldı.

## Test

Actions > Test > Run workflow. İmzasız derler, simülatörde testleri çalıştırır.

## TestFlight (yalnızca dahili)

Actions > TestFlight > Run workflow. Yalnızca elle başlar.

- `upload` kapalı (varsayılan): imzalı arşiv ve paket üretir, Apple'a doğrulatır, yüklemez.
- `upload` açık: aynı paketi App Store Connect'e yükler.

Paket "TestFlight Internal Only" olarak işaretlenir. Yüklemeden sonra App Store Connect'te build numarasının altında "Internal" yazdığını kontrol et.

Gereken secret'lar: `IOS_DIST_P12_BASE64`, `IOS_DIST_P12_PASSWORD`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`, `APPLE_TEAM_ID`, `ASC_APP_ID`. Profiller secret değildir; `scripts/asc_signing.py` onları App Store Connect API ile getirir ya da oluşturur.

"App Group portalda atanmadı" hatası: Apple geliştirici portalında `group.com.keremsekerci.kaz` grubunu iki bundle ID'ye de ata, "Kaz App Store" ve "Kaz Filtre App Store" profillerini sil, işi yeniden başlat.

## Kuralları güncelleme

    python3 tools/build_engine.py <test.html>
    node tools/fixtures.js

## Telefonda doğrulanacaklar

- Uzantının bellek sınırı içinde JavaScriptCore'un açılması
- Alt klasörlerin görünmesi (iOS 17.6 ve ilk iOS 18 sürümlerinde hata bildirilmiş; en düşük sürüm bu yüzden 18.0)
- Uzantının "Hep geçer" listesini okuyabilmesi
- Kurulum ekranındaki Ayarlar yolunun güncel iOS'taki adları

## Mağazadan önce

- Kurallar, CC BY-NC 4.0 lisanslı smishing-tr verisi ve GPLv3 lisanslı Damper örneklerine bakılarak geliştirildi. İçlerinden mesaj ya da kod alınmadı; ticari kullanım için izin ve hukuk onayı gerekir.
- KVKK metni, kurum adlarının kullanımı ve "Kaz" adının marka araştırması yapılmadı.
- Kargo kısa linkleri (aras.la, hpj.im, klyglsn.com, tnn.li, turktelekom.ly) örnek mesajlardan alındı; şirketlerden doğrulanmadı.

Yazı tipi: Gabarito, SIL OFL 1.1 (`App/Fonts/OFL.txt`).
