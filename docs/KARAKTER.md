# Danışman karakteri: canlı kukla

`prototip/index.html` tarayıcıda açılır ve hareketin kaynağıdır. `chibi.js` aynı karakter motorunun tek başına dosyasıdır. Bu not, TASARIM.md'deki PNG poz kararının yerine geçer: **poz görseli yok, karakter kodla çizilir ve eklemlerinden oynar.**


## Oran: büyük baş, tombul gövde

Bütün karakterler aynı kuralı izler, kaynak `chibi.js`.

- Baş `BAS = 1,2` kat büyür, gövde, kol ve bacak `GX = 0,93`, `GY = 0,82` ile küçülür. Baş, boyun noktasından büyür; boyda baş yaklaşık üçte iki, gövde üçte bir görünür.
- **Yanaklar yuvarlak ve dolgundur, sarkmaz.** `tombul(yol, yanak, çene)` başın alt yarısını yana şişirir, çeneyi yuvarlatır. Karaktere göre `yanak` ve `cene` değerleriyle ayarlanır.
- Allık büyüktür, üstünde küçük parlaklık vardır, başın dışına taşmaz (`o.kafa` ile kırpılır).
- Kollar 1,24 kat kalın, bacaklar kısa ve kalın, göbek yuvarlaktır.
- **Jöle:** inişte, zıplamada ve yürürken göbek ile allık yaylanır (`jl`, en çok %11). Hareketi azalt açıksa oynamaz.

## Neden

PNG pozlar arasında geçiş sert kalır. Burada kol, bacak, kafa, saç ve yüz ayrı oynar; hareketler birbirine karışır, saç gecikmeli savrulur, çizgi 150 ms'de bir hafifçe titreyip kalem hissi verir.

## Tek iskelet, çok kılıf

**Hareket, yüz, zıplama, vurma, sürükleme bir kez yazılır.** Karakter bunların üstüne giyilen veridir; hiçbir hareket kodunda karakter adına göre dal açılmaz.

- **Tek `ChibiController` ve tek `PetController`** get_it'te singleton durur. Danışman değişince controller yeniden kurulmaz, yalnız `look` değişir; süren hareket kaldığı yerden devam eder.
- **İstisna:** seçim ekranındaki küçük resimler. Onlar aynı `ChibiPainter`'ı sabit bir duruşla çizer, singleton'ı kullanmaz ve kendi ticker'ı yoktur.
- **Yeni hayvan eklemek** `fur({...})` çağrısına bir kayıt yazmaktır: renkler, baş yolu, kulak, burun, desen, kuyruk, boyunluk. Dart'ta `FurLook` sınıfı ve sabit kayıtlar olur.

| look | Ad | Tür | Ayırt eden |
|---|---|---|---|
| `kuru` | Kuru | kız | mor saç, mercan kapüşonlu |
| `mangir` | Mangır | oğlan | lacivert saç, nane kapüşonlu |
| `metelik` | Metelik | kedi | mor leke, mercan atkı |
| `papel` | Papel | köpek | sarkık kulak, kıvrık kuyruk, hızlı kuyruk sallama |
| `kumbara` | Kumbara | ayı | kırmızı papyon |
| `lira` | Lira | panda | başında filiz; kapalı göz çizgisi açık renk (`shut`) |
| `zirnik` | Zırnık | eşek | uzun kulak (`tall` ile sahne genişler), yeşil fular |
| `kese` | Kese | kapibara | yarı kapalı göz (`lid`), başında para |
| `florin` | Florin | timsah | dişler, sırt dikenleri, mor papyon |
| `bakir` | Bakır | kurbağa | yukarıda gözler (`ey`), turuncu atkı |

Her danışmanın iki sözü `prototip/index.html` içindeki `ADV` listesindedir: `say` tanışma, `mad` limit aşımı.

### Hayvan gövdesi

- **Tek yumuşak gövde:** `soft(hip)` ayakta yumurta, oturunca yere yayılan armut verir. Aradaki geçiş `hip` değeriyle kendiliğinden olur, ayrı oturma çizimi yoktur.
- **Oturunca** ayak tabanları öne bakar (`sole`, pati yastıklı), eller göbeğin üstünde durur.
- **Yatınca ve uyuyunca** `lie()` çizilir: baş ön patilerin üstünde, arkada yuvarlak sırt, kuyruk arkadan çıkar. `lie` hareketinde iki arka ayak havada sırayla sallanır, uykuda tek ayak yerdedir. Hayvanlarda uyku da bu duruştur; Kuru ve Mangır oturarak uyur.

## Flutter'a aktarma

1. **`lib/features/advisor/chibi/`** altında `chibi.js` birebir Dart'a çevrilir. Sayılar ve yol metinleri değiştirilmez.

| chibi.js | Dart |
|---|---|
| `pts(d)` | Yol metnini nokta listesine açan ve önbelleğe alan fonksiyon (yalnız M L C Q Z) |
| `Pen` | `Canvas` + `Path` çizim yardımcıları (`shape`, `out`, `line`, `limb`, `oval`) |
| `ACTS` | `ChibiAct` enum'u ve her biri için `(t, pose)` fonksiyonu |
| `fur(k)` ve hayvan kayıtları | `FurLook` ve sabit kayıtlar |
| `KURU`, `MANGIR`, `METELIK` | `ChibiLook` alt sınıfları (`back`, `legs`, `body`, `neck`, `head`, `tail`). Mangır, Kuru'nun gövdesini kullanır; renkleri, saçı ve gözü farklıdır |
| `eye`, `brows`, `face` | On üç ifade: open, happy, sleep, angry, worry, wow, squint, sparkle, heart, smug, wink, cry, out (baygın) |
| `C.step(dt)` | `ChibiController.tick(dt)`: hedefe yumuşak yaklaşma, saç yayı, göz kırpma, efektler |
| `C.draw()` | `ChibiPainter extends CustomPainter`, `repaint: controller` |

2. **`AdvisorView`** aynı kalır ama `Image.asset` yerine `RepaintBoundary` içinde `CustomPaint` kullanır. Tek `Ticker` yeter, uygulama arka plandayken ve ekranda değilken durur.
3. **Pozlar hareketlere bağlanır:** `selam`→`wave`, `mutlu`/`zipla`→`joy`, `vurYukari`/`vurAsagi`→`pat`, `uzgun`→`sad`. `gozKirp` kalkar, göz kendiliğinden kırpılır. Yeni hareketler: `idle`, `walk`, `crouch`, `air`, `land`, `held`, `sit`, `lie`, `sleep`, `think`, `write` (elinde açık defter ve kalem, yazar), `nod`, `hmm` (üç nokta), `worry`, `shock`, `faint` (devrilir, gözü X olur, ağzından hayalet çıkar), `hang` (kenara asılı), `climb` (tırmanma, `c.k` 0-1), `ohh` (oturup rahatlama).
4. **Danışman verisi:** `danismanlar.json` kalır, `folder` yerine `look` (tablodaki on değer) gelir, `say` ve `mad` sözleri de buradadır.

5. **Çizim sırası aynen korunur.** Kol eklemsizdir ve gövdeyle tek parça görünür: önce kolun dış hattı, sonra dolgusu, sonra omuz başının gövde rengiyle kapatılması, en son kolun ucu incelen çizgisi. Kaşlar saçtan sonra çizilir. Saçın yüze düşen gölgesi yüz çizgilerinden önce gelir.

## Ekranda gezme

Prototipteki `Pet` sınıfı esastır. Karakterin ayakları kartın üst kenarına basar; her kart bir zemindir.

- **Aynı kartta:** yürür, 88 px/sn.
- **Bir alt karta:** küçük sıçrayışla iner (yerçekimi 1500 px/sn²), inince ezilip toparlanır, kart hafif çöker.
- **Bir üst karta:** tırmanmaz, **zıplar**. 0,17 sn çömelip yaylanır (`crouch`), sonra kartın 30 px üstüne çıkacak hızla fırlar (`v = sqrt(2 * 1500 * (yükseklik + 30))`), aynı yerçekimiyle kartın üstüne konar ve ezilip toparlanır (`land`). Hem kalktığı hem konduğu kart hafif çöker. Birden çok kart varsa sırayla zıplar, ışınlanma yok.
- **Tutulunca:** elden sarkar, hıza göre sallanır, saçı savrulur. Bırakılınca alttaki ilk karta düşer ve o kartı yorumlar.
- **Vurma:** iki elle sırayla, 360 ms'de bir. Kart, el değdiği anda itilir (`onHit`); kendi başına dönen bir titreme animasyonu kullanılmaz. Kart yaylı hareket eder: sertlik 900, sönüm 13. Her vuruşta `HapticFeedback.lightImpact`.
- **İlk söz:** limit aşımında danışmanın kendi `mad` sözü, ardından tutar, ardından yumuşak soru.
- **Boş zamanda:** yürür, oturur, yüzüstü yatıp ayak sallar, düşünür, komşu karta geçer, uzun süre dokunulmazsa uyur.
- **Yeni bir olay** (harcama ekleme, sürükleme, dokunma) süren hareketi hemen keser.
- **Listeyle birlikte kayar.** Kullanıcı kaydırırken karakter listeyi kendine çekmez; otomatik kaydırma yalnız bir kartı yorumlarken ve kart ekranda değilken yapılır.
- **Hareketi azaltma açıksa:** gezme yerine kartın yanında belirir, yalnız yüzü ve sözü değişir.

`AdvisorCubit` kararı verir (hangi kart, hangi söz). Yürüme, düşme gibi kare kare işler cubit'te değil, `PetController`'da olur.

## İkon

`ikon_1024.png` tam ikon. `ikon_on_plan_1024.png` Android ön planı, zemin `#FFD452`. Üst klasördeki eski ikon ve SVG'ler kullanılmaz.

## Bitti sayılması için

- Orta seviye gerçek bir Android telefonda, profil derlemesinde ana sayfa gezinirken kare süresi 16 ms altında.
- Prototiple yan yana açıldığında selam, vurma, zıplama ve düşme aynı görünüyor.
- Liste kaydırma ve karta dokunma karakter yüzünden engellenmiyor.
