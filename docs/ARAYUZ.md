# Arayüz kuralları (sürüm 9)

Kaynak: `prototip/index.html`. Bu dosya önceki sürümün yerine geçer. Hesap kuralları HESAP.md'de, karakter KARAKTER.md'de. Yetişkinler için bir para uygulaması: arayüz düzenli ve bilgi dolu, sıcaklık karakterden gelir.

## Renk

| Renk | Kod | Nerede |
|---|---|---|
| Kâğıt | `#F6F2EA` | Ana sekmelerin arkası. Defter sayfaları `#FFFDF8` |
| Beyaz | `#FFFFFF` | Kartlar, alt menü, pencereler |
| Erik | `#35193F` | Yazı, düğme, özet kartı, balon |
| Krem | `#FFF5D1` | Gizlilik notu, Pro fiyatı |
| Sarı | `#FFD452` | Seçili kalem, hız çizgisi, kavanoz, tanışma dairesi |
| Mercan | `#FF5A78` | Aşım ve artış. Yazıda `#C8274A` |
| Nane | `#12A37B` | İyi durum ve azalış. Yazıda `#0A6B50` |

Kart zeminleri: kırmızı `#FFE3E8`, sarı `#FFF0C0`, yeşil `#E2F5ED`, temel ihtiyaç ve sabitler beyaz. İkincil yazı `#5F5367`, giriş kutusu `#F0EBE1`, ikon kutusu `#E8E0D3`. Kategoriye ayrı renk verilmez, renk riski anlatır. Tek istisna dağılım halkasıdır.

**Zemin dokusu:** erik rengi, %7,5 opaklıkta, elle çizilmiş gibi iki büyük spiral; sağ üst ve sol alt. İçerikle kayar, 770 px'te tekrar eder. Kartların arkasında kalır.

**Zıtlık:** giriş kutularının 1,5 px çerçevesi vardır, ikincil düğmeler çerçeveli beyazdır. Düğme olmayan şey düğmeye benzemez.

## Yazı

Bütün uygulama tek aile: **Playpen Sans** (400-800). Düzgün, okunaklı el yazısı. Arapça, İbranice, Hintçe ve Tayca kendi Playpen dosyasını, Japonca, Korece ve Çince DIL.md'deki yedeği kullanır. Inter, Inter Tight ve Caveat kaldırıldı. Harf aralığı her yerde 0. Fontlar uygulamaya gömülür, internetten inmez. Ana tutar 42, sayfa başlığı 25-26, bölüm başlığı 17, kart durumu 18, metin 15, ikincil 13. Yazılı düğme ve kutulara sabit genişlik verilmez, çeviri uzarsa satır kırılır.

## Dokunma: "plup"

Bütün düğmeler aynı animasyonu kullanır, tek bileşen (`PlupTap`) olarak yazılır. Kaynak: `PLUP`, `plup()`.

- **Basınca:** 80 ms'de 0,92'ye küçülür, parmak kalkana kadar öyle durur.
- **Bırakınca:** 420 ms'de 1,07 x 0,95 > 0,97 x 1,04 > 1,015 x 0,99 > 1 (ezilip uzayan esneme).
- **İkon:** 5 px zıplar, hafif döner, 460 ms.
- **Kabarcık:** düğmenin kenarından 6 küçük halka çıkar, 15 px açılıp 430 ms'de kaybolur. Erik düğmelerde halka sarı, diğerlerinde erik. Sayfa üstü katmanda çizilir, sayfa değişse de tamamlanır.
- Hafif titreşim (`selectionClick`). Ses yok. Cihazda hareketi azalt açıksa hiçbiri oynamaz.

## Tanışma

- Sarı daire, altında **oval** beyaz zemin; karakter bu tepenin üstünde durur. Düz kesik çizgi yok.
- **Balon karakterin yüzünü kapatmaz.** Karakterin boyu, balonun altında kalan yere göre küçülür. 680 px altındaki ekranlarda alt yazı gizlenir. Örnek: `apk/hazirla.py` içindeki `.ob` kuralları.
- Söz davet eder, tehdit etmez: "Merhaba, ben Kuru! Aylık harcamalarını birlikte takip edelim." Her karakterinki `ADV.say`.
- Alt yazı: "Diğerlerini sonra ayrıca alabilirsin, ama ihtiyacın yok."

## Kurulum: hesap defteri

Üstte 11 halkalı spiral, geri oku, dört parçalı ilerleme. İçerik ortalı.

- **Geçiş:** sağ alt köşe kalkar, kıvrım alttan üste yürür, çizgili krem arka görünür, sayfa spiralin üstünden arkaya gider; geri okunda tersi. Sayfa resmi 9 derece eğik 36 şeride bölünür; `f` ile `f + πR` arasındaki kâğıt `R = 62` silindire sarılır. İleri 1080 ms, geri 900 ms, eğri `3x² - 2x³`. Flutter'da `RepaintBoundary.toImage` ve `Canvas.drawVertices`. Çevirme sürerken dokunma alınmaz, hareketi azaltma açıksa çevirme yok.
- **1. Maaş:** karakter `think`. Tutar 0 iken "Devam" basılamaz, atlanamaz. Kutunun altında kilitli krem not: "Bu sana özel. Yazdığın tutar bu telefondan çıkmaz, senden başka kimse göremez. Biz de dahil."
- **2. Kalemler:** dört başlık altında 21 kalem (`GRP`), başta hiçbiri seçili değil. Seçili: sarı zemin, erik çerçeve, onay işareti; zıplama, mühür ve karaktere uçan para.
  - Altta "Aşağıda daha var" düğmesi ve solma; sona gelince kaybolur, dokununca kaydırır.
  - **Karakter başlıkların üstünde durur ve kaydırdıkça aşağı zıplar** (`Yol`). Seçim tepkilerini buradan, balonla söyler.
  - Tepki: 1-3 `nod`, 4-5 `hmm`, 6-9 `shock`, 10 ve üstü bayılma penceresi.
  - **Bayılma hızlı dokunmada kaçmaz:** son dokunuştan 520 ms sonra açılır, dışına basınca kapanmaz, yine de açılmadıysa "devam" düğmesi önce onu gösterir. Bir kez olur; tanıtım baştan başlarsa sıfırlanır.
- **3. Hedefler:** iki bölüm.
  - *Sabit ödemeler* (Kira, Kredi ödemesi, Kart borcu, Abonelikler): tek tutar ve "Ödedim" düğmesi. Boşken 2 px erik çerçeveli beyaz ve boş daire; basınca yeşil `#0F7F61`, onay işareti ve "Ödendi".
  - *Değişen harcamalar*: iki kutu, **Belirlediğin** ve **Ödediğin**.
  - Kart borcunun altında not: "Kartla yaptığın alışverişi ayrıca yazma, iki kez sayılır."
- **4. Sonuç:** karakter üstte sahnede, büyük; tutarlar değiştikçe canlı tepki verir. Altta limitler ve toplam.

| Toplam / gelir | Duruş | Başlık |
|---|---|---|
| 1,5 üstü | `faint`, ağzından hayalet | Bu ay çok açıldık |
| 1 - 1,5 | `worry` | Önce frene basalım |
| 0,9 - 1 | `hmm` | Ucu ucuna yetiyor |
| 0,7 - 0,9 | `nod` | Hedeflerin sığıyor |
| 0,7 altı | `lie`, yatıp iki ayağını sallar | Keyfimiz yerinde! |

- Toplama ödenmemiş sabitler de girer. Burada bayıldıysa ana ekranda yeniden bayılmaz.
- 3. sayfada karakter alt çubukta küçük durur, aynı eşiklerle tepki verir.

## Ana ekran

1. **Üst satır:** hatırlatma zili, ay, kalan gün. Sağı karaktere boş bırakılır.
2. **Özet kartı: paranın havası.** Üstte manzara ve kalan para, altta erik zeminde harcanan / ödenecek / harcama hızı ve ay sonu tahmini (bedavada kilitli). Rakamlar tepelerin üstüne binmez.
   - Hava ruh hâlini izler: `good` güneş ve kuşlar, `ok` açık gökyüzü, `worry` bulutlu, `bad` gece, yağmur, şimşek. Gökyüzü renkleri `gok` tablosunda.
   - Güneş ayın gününe göre soldan sağa ilerler.
   - **Öndeki koyu tepenin sırtı gerçek harcama eğrisidir**, kesik çizgi limitlerin aya eşit yayılmış hâli. Yalnız değişen kalemler girer.
   - Bulut ve yağmur yavaş oynar; hareketi azaltma açıksa durur.
   - **Bir kez anlatılır:** ilk açılıştaki sözler bitince karakter kartın üstüne gelir ve "Bu tepe senin harcaman. Harcadıkça yükselir." ile "Kesik çizginin altında kalırsak iyiyiz." der. Tamamı söylenince kaydedilir (`ipc`), bir daha çıkmaz.
   - **Yedi gün şeridi:** gün gün harcama çubuğu, harcamasız günde yeşil onay. Kullanıcının başladığı günden önceki günler boş kalır, ilk gün harcama yoksa şerit görünmez.
3. **Senin elinde olanlar**, sonra **Temel ihtiyaçlar**: başlıkta toplam. Kart: renkli ikon kutusu, durum cümlesi, harcanan / limit, yüzde halkası. Sıra riske göre.
4. **Son harcamalar:** son beş kayıt.

**Karta dokununca harcama eklenir**, limit değil. Pencerede sırasıyla: "Ne kadar harcadın?" ve "Ekle", kapalı duran "Aylık limiti değiştir", kayıtlar. Ödenmemiş sabitte büyük düğme "20.000 TL ödedim". Limit değişince karakter "limit artık..." der, "Yazdım" demez.

Karakter kartların sağında gezer, kaydırınca peşinden gelir, iki yönde de zıplar. Özet kartı da bir zemindir (artık harcama tepesinin çizgisi, aşağıya bak). Balon erik, saat hizasının altında kalır. Harcama yazmak sevindirmez.

**İyi günler:** `good` hâlde açılışta "Rahatız! 7 gün var, 37.200 TL serbest." der, sevinir, sonra yatıp ayaklarını sallar; boş zamanda da sık sık yatar. Bütün sabitler ödenince "Bütün sabit ödemeler tamam!" diye sevinir. Hedefin her çeyreğinde ve her "Vazgeçtim"de kutlar.

## Ana ekranın arka planı: hava

Bu bölüm eski "özet kartı" yerleşiminin yerine geçer. Manzara kart değildir; durum çubuğunun arkasından başlar, kenardan kenara uzanır. Kaynak: `egri(1)`, `topIn`, `.hero2`, `.dalga`.

- Üstten alta: başlık ve zil gökyüzünün üstünde, kalan para, dağlar, ön tepe, erik zemin üstünde üç sayı ve Pro satırı, dalgalı kâğıt kenarı, sonra kartlar.
- **Hava paranın hâlidir** (`econ`): iyi = güneş ve kuşlar, normal = açık, sıkışık = kapalı, eksi = gece, yağmur, şimşek. Eksideyken durum çubuğu ve başlık beyazdır.
- **Bulut sayısı yüzdeye bağlıdır:** iyi ve normal hâlde `1 + floor(limitin dolan kısmı x 4)`, 1 ile 5 arası.
- Güneşin yeri ayın günüdür, ön tepe birikmiş harcamadır, kesik çizgi limittir.
- **Karakter ön tepenin çizgisinde durur** (`tepeY(x)`), yürürken çizgiyi izler. Konunca yalnız ön tepe sarsılır.

## Sekme değişince zıplama

Kaynak: `gir`, hareketler `hang`, `climb`, `ohh`.

- Yeni sayfa sekmenin yönünden 70 px kayarak 300 ms'de gelir. Karakter ters yandan yay çizerek atlar (soldan 660 ms, sağdan 520 ms).
- **Uzun hâl:** kenarı son anda yakalar, "Düşüyorum!" der, 1,3 sn asılı kalır, ayakları çırpınır, bir ara eli kayar. 0,95 sn'de tırmanır: yarıya çıkar, biraz kayar, bir ayağını atıp çıkar. Oturur, alnını siler, "Ohh, düşmedim!" (`OH`), 2,6 sn. Kart her tekmede sarsılır.
- **Kısa hâl:** aynı atlayış, temiz iniş.
- Uygulama her açıldığında her sekmenin ilk ziyareti uzun, sonrakilerin %35'i uzun, gerisi kısa.
- Hiçbir zaman bekletmez: kullanıcı yazınca, dokununca ya da sekme değiştirince yarıda kesilir.

## Telefon ana ekranı widget'ları

Kaynak: prototipte "Telefon ana ekranı, widget" düğmesi, `ev`, `evAc`.

| Widget | Boy | İçerik | Dokununca |
|---|---|---|---|
| Ay özeti | 4x2 | Hava manzarası, kalan para, günlük pay, köşede ruh hâline göre karakter | Bu ay |
| Harcama yaz | 2x1 | Karakter yüzü ve artı | Doğrudan harcama ekleme |
| Limitler | 2x1 | Harcanan yüzde halkası, en riskli üç kalem | Karşılaştır |

- Widget canlı çizim değil **resimdir**, animasyon oynamaz. `home_widget` paketi, `renderFlutterWidget` ile üretilir.
- Her kayıtta yenilenir. Kayıtta ayrıca sonraki 7 günün resmi önceden üretilir (harcama yokmuş gibi); telefon gece yarısı o günün resmine geçer. Günlük pay ve güneş böylece uygulama açılmadan doğru kalır. 7 gün sonra "Uygulamayı aç, güncelleyeyim" görünür.
- **Tutarı gizle:** ayarlarda bir anahtar. Açıkken tutar yerine "Yolunda gidiyoruz" gibi söz ve "Görmek için dokun" yazar.
- Üçü de bedava.
- Önce Android. iPhone ayrı bir WidgetKit eklentisi ve App Group ister, ikinci adımdır.

## Alt menü

Bu ay, Alayım mı?, artı, Karşılaştır, Hedef. Ekranın altına oturan beyaz zemin, üst kenarı 2,4 px erik mürekkep çizgisi. Kaynak: `navCiz`, `navKur`.

- Çizgi seçili sekmenin altında 20 px, artının altında 11 px yükselir (özet kartındaki tepelerin aynısı).
- Seçili sekmenin ikonu tepedeki **sarı paranın** içindedir (46 px, erik çerçeve).
- Sekme değişince para eskisinden yenisine 470 ms'de yay çizerek ve dönerek sıçrar, tepe peşinden gelir. Konunca ezilir ve esner, yaklaşık 0,5 sn.
- Artı: 54 px erik daire. İçerik alttan 112 px boşluk bırakır.

## Serbest karakter: Alayım mı?, Karşılaştır, Hedef

Bu sekmelerde renkli karakter kutusu **yoktur**. Kaynak: `Gez`.

- Solda başlık, sağda karakter; karakter ilk kartın üst kenarında durur. Sayfanın açıklaması onun balonudur.
- Gezer, oturur, yatar, tutulup başka karta bırakılır, kaydırınca görünen karta iner. Her kartın bırakılınca söylenen bir cümlesi vardır (`data-l`).
- Yazılana tepki verir. Fiyat yazılınca yalnız emeği söyler ("Bu 2 günlük emeğin."), kararı söylemez; karar soru hakkıyla verilir.
- Ana sayfa kısa ekranlar dışında kaydırmadan sığar: Hedef kurma, Hedef tanıtımı, soru sonucu.

## Alayım mı?

Ayda 5 soru bedava. Giriş: form, "Almayarak kurtardığın", beklettiklerin, vazgeçtiklerin. "Danışmanına sor"a basınca karakter 1,25 sn deftere yazar ("Dur, hesaplıyorum..."), sonra sonuç gelir.

Sonuç: başlık cevabın kendisidir, balon nedenini söyler. Altında ürün, tutar, harcayabileceğinin ne kadarını aldığı ve dokununca anlatılan üç ölçü.

- **Olumlu** (Al gitsin!, Alabilirsin, Bunu hak ettin): karakter sevinir, çevresinden para fışkırır, çubuk nane. Büyük düğme "Aldım, deftere yaz"; altında "3 gün bekle" ve "Vazgeçtim". "Mecburum" görünmez.
- **Diğerleri:** büyük düğme "3 gün sonra bana sor", altında Vazgeçtim, Aldım, Mecburum.
- Onay verilen ürün deftere yazılınca karakter "... hayırlı olsun!" der, **sonradan kızmaz**. Limit aşıldıysa yalnız hatırlatır.
- Vazgeçince pencere açılmaz: karakter kutlar, paralar "Almayarak kurtardığın"a uçar.

## Hedef (Pro)

Kavanoz ve karakter ilk kartın üstünde yan yana durur, arkalarında kutu yok. Kavanoza dokununca sallanır. Para eklenince karakterin elinden kavanoza uçar; art arda eklemeler 0,95 sn beklenip tek seferde yenilenir.

Kurulum tek ekrana sığar: altı hazır hedef, ad, tutar, süre, "Kavanozu aç". Hazır hedefe dokununca karakter laf atar (`HEDT`). Tutar ya da süre değişince "Ayda 3.350 TL ayırman yeter." der; gelirin %30'unu geçerse süreyi uzatmayı önerir.

Sonra: ilerleme çizgisinde dört durak, hedef / kalan / ayda gereken, hızlı ekleme, kavanoza düşenler. Her çeyrekte kutlama penceresi. Bedavada aynı sekme tanıtım gösterir.

## Karşılaştır

Üstü ana ekranla aynı hava sahnesidir (`sahne`, `egri(2)`), kart yoktur.

- **Dağılım halkası gökteki güneştir:** solda, krem dairenin üstünde, 162 px, hafif parıltılı. Sahnede ayrıca güneş ya da ay çizilmez.
- Öndeki tepe sabit ve yumuşaktır (`tepeH`), harcama eğrisi değildir. Karakter sağda bu tepede durur.
- İlk beş kalem ve "Diğer", tepenin içindeki erik zeminde iki sütun durur. Kaleme ya da dilime dokununca dilim kalınlaşır, diğerleri solar, ortadaki tutar değişir, karakter yorumlar.
- Altında kâğıt zeminde: kalem kalem fark, neden harcadın, 12 ay (Pro). İlk ayda kıyas yok, yalnız tutarlar. Satırlara da dokunulur; karakter tepedeyse yerinden kalkmadan konuşur, rakamların üstüne inmez.
- Harcama yoksa halka boş, "Harcama yazınca dilimler burada görünür." yazar.
- Temel ihtiyaca olumsuz yorum yapılmaz.

## Konuşma balonu

- **Balon hiçbir yerde sürekli açık kalmaz.** Her söz bir kez söylenir, okunacak kadar durur (en az 3,4 sn, uzun sözde harf başına 75 ms) ve kapanır. Boşta gezerken karakter konuşmaz.
- Sayfanın sözü, uygulama açık kaldığı sürece aynı metinle bir kez söylenir; sekmeye dönünce tekrarlanmaz. Metin değişirse (yeni harcama, yeni hâl) yeniden söylenir. Kaynak: `dedi`.
- Kullanıcı duymak isterse karaktere dokunur.
- Hiçbir ekranda dışarı taşmaz: genişliği karakterin yanında kalan yere göre daralır, metin satır kırar, kenara en az 8 px kalır. Bütün diller için geçerlidir.
- Karşılaştır'da karakter tepedeyken balon başının üstündedir, oku aşağı bakar. Diğer yerlerde yanındadır.
- Gece havasında balon krem, yazısı erik olur.

## Pro ekranı

Tam sayfa: sarı oval tepede `hmm` duruşu, "Dur, buna gerçekten ihtiyacın var mı?", dört özellik, iki fiyat, "Evet, var" ve "Haklısın, vazgeçtim".

## Altın günü ve altın defteri

Kaynak: `altin`, `gunYaz`, `kisiYaz`, `toplaS`, `verYaz`. Ana ekranda "Altın günü" kartından ya da alttaki "Altın defteri" düğmesinden açılır.

- **Gün:** kişi sayısı ay sayısıdır (2-24). Başladığı ay, her ay verilen (para, gram, çeyrek, yarım, tam), TL karşılığı, her ayın sahibi, kullanıcının kendi ayı. Birden çok gün olabilir.
- Üstte ay ay yuvarlaklar: verilen yeşil onay, kendi ayı sarı altın, geçmiş ve yazılmamış ay pembe, bu ay çerçeveli.
- "Sıran" ve "Toplayacağın" hep görünür. Büyük düğme bu ayın işidir: "Elif için verdim, 9.500 TL" ya da "Topladım, 66.500 TL".
- "Kime, ne zaman verdin?" listesinde her kişinin adı, verilen tutar ve tarih düzenlenir, geri alınır.
- **Altın defteri:** günden bağımsız kayıt. Kim, verdim ya da aldım, ne, kaç tane, TL karşılığı, tarih, vesile (düğün, nişan, doğum, sünnet, borç).

## Kaydı düzeltme

"Son harcamalar"da ve kalem penceresinde her satır dokunulur. Tutar, kalem, gün ve neden değişir ya da kayıt silinir. Altın günü ödemesi kendi sayfasında, altın defteri kaydı kendi penceresinde düzelir.

## Akıcılık

- Karakter saniyede en çok 34 kez çizilir, yeri her karede güncellenir. Aynı yolun titremeli hâlleri saklanır (`yollar`), piksel yoğunluğu 2 ile sınırlıdır. Flutter'da karşılığı: `Path` önbelleği ve karakterin ayrı `RepaintBoundary` içinde olması.
- Ekran dışındaki karakter çizilmez, sayfa çevrilirken karakterler durur.
- Sürekli oynayan zemin yoktur (bulutlar durur, yağmur adımlıdır). Kaydırırken hiçbir şey yeniden hesaplanmaz.

## Hatırlatmalar

- **Günde en fazla bir bildirim.** Akşam yoklaması varsayılan 20.30; o gün harcama yazıldıysa gönderilmez. Aynı gün 3. gün bildirimi varsa yoklama gönderilmez.
- **3. gün:** "Ayakkabı hâlâ aklında mı? 3 gün doldu." Dokununca doğrudan sonuç ekranı açılır.
- Yoklama sözleri dönüşümlü: `YOK`. Üst üste 5 yoklama cevapsız kalırsa haftada ikiye iner.
- Yerel bildirimdir, sunucu yok. İzin ilk açılışta değil, ilk "3 gün sonra bana sor"da ya da zilde istenir.
- Zil penceresi: iki anahtar, saat, örnek görünüm.

## Kurallar

- Metinler kodda durmaz, DIL.md'ye uyar.
- Uygulamada örnek veri bulunmaz. `ORN`, `demo()` ve sunum düğmeleri aktarılmaz.
- Kenar boşluğu 16, kartlar arası 10, bölüm arası 20, kart köşesi 22-26, düğme 16, en küçük dokunma alanı 44.
