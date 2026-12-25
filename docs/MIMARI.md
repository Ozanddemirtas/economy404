# Mimari

Üç durum var: **Kodda** (`lib/` içinde yazılı), **Karar** (konuşuldu, kodda yok), **Öneri** (Ozan'ın onayı bekleniyor).

## Kararlar

| Konu | Karar | Neden | Durum |
|---|---|---|---|
| Karakter | Tek iskelet, tek hareket seti; on karakter yalnız kılıftır | Yeni karakter veri ekleyerek gelir, hareketler bir kez yazılır | Karar |
| Nesne kurulumu | `get_it` ile singleton: `AppDatabase`, `BudgetRepository` | Tek veri kaynağı var, abstract factory iş eklemez | Kodda |
| Durum yönetimi | `flutter_bloc`, ekran başına Cubit | Küçük durumlar, kolay test | Kodda |
| Klasör | Özellik bazlı `lib/features/...`, ortak veri `lib/data` | Bir özellik tek yerde durur | Kodda |
| Depolama | `drift` (SQLite) | Yerel ve tipli, geçiş desteği var | Kodda |
| Sunucu | Yok. Hesap, analitik, internet çağrısı yok | "Yalnız bu telefonda" sözü doğru kalır, sunucu masrafı olmaz | Kodda |
| Para | `int` kuruş, `double` yok | Yuvarlama hatası olmaz | Kodda |
| Zaman | `clock` dışarıdan verilir | Ay sonu ve gün değişimi test edilebilir | Kodda |
| Hesaplar | Saf Dart, arayüzden ayrı (HESAP.md) | Kurallar ekransız test edilir | Bir kısmı kodda |
| Çizim | PNG pozlar yerine `CustomPainter` (`chibi.js` portu) | Karakter yürür, asılır, tırmanır; pozla olmaz | Karar |
| Dil | 39 dil, `gen_l10n` (DIL.md) | | Karar, kodda tr ve en var |
| Ödeme | Aylık ve ömür boyu | | Karar |
| Widget | Önce Android, resim olarak | | Karar |

## Akış

```
drift  →  BudgetRepository  →  MonthCubit  →  ekran
                                   ↓
                         hesap (saf Dart, HESAP.md)
                                   ↓
                             AdvisorCubit  →  ne yapsın, ne desin
                                   ↓
                           ChibiController  →  CustomPainter
```

Cubit kararı verir ("Kozmetik kartına git, kız"). Yürüme, zıplama ve yay hesabı controller'dadır, saniyede 60 kez Cubit durumu yayılmaz.

## Mevcut kodda değişmesi gerekenler

1. **Karakter:** `AdvisorView`, `AdvisorPose` ve PNG'ler yerine `ChibiController` + `ChibiPainter`.
2. **Sözler:** `danismanlar.json` tr ve en tutuyor. 39 dil için ARB'ye taşınır, JSON'da yalnız kimlik ve kılıf kalır.
3. **Kalem adları:** `categories.name` ekranda görünen metni saklıyor. Hazır kalemler için anahtar (`rent`, `market`) saklanır, ad çeviriden gelir. Kullanıcının eklediği kalemde ad olduğu gibi kalır.
4. **Tablolar:** henüz yayınlanmış sürüm yok, şema 1 yeniden yazılabilir.
   - `expenses.reason`: `forced` (mecburi) ve `planned` eklenir.
   - `categories`: `key`, `fixed`, `essential`.
   - `targets` (ay, kalem, hedef): limitten ayrıdır.
   - `gold_circles` (ad, tür, adet, tutar, başlangıç ayı, kendi sırası), `gold_members` (sıra, ad, verilen tutar, tarih), `gold_ledger` (kim, yön, tür, adet, tutar, tarih, vesile). `expenses.source` bu kayıtlara bağlanır.
   - `month_extra` (ay, ek gelir).
   - `goals`, `goal_entries`, `waiting_items` (3 gün), `skipped_items` (vazgeçilen), `advice_uses` (ayda 5 soru).
5. **Maaş** artık zorunlu, `income` boş olamaz.
6. **Font:** Baloo 2 ve Nunito yerine Playpen Sans.

## Öneriler

- **Hesaplar için ayrı paket (`packages/budget_core`):** Flutter'a bağlı olmadığı derleyiciyle garanti olur. Tek uygulama için şart değil, klasör ayrımı da yeter.
- **`PurchaseService` arayüz olarak:** mağaza testte taklit edilir. Pro kontrolü tek yerde, `Entitlements` içinde durur.
- **Karakter motoru ayrı klasörde (`lib/chibi/`), bütçeyi tanımadan:** sonraki uygulamalarda da kullanılabilir.
