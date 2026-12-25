# Kuru: bütçe takip uygulaması, tasarım ve teknik notlar

`prototip.html` tarayıcıda açılır. Renkler, ölçüler, animasyonlar ve sözlerin tonu oradan alınır. **Prototip ile bu dosya çelişirse bu dosya geçerlidir.** Prototip şu konularda eskidir: tek maskot, tanıtım slaytları, "Kaydet" butonlu harcama ekleme, Pro listesi. Prototipteki harcamalar örnektir, uygulama boş başlar.

## Amaç

Kullanıcı parasının nereye gittiğini sıkılmadan fark etsin. Satan taraf sevimli, masum, anime kalitesinde chibi danışmanlardır; eforun çoğu oraya gider. Cinsel hiçbir şey yoktur.

## Kapsam

Kullanıcı gelirini ve harcamalarını elle girer. Hesap, banka bağlantısı, sunucu ve analitik yok. Yatırım tavsiyesi hiçbir yerde yok. Danışman yalnız kullanıcının kendi harcamasını yorumlar.

## Yaklaşımlar

| Konu | Seçilen | Elenen ve neden |
|---|---|---|
| Çizim | Hazır illüstrasyon (PNG pozlar), kullanıcı üretiyor | Kodla pixel art: hızlı ama istenen kaliteye çıkmaz |
| Nesne kurulumu | `get_it` ile singleton | Abstract factory: tek veri kaynağı var, katman iş eklemez |

## Mimari

- **State:** `flutter_bloc`. Cubit'ler: `OnboardingCubit`, `MonthCubit` (ay, gelir, kalemler, harcamalar), `AdvisorCubit` (yer, poz, söz). Sonraki aşamada `CompareCubit`, `ProCubit`.
- **Klasörler:** özellik bazlı (`lib/features/...`), veri için repository katmanı.
- **Singleton:** `AppDatabase`, `BudgetRepository` (sonra `PurchaseService`) `get_it` ile bir kez kaydedilir. Cubit'ler bunları kurucudan alır.
- **Depolama:** `drift` (SQLite).
- **Para:** `int` kuruş, `double` kullanılmaz. Tarih yerel güne göre yazılır.
- **Kurallar:** Danışmanın neye kızıp sevineceği saf Dart sınıfında (`AdvisorRules`), arayüzden ayrı ve testli.
- **Diller:** Türkçe ve İngilizce. Arayüz metinleri `arb` dosyalarında. Para birimi cihaz bölgesinden gelir, ayarlardan değişir.

### Tablolar

| Tablo | Alanlar |
|---|---|
| `settings` | `advisor_id`, `onboarding_done` |
| `months` | `id` (2026-12), `income` (boş olabilir) |
| `categories` | `id`, `name`, `icon`, `sort`, `active` |
| `limits` | `month_id`, `category_id`, `amount` |
| `expenses` | `id`, `category_id`, `amount`, `reason` (need / work / treat / boş = belirtilmedi), `spent_on`, `created_at` |

Yeni ay açılırken gelir ve limitler önceki aydan kopyalanır.

## Danışmanlar

Seçilebilir danışman vardır, hepsi **veridir**: `id`, ad, sözler, görsel klasörü, durum (`hazir` / `yakinda`). Liste `assets/danisman/danismanlar.json` dosyasındadır. Sözler karaktere özgü olduğu için `arb`'de değil, bu dosyada `tr` ve `en` olarak durur.

| id | Kim | Durum |
|---|---|---|
| `kiz` | Kız, adı **Kuru** | hazır (geçici görsel) |
| `erkek` | Erkek | yakında |
| `kedi` | Kedi | yakında |
| `kopek` | Köpek | yakında |
| `sincap` | Sincap | yakında |

"Yakında" olan görünür ama seçilemez. Yeni karakter yalnız veri ve görsel ekleyerek gelir (görsel klasörü `pubspec.yaml`'a bir satır yazılır).

### Görseller

- Tek bileşen: `AdvisorView(advisor, pose)`. Dosya yolunu yalnız o bilir: `assets/danisman/<id>/<poz>.png`.
- **Pozlar:** `selam`, `goz_kirp`, `mutlu`, `zipla`, `vur_yukari`, `vur_asagi`, `uzgun`.
- Saydam zemin, hepsi aynı tuval ve ayak hizasında.
- Vurma `vur_yukari` ve `vur_asagi` arasında 170 ms'de bir geçiştir. Zıplama, nefes ve eğilme `Transform` ile yapılır.
- **Geçici görsel:** bu klasördeki SVG'ler birleştirilip aynı adlı PNG'lere dönüştürülür. Gerçek çizimler aynı dosyaların üzerine yazılır, kod değişmez.
- **İkon da geçicidir:** `ikon_1024.png`, Android ön planı `ikon_on_plan_1024.png`, zemin `#FFD452`.

## Ekran akışı

### Tanıtım

1. **"Danışmanını seç, ilki bizden."** Dokununca karakter kendi sözünü söyler. Altta "Diğerlerini sonra ayrıca alabilirsin".
2. **Gizlilik kartı**, seçilen karakterle: "Yazdıkların sadece bu telefonda. Biz bile göremeyiz." Buton: "Hadi başlayalım".
3. **Maaş** (atlanabilir).
4. **Harcama kalemleri:** hazır liste, kapat veya ekle.

Maaş atlanırsa limit hesaplanmaz; ana sayfada "kalan" yerine "harcanan" görünür ve limit limit uyarısı olmaz. Maaş girilirse başlangıç limitleri prototipteki oranlarla hesaplanır (küçük tutarlarda daha ince yuvarlanır), hepsi değiştirilebilir.

### Ana sayfa

Üstte kalan para, altında kalem kartları, ortada + düğmesi. Danışman kaydırılan listenin içindedir, sürüklenir; bırakılınca en yakın kartın sağına oturur ve o kartı yorumlar.

### Harcama ekleme (3-4 saniyede biter)

1. "+" basınca tutar tuş takımı hemen açıktır (uygulama içi tuş takımı). Altında kalemler en çok kullanılana göre sıralı.
2. Tutarı yaz, kaleme dokun: kaydedilir. "Kaydet" butonu **yok**. Tutar 0 iken kaleme dokunmak kaydetmez.
3. Kısa süre (4 sn) "Geri al" görünür.
4. Kayıttan sonra danışman baloncukta sorar: "İhtiyaç / İş / Kendimi şımarttım". Tek dokunuş, zorunlu değil. Cevaplanmazsa "belirtilmedi" kalır.

### Kalem ayrıntısı

Limit düzenleme, harcama listesi, silme.

## Danışmanın davranışı

| Durum | Poz | Hareket | Söz (Kuru) |
|---|---|---|---|
| Limit aşıldı | vurma, 2,6 sn sonra `uzgun` | Karta vurur, kart titrer | "Pat pat! {kalem} limitini {fark} aştın." |
| Geçen aydan az, limit içinde | `zipla` | Zıplar, kart hafif büyür | "Süper! {kalem} geçen aydan {fark} az." |
| Limit içinde | `selam` | Durur | "{kalem} yolunda. {kalan} daha var." |
| Harcama yok | `selam` | El sallar | "{kalem} için henüz harcama yok." |
| Dokunma | `mutlu` | Zıplar | Sırayla kısa sözler |

- Arada bir `goz_kirp`.
- Uygulama açılınca limiti en çok aşan karta kendiliğinden gider. Aynı uyarı günde bir kez.
- Vurmada kart 340 ms'lik döngüyle 5 kez titrer, her vuruşta `HapticFeedback.lightImpact`.
- Geçen ay verisi yoksa karşılaştırma sözleri kullanılmaz.
- Hareketi azaltma açıksa yalnız poz ve baloncuk değişir.
- Ayarlar'da "Danışmanı sessize al" bulunur. Söz suçlayıcı değil, arkadaşçadır.

## Görünüm

| Ad | Renk | Kullanım |
|---|---|---|
| Güneş | `#FFD452` | Zemin, üst bölüm |
| Erik | `#35193F` | Yazı, ana düğme |
| Mercan | `#FF5A78` | + düğmesi, limit aşımı |
| Nane | `#12A37B` | Limit içindeki çubuk |
| Krem | `#FFF5D1` | Uygulama zemini |

Başlık Baloo 2, metin Nunito. Yazı tipleri uygulama paketine konur.

## Para kazanma

Abonelik yok, hepsi tek seferlik:

| Ürün | Fiyat (USD) | İçerik |
|---|---|---|
| `pro` | 2.99 | Bütün özellikler |
| `karakter_<id>` | 1.99 | Tek karakter |
| `pro_tum_karakterler` | 5.99 | Bütün özellikler ve bütün karakterler, sonradan gelenler dahil |

- İlk seçilen karakter kalıcı bedavadır, ayarlardan bir kez değiştirilebilir.
- Fiyatlar mağazadan okunur. "Satın alımları geri yükle" bulunur.
- Karakter alırken danışman araya girer: "Dur, buna gerçekten ihtiyacın var mı?" "Vazgeçtim" denince zıplar: "Aferin! {fiyat} cebinde kaldı."
- İlk sürümde ekran hazırlanır, gerçek ödeme sonra bağlanır.

**Ücretsiz:** sınırsız kayıt, limitler, danışman, aylık özet, iki ayın toplam karşılaştırması, verimi dışa / içe aktar.
**Pro:** kalem kalem karşılaştırma, ihtiyaç / keyif dağılımı, boşa giden para, 12 aylık geçmiş, öneriler.

Veriler Pro alınmasa da silinmez.

## Veri ve yayın

- Gizlilik sözü doğru kalsın diye işletim sistemi yedeği kapalıdır: Android `allowBackup="false"` ve `dataExtractionRules`, iOS'ta veritabanı klasörü iCloud yedeğinden çıkarılır.
- Yerine ücretsiz "verimi dışa aktar / içe aktar" vardır.
- Mağazada hedef kitle 18+ seçilir; mağaza görselleri çocuklara yönelik durmaz.

## Aşamalar

1. Danışman seçimi ve tanıtım.
2. Ana sayfa ve hızlı harcama ekleme (kalem ayrıntısı dahil).

**Burada durulup gösterilir.** Sonra: karşılaştırma, Pro, satın alma ekranları, ayarlar, dışa / içe aktarma.

## İlk sürümde yapılmayacaklar

Gerçek ödeme bağlantısı, fiş okuma, banka bağlantısı, birden çok cüzdan, bulut eşitleme, kıyafetler, widget.
