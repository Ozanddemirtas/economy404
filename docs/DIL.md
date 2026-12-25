# Dil desteği

39 dil. Kaynak dil Türkçe. Flutter `gen_l10n` ile, `lib/l10n/app_<dil>.arb`.

## Diller ve font

| Diller | Font |
|---|---|
| tr, en, de, fr, es, pt, it, nl, pl, cs, sk, hu, ro, hr, sl, sv, nb, da, fi, et, lv, lt, id, ms, fil, vi | Playpen Sans |
| bg, sr, ru, uk, el | Playpen Sans |
| ar | Playpen Sans Arabic |
| he | Playpen Sans Hebrew |
| hi | Playpen Sans Deva |
| th | Playpen Sans Thai |
| ja | Klee One |
| ko | Gaegu |
| zh-Hans, zh-Hant | LXGW WenKai TC |

Hepsi Google Fonts'ta. Lisans dosyaları (`OFL.txt`) indirilen fontla birlikte alınır ve uygulamanın lisans sayfasına eklenir. Ana font `fontFamily`, diğerleri `fontFamilyFallback`. Çince ve Japonca dosyaları büyüktür: uygulamada geçen karakterlerle küçültülür (`pyftsubset`), kullanıcının yazdığı başka karakter sistem fontuyla görünür.

Playpen'de `₩`, `₱` ve `฿` yok, bunlar yedek fonta düşer.

## Kurallar

1. Kodda görünen metin kalmaz. Karakter sözleri, bildirimler, kalem adları, ekran okuyucu etiketleri ve mağaza ekranı dahil.
2. Cümle parça parça birleştirilmez. `"{ad} limitini {tutar} aştın"` tek anahtardır; kelime sırası dilden dile değişir.
3. Sayıya bağlı her cümle ICU `plural` kullanır (gün, soru hakkı, vazgeçilen şey). Rusça, Lehçe ve Arapçada ikiden fazla biçim vardır.
4. Kullanıcının yazdığı ada ek getirilmez ("Kozmetik'e" değil, "Kozmetik: ...").
5. Tutar, tarih ve yüzde `intl` ile yazılır, "TL" elle eklenmez. **Para birimi dilden ayrıdır:** ilk açılışta bölgeden seçilir, ayarlardan değişir. Kuruşsuz birimler (JPY, KRW, VND) ayrıca ele alınır.
6. Kayıtlar kalem adını değil anahtarını tutar (`rent`, `market`), dil değişince eski kayıt bozulmaz.
7. Arapça ve İbranicede düzen aynalanır: `EdgeInsetsDirectional`, `start/end`. Karakter sola geçer, balon oku ve sayfa kıvrımı da aynalanır. Tutarlar soldan sağa kalır.
8. Karakter adları (Kuru, Mangır, Metelik...) çevrilmez, özel addır.
9. Dil telefonun dilidir, ayarlardan değişir. Desteklenmeyen dil İngilizceye düşer.

## Çevirinin sesi

Samimi, kısa, bir arkadaş gibi. "Sen" biçimi (de: du, fr: tu, es: tú, ru: ты). Kelime kelime değil, o dilde doğal olanı. Para konusunda utandırmaz, suçlamaz. Balon metni en çok 60 karakter, düğme en çok 22.

## Kontrol

- Her dilde anahtar sayısı eşit, `{...}` alanları aynı (test).
- Her dildeki bütün metinlerin karakterleri fontlarda var (test).
- Ekran görüntüsü testi: tr, de, ru, ar, hi, th, ja; taşan yazı yok.
- Yayından önce en az tr ve en bir insan tarafından okunur. Diğerleri makine çevirisi olarak işaretli kalır (`docs/ceviri_durumu.md`).
