# economy404

Yalnız telefonda çalışan bütçe takibi. Farkı, harcamana tepki veren chibi danışman.

| Klasör | İçinde |
|---|---|
| `lib/`, `test/`, `assets/`, `android/`, `ios/` | Flutter uygulaması (paket adı `budgettrack`). Tasarımın ilk hâlindedir; yapılacaklar `docs/MIMARI.md`'de. |
| `docs/` | Kurallar: MIMARI, ARAYUZ, HESAP, KARAKTER, DIL. Çelişkide HESAP geçerlidir. `docs/eski/` yerine yenisi yazılmış ilk notlardır, kural sayılmaz. |
| `prototip/` | `index.html` tarayıcıda açılır. Kaynağı `kaynak/`, birleştirme `birlestir.py`. |
| `ikon/` | Uygulama ikonu ve Android ön planı |
| `apk/` | Arkadaşlara gönderilen deneme APK'sı ve derleme dosyaları |

`apk/kuru-deneme.apk` prototipin paketlenmiş hâlidir, Flutter uygulaması değildir. Bildirim, ana ekran widget'ı ve gerçek satın alma yoktur.

## Uygulamayı çalıştırmak

```
flutter pub get
flutter test
flutter run
```

## Prototipi değiştirmek

```
python prototip/birlestir.py
python apk/hazirla.py
bash apk/derle.sh
```

Playpen Sans, SIL Open Font License ile dağıtılır (`apk/kaynak/font/OFL-PlaypenSans.txt`).
