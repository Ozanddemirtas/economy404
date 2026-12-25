# economy404

Yalnız telefonda çalışan bütçe takibi. Farkı, harcamana tepki veren chibi danışman.

| Klasör | İçinde |
|---|---|
| `lib/` | `main.dart` prototipi (`assets/uygulama`) tam ekran açar. İlk Flutter ekranları duruyor, `main_eski.dart` ile çalışır. Ekranlar yazıldıkça `main.dart` onlara geçecek, bkz. `docs/MIMARI.md`. |
| `test/`, `assets/`, `android/`, `ios/` | Testler, varlıklar ve platform klasörleri |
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
python prototip/birlestir.py     # prototip/index.html
python apk/hazirla.py            # assets/uygulama, flutter run bunu açar
bash apk/derle.sh                # yalnız deneme APK'sı için
```

Playpen Sans, SIL Open Font License ile dağıtılır (`apk/kaynak/font/OFL-PlaypenSans.txt`).
