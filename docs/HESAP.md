# Hesap kuralları

Arayüzden bağımsız, saf fonksiyonlar. Tutarlar kuruş, `int`. Kaynak: `prototip/index.html` içindeki `norm`, `tek`, `olagan`, `oner`, `ref`, `buyuk`, `econ`, `tahmin`, `karar`. ARAYUZ.md ile çelişirse bu dosya geçerlidir.

## Kavramlar

- **Hedef** (bu dosyada `normal`): kişinin o kalem için belirlediği aylık tutar. Kurulumda kendisi yazar ("Belirlediğin"). Uygulama kimseye "makul" tutar dayatmaz.
- **Sabit ödeme:** Kira, Kredi ödemesi, Kart borcu, Abonelikler. Tek tutarı vardır, ayda bir kez ödenir; ödenmediyse "ödenecek"tir. Yüzde ve risk rengi almaz.
- **Serbest para:** gelir eksi harcanan eksi ödenecek sabitler. Günlük harcanabilir ve ay sonu tahmini bundan hesaplanır.
- **Tek seferlik gider:** `mecburi` ya da `planlı` işaretli kayıt. Kalan paradan düşer; kalemin rengine, limitine, normaline ve ay karşılaştırmasına **girmez**.
- **Olağan harcama:** kalemin toplamı eksi tek seferlikler.
- **Temel ihtiyaç:** Kira, Faturalar, Market, Ulaşım, Kredi ödemesi, Kart borcu, Sağlık, Çocuk, Eğitim, Evcil hayvan, Araba. Hep gri, hep altta, karakter bunlara kızmaz.
- **Kısılabilir:** diğer hepsi ve kullanıcının eklediği kalemler.

## Hedefin güncellenmesi

- İlk ay kullanıcının yazdığı. Boşsa maaştan kaba pay (`KAL`), yalnız limit önermek için; ekranda "hedefin" diye gösterilmez.
- Uygulama hedefi kendi başına değiştirmez. 3 kapanmış aydan sonra son 6 ayın olağan harcamasının **medyanı** hedeften %20'den fazla saparsa ay başında önerir: "Market için hedefin 8.000, son aylarda ortalama 9.600 gitti. Güncelleyeyim mi?"
- Sabit ödemeler her ay kendiliğinden "ödenecek" olarak gelir.

## Beklenmedik gider

Yeni kayıt şu eşiği geçerse sorulur (sabit ödemeler hariç):

- Normali biliniyorsa: `tutar >= max(normal * 1.5, normal + maaş * 0.04)`
- Bilinmiyorsa: `tutar >= max(maaş * 0.2, limit * 1.5)`

Karakter önce kızmaz, endişeyle sorar: "Bu her zamankinden çok. Kötü bir şey mi oldu?" Alttaki kutuda "Mecbur muydu?" çıkar, 14 sn durur.

| Cevap | Sonuç |
|---|---|
| Mecburdu | Tek seferlik. "Geçmiş olsun" (kaleme özel söz, `GECMIS`), sonra "Not aldım, hedefine saymadım." |
| Planlıydı | Tek seferlik. "Planlıysa sorun yok." |
| Keyfiydi | Olağan harcama. Kısılabilir kalemse normal kurallar işler. |
| Cevap yok | Olağan sayılır, kalem ayrıntısından sonra değiştirilebilir olmalı. |

Kartta altta "Tek seferlik 72.000 TL" yazar.

## Limit önerisi

1. Temel ihtiyaçlar: `max(olağan, normal)`. Sabit giderlerde yazılan tutar.
2. Kalan yer: `maaş * 0.95 - temel ihtiyaçlar - tek seferlikler - sabit giderler`.
3. Kısılabilir kalemler: `normal * k`, `k = min(1, kalan yer / kısılabilir normallerin toplamı)`, 100 TL'ye aşağı yuvarlanır, olağan harcamanın altına inmez.

Yani para yetmiyorsa kira ya da mama değil, kozmetik ve teknoloji kısılır.

## Renk (yalnız kısılabilir kalemler)

`oran = olağan / ölçü`. Ölçü limittir; maaş aşıldıysa ve normali biliniyorsa normaldir. 0,75 altı yeşil, 1'e kadar sarı, üstü kırmızı. Sıra: kırmızı, sarı, yeşil, gri.

## Ruh hâli

- `bad`: kalan eksi ve bu eksi tek seferliklerden **kaynaklanmıyor**.
- `worry`: eksi ama tek seferlikler olmasa artıda olurdu ("Bu senin suçun değil"); ya da kalan maaşın %10'undan az, harcama takvimin 12 puan önünde, kırmızı kart var, Pro'da ay sonu tahmini yetmiyor.
- `good`: takvimin 10 puan gerisinde ve tek seferlik yok. Diğerleri `ok`.

## Ay sonu tahmini (Pro)

Günlük hız = sabit ve tek seferlik dışı harcama / geçen gün. `gün = kalan / hız`. Yetmiyorsa "Bu hızla paran 29 Aralık günü biter", yetiyorsa "Bu hızla ay sonunda X artar".

## Alayım mı?

Girdi: ad, fiyat. Gösterilen: maaştaki payı, kaç günlük emek (`fiyat / (maaş / 30)`), alırsa günde kalan ya da kaç TL eksik.

`harcanabilir = serbest para - temel ihtiyaçların harcanmamış limitleri`. Kira ödenmeden ya da market parası ayrılmadan "alabilirsin" denmez. `oran = fiyat / harcanabilir`

| Oran | Başlık | Duruş |
|---|---|---|
| 0,08'e kadar | Al gitsin! | `joy` |
| 0,2'ye kadar | Alabilirsin | `joy` |
| 0,5'e kadar, 3 gün beklemiş | Bunu hak ettin | `joy` |
| 0,2-0,5, vazgeçilenlerin toplamı fiyatı karşılıyor | Bunu hak ettin | `joy` |
| 0,5'e kadar | Bir düşünelim | `hmm` |
| 1'e kadar | Bizi zorlar | `worry` |
| üstü ya da harcanabilir yok | Paramız yok | `shock`, sonra `sad` |

İlk üç başlık olumlu cevaptır. Olumlu cevapla alınan ürün `buyuk` ise sorulmadan `planlı` yazılır.

- **3 gün bekleyelim:** listeye girer, 3. gün yerel bildirim gelir.
- **Vazgeçtim:** `joy`, tutar "Almayarak kurtardığın" toplamına ve varsa hedefe eklenir.
- **Aldım:** tutar dolu gelen harcama ekleme açılır.
- **Mecburum:** aynı ekran, kayıt mecburi yazılır, karakter sorgulamaz.
- Bedavada ayda 5 soru, Pro'da sınırsız. Bekletilene tekrar bakmak hak yemez.

## Altın günü

- Bu ayın borcu: her gün için, ay sürüyorsa, sıra kullanıcıda değilse ve henüz verilmediyse aylık tutar. "Ödenecek"e eklenir, serbest paradan düşer.
- Verilince kalemin harcamasına tek kayıt girer (gün, kişi adı). Geri alınınca aynı kayıt silinir. Geçmiş ayların kaydı bütçeyi etkilemez.
- Sıra kullanıcıdaysa o ay borç yoktur. Toplayacağı: `aylık tutar x (kişi - 1)`.
- "Topladım" üç yol sunar: bu ayın bütçesine ekle (`ek`, yalnız o ay geçerli gelir), kavanoza at (Pro ve hedef varsa), kenarda dursun.
- Temel ihtiyaç grubundadır: söz verilmiş ödemedir, karakter kızmaz.
- Altın defterine bu ay "Verdim" yazılırsa ve "Bu ayki bütçemden düş" açıksa Hediye kalemine `planlı` girer.

## Ay değişimi

Ay başında kalemlerin olağan harcaması "geçen ay" olur, kayıtlar sıfırlanır, limitler kalır, soru hakkı 5'e döner, `ek` sıfırlanır, ayın toplamı 12 aylık geçmişe yazılır. Beklettiklerin gün gün azalır.

## Ücret

| Ürün | Tür | Fiyat |
|---|---|---|
| Pro aylık | abonelik | 1,99 $ |
| Pro ömür boyu | tek sefer | 7,99 $ |
| Tek karakter | tek sefer | 1,99 $ |
| Her şey: Pro ömür boyu ve bütün karakterler | tek sefer | 12,99 $ |

- **Pro:** sınırsız "Alayım mı?", ay sonu tahmini, hedef ve kumbara, 12 aylık geçmiş.
- **Bedava:** geri kalan her şey; kalem kalem karşılaştırma, "Neden harcadın?", yedek ve ay özeti kartı dahil.
- Satın alma ekranında karakter "Dur, buna gerçekten ihtiyacın var mı?" der. "Haklısın, vazgeçtim" deyince "Aferin! 7,99 $ cebinde kaldı."
- `docs/eski/TASARIM.md` eski fiyat ve Pro listesini taşır, geçersizdir.

## Test örnekleri (maaş 45.000)

1. Araba normali 4.000, olağan 3.500, yeni 72.000 kayıt: sorulur. "Mecburdu" sonrası kart 3.500 harcandı, tek seferlik 72.000; ruh hâli `worry`, `bad` değil.
2. Evcil hayvan normali 4.000, yeni 20.000: aynı davranış.
3. Kozmetik normali 1.500, yeni 23.000, "Keyfiydi": kırmızı.
4. Temel ihtiyaçlar 44.000 ise kısılabilir limitler olağan harcamada kalır.
5. Maaş 70.000; ödenmiş 51.000, ödenecek sabit 10.900: serbest 8.100. Dışarıda yemek hedefi 4.600'e 7.000 daha yazılırsa harcanan 58.000 olur, kart kırmızıya döner.
6. Yalnız limit değiştirmek harcananı ve kalan parayı değiştirmez.
7. Harcanabilir 7.292: 364 "Al gitsin!", 1.093 "Alabilirsin", 5.833 "Bizi zorlar", 10.208 "Paramız yok" ve 2.916 eksik. 2.916 için vazgeçilenler 6.000 ise "Bunu hak ettin", 0 ise "Bir düşünelim".
