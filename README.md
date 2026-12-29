# Kaz (iPhone)

Bilinmeyen gönderenlerden gelen SMS'leri Mesajlar, İşlemler, Promosyonlar ve Gereksiz klasörlerine ayırır. Mesajlar telefondan çıkmaz, ağ erişimi yoktur.

**Durum: taslak.** Swift sözdizimi denetlendi; Xcode ile hiç derlenmedi, telefonda hiç denenmedi.

## Yapı

- `Shared/engine.js`: kurallar. Test sayfasından üretilir, elle değiştirilmez.
- `Shared/KazMotoru.swift`: kuralları JavaScriptCore ile çalıştırır. Hata olursa mesaj ana kutuda kalır.
- `Filter/`: iOS mesaj filtresi uzantısı.
- `App/`: kurulum, mesaj sorma, "Hep geçer" listesi, klasör ayarları.
- `Tests/`: 49 örnek mesajda telefondaki kararın Node'daki kararla aynı olduğunu denetler. Mesajların hepsi bu proje için yazıldı.

## İlk derleme

1. `project.yml` içinde `KAZ_BUNDLE_ID` ve `KAZ_APP_GROUP` değerlerini kendininkiyle değiştir.
2. Özel bir GitHub reposuna koy.
3. Actions sekmesinden "Test" işini elle başlat. macOS dakikası harcar, kendiliğinden çalışmaz.

TestFlight için ayrıca Apple hesabında App Group, iki bundle id ve imza gerekir; bu iş akışında yok.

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
