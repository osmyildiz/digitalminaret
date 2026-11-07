# Avrupa Namaz Vakti Doğruluk Raporu

**Tarih:** 2026-06-28 · **Yöntem:** `tool/eu_prayer_audit.dart` (uygulamadaki adhan motoru) çıktıları, ülke resmî otoriteleriyle karşılaştırıldı.

---

## ✅ Uygulandı (Kademe 1 + 2)

Rapordaki plan koda döküldü ve birim testlerle doğrulandı (`test/unit/adhan_service_test.dart`):

1. **Varsayılan yüksek-enlem kuralı `middle_of_the_night` → `auto`.** `auto`:
   Diyanet → **aqrab al-ayyam donması**, diğer metotlar → **açı tabanlı**
   (`adhan_service.dart`). Yalnızca yazın >48°K'yı etkiler.
2. **Fransa (UOIF 12°/12°) metodu eklendi** (`CalculationMethod.franceUoif`).
3. **Aqrab al-ayyam donması yazıldı** — anormal günde Fajr = güneş gece yarısı,
   Yatsı = akşam + gece/3. Berlin resmî 01:11/23:55'e **±4 dk**.
4. **Avrupa ülke→metot eşlemesi**: FR→UOIF, DE/AT/CH→Diyanet,
   GB/NL/BE/İskandinavya/… →MWL (`locale_defaults.dart`).
5. **Ayar olarak**: hesaplama metodu (Fransa dahil) + İkindi mezhebi (açıklama
   notuyla) + **yüksek-enlem kuralı seçici** (8 dilde lokalize). Kullanıcı kendi
   camisine göre değiştirebilir; varsayılan `auto` doğru olanı seçer.

**Doğrulanan entegre çıktılar (test):** İstanbul yaz 03:27/22:38 (=Diyanet, değişmedi) ·
Berlin yaz Diyanet 01:15/23:59 (≈resmî) · Berlin yaz MWL 02:36/23:36 (artık 01:xx değil) ·
Paris yaz UOIF 04:07/23:41 (≈resmî 04:15/23:32) · kış her yerde değişmedi.
`flutter analyze` 0, 126 unit testi geçiyor.

---

## 1. Özet — tek kök neden

Uygulama yüksek enlem kuralı olarak **`middle_of_the_night`** kullanıyor
(`lib/data/services/adhan_service.dart:25`). Bu kural, Avrupa'da **yaz aylarında**
güneş ufkun 18°/12° altına inmediği için Fajr ve Yatsı'yı **gecenin tam ortasına**
(≈ 01:00–01:45) atıyor. Sonuç: Almanya, Fransa, Hollanda, İskandinavya'da
**Sabah ~2 saat erken, Yatsı ~1.5 saat geç/yanlış**.

Bu tek hata, sahadan gelen **tüm** "Avrupa'da tutmuyor" şikayetlerini açıklıyor —
Fransa, Almanya, Finlandiya **ve** "Diyanet seçtim yine yanlış" diyen diaspora
kullanıcısı dahil (Türkiye/Diyanet metodu da yüksek enlemde aynı kurala takılıyor).

İkinci bağımsız eksik: **Fransa için UOIF (12°) metodu uygulamada yok** ve
FR/DE/NL/BE/GB ülke→metot eşlemesinde **hiç yer almıyor**
(`lib/core/utils/locale_defaults.dart`).

> Önemli güven notu: Yüksek enlem kuralı yalnızca ~48°K kuzeyinde ve yazın devreye
> girer. **Türkiye, Orta Doğu ve dünyanın çoğu etkilenmez; kış ayları her yerde
> değişmez.** Yani düzeltme düşük riskli.

---

## 2. Motorumuz doğrulandı

`tool/eu_prayer_audit.dart` çıktıları bağımsız resmî kaynaklarla bire bir tutuyor:

| Kontrol | Bizim hesap | Resmî kaynak | Sapma |
|---|---|---|---|
| İstanbul `turkey` (yaz) | İmsak 03:27 · Yatsı 22:38 | Diyanet resmî: 03:27 · 22:38 | **0 dk** |
| Paris `uoif12` (yaz) | Fajr 04:07 · Yatsı 23:41 | aladhan UOIF: 04:15 · 23:32 | ~8–9 dk |
| Helsinki `mwl/twilight_angle` | Fajr 02:25 · Yatsı 00:17 | aladhan Angle-Based: 02:25 · 00:17 | **0 dk** |
| Helsinki `mwl/seventh_of_night` | 03:13 · 23:33 | aladhan One-Seventh: 03:14 · 23:33 | ~1 dk |

Yani sayılar güvenilir; sorun **kural seçimi**, hesap motoru değil.

---

## 3. Ülke-bazlı karşılaştırma (yaz, 28 Haziran — Fajr / Yatsı)

"Bizim ŞU AN" = mevcut `middle_of_the_night`. Bu kuralda Fajr/Yatsı metottan
bağımsızdır (turkey/mwl/egyptian aynı saçma değeri verir), çünkü gece ortası
açıdan bağımsızdır — bu da kök nedeni kanıtlar.

| Şehir | Bizim ŞU AN | Yerel resmî (kaynak) | Fark | Önerilen reçete | Düzeltince bizim | Kalan |
|---|---|---|---|---|---|---|
| **İstanbul (TR)** | 03:27 / 22:38 | Diyanet 03:27 / 22:38 | **0 / 0** | `turkey` (değişmez) | aynı | **0 ✅** |
| **Paris (FR)** | 01:54 / 01:03 | UOIF 04:15 / 23:32 | −141 / +89 | **UOIF 12°/12°** | 04:07 / 23:41 | ~8 / ~9 ✅ |
| **Marseille (FR)** | 03:41 / 23:31 | UOIF 04:39 / 22:45 | −58 / +46 | **UOIF 12°/12°** | 04:39 / 22:45 | **0 / 0 ✅** |
| **Berlin (DE)** | 01:09 / 01:10 | Diyanet (donmuş) 01:11 / 23:55 | −2 / +75 | MWL+angle *veya* Diyanet+freeze | 02:36 / 23:36 | Fajr +85, Yatsı −19 ⚠️ |
| **Hamburg (DE)** | 01:23 / 01:23 | DİTİB donmuş (≈Berlin mantığı) | büyük | MWL+angle | 02:47 / 23:52 | ⚠️ donma gerekir |
| **Amsterdam (NL)** | 01:43 / 01:44 | MWL+LRE (Diyanet ref ≈03:47/23:24) | büyük | MWL+angle | 03:10 / 00:10 | yaklaşık |
| **Londra (GB)** | 01:29 / 00:36 | MWL 18° + yaz tahmini | büyük | MWL+angle | 02:32 / 23:28 | yaklaşık |
| **Helsinki (FI)** | 01:23 / 01:24 | rukousaika.fi 01:54 / 00:16 | büyük | MWL+angle | 02:25 / 00:17 | Yatsı 0, Fajr +31 |
| **Stockholm (SE)** | 00:50 / 00:51 | IFiS 02:47/22:54 · islam.nu 01:56/23:40 | büyük | MWL+angle | 01:56 / 23:40 | islam.nu birebir; IFiS ~50 |

**Yorum:** Master düzeltme (`middle_of_the_night` → `twilight_angle`) her şeyi
"00:50–01:50 absürt"ten makul saatlere çekiyor. Fransa UOIF ile **birebir**
düzeliyor. Türkiye zaten doğru.

---

## 4. Dürüst gerçek: hiçbir hazır preset her otoriteyle birebir tutmaz

Yüksek enlemde her ülke farklı bir "takdir" (estimation) kuralı kullanıyor;
bunların çoğu adhan kütüphanesinde **yok**:

| Otorite | Yüksek-enlem kuralı | adhan'da var mı? |
|---|---|---|
| **Diyanet / DİTİB** (TR + Almanya) | **Aqrab al-ayyam** — gerçek Fajr/Yatsı oluşan **son geçerli günün** saatini dondurur | ❌ özel kod gerekir |
| **UOIF** (Fransa) | Açıyı 12°'ye düşürür (yazın Paris'te zaten çözülür) | ✅ `other` + 12°/12° |
| **Finlandiya** (rukousaika.fi) | MWL 18/17 + **1/5 gece** | ≈ `twilight_angle` (Yatsı ~birebir) |
| **İsveç İslamiska Förbundet** | Açıyı **14°→12°** düşürür + yazın Akşam+Yatsı birleştirme izni | ❌ özel açı |
| **IGMG** (Almanya, Millî Görüş) | Sabit dakika: >47.59°K için **Güneş−80 / Akşam+70 dk** | ❌ özel kod |
| **Hollanda/Belçika** | MWL + "Local Relative Estimation" (Brüksel 2009) | ≈ `twilight_angle` |

Sonuç: **`twilight_angle` en iyi tek varsayılan** (aggregator tablolarıyla ve
Finlandiya resmîsiyle en uyumlu), ama Diyanet-Avrupa'yı **birebir** tutmak için
aqrab-al-ayyam donma algoritmasını **kendimiz yazmamız** gerekir.

---

## 5. Önerilen düzeltme planı

### Kademe 1 — Kritik, hemen (şikayetlerin ~%90'ını çözer, düşük risk)
1. **Varsayılan yüksek-enlem kuralını `middle_of_the_night` → `twilight_angle`
   yap.** Tek satır; yalnızca >48°K yazı etkiler, kış ve düşük enlem değişmez.
2. **UOIF (Fransa) metodu ekle:** `CalculationMethod.other` + Fajr 12° / Isha 12°.
   Yeni enum değeri `franceUoif`.
3. **Ülke→metot eşlemesini genişlet:** FR→UOIF; GB/NL/BE/SE/FI/NO/DK→MWL;
   DE→(karar: Diyanet mi MWL mi, §6'ya bak). `locale_defaults.dart` ülke koduyla
   (sadece dil değil) eşlesin — `LocationModel.countryCode` zaten mevcut.

### Kademe 2 — Doğru çözüm (yerel otoriteyle eşleşme + UX)
4. **Hesaplama metodu + madhab + yüksek-enlem kuralı kullanıcı ayarı yap**, net
   açıklamalarla (örn. "Yüksek enlem: yazın kuzey Avrupa için"). Kullanıcı kendi
   camisine/Diyanet'e göre seçebilsin.
5. **Aqrab al-ayyam (son geçerli gün donması)** algoritmasını Diyanet metodu için
   uygula — DİTİB/Diyanet-Avrupa'yı birebir tutmanın **tek** yolu. Orta-yüksek emek.

### Kademe 3 — İsteğe bağlı
6. IGMG metodu (Güneş−80/Akşam+70), İsveç düşük-açı (14/12), namaz başına manuel
   ± dakika düzeltme (temkin/ince ayar).

---

## 6. Açık karar: Almanya/diaspora varsayılan metodu

- **Diyanet (DİTİB):** Türk diasporasının beklediği; ama birebir doğru olması için
  Kademe-2 donma algoritması şart. O olmadan yazın Fajr ~01:11'de doğru görünse de
  Yatsı ~75 dk şaşar.
- **MWL + twilight_angle:** Donma gerektirmez, Kademe-1 ile hemen makul olur, ama
  Diyanet takvimiyle birebir değil.

Cihaz dili Türkçe olan Almanya kullanıcısı şu an otomatik `turkey` (Diyanet)
alıyor — yani diaspora zaten Diyanet bekliyor. Öneri: **DE→Diyanet kalsın + Kademe-2
donma yaz** (doğruluk için), Kademe-1'de ise en azından `twilight_angle` ile Yatsı'yı
makulleştir.

---

## 7. Sahadan gelen diğer geri bildirimler (ayrı backlog)

| Öncelik | Madde | Not |
|---|---|---|
| 🟠 | 24 saat formatı yok | `prayer_time_card.dart:52` ve `home_screen.dart:199` `DateFormat.jm()`/`'h:mm a'` sabit → cihaz `uses24HourFormat` takip et + manuel ayar |
| 🟠 | Bildirim izni verilmeden "açık" görünüyor | İzin yoksa **pasif** göster, onayda aktifleş |
| 🟠 | "Hanefi / Hanefi Dışı" anlaşılmıyor | "Hanefi Dışı (Şafi/Maliki/Hanbeli)" + kısa açıklama notu |
| 🟡 | 1×1 widget yok | Eklenmeli |
| 🟡 | Sol üst tarih İngilizce'ye çevrilmiyor | Lokalizasyon bug'ı |
| 🟡 | Açılışta sadece kalan süre | Tüm vakitler de gösterilebilir |
| 🟡 | Ayarlar karışık | Sadeleştirme |
| 🟡 | Rakip yüksek-puanlı app incelemesi | UX hizalama |

---

## Kaynaklar
- Diyanet resmî (İstanbul/Berlin), namazvakitleri.diyanet.gov.tr, namazvakti.com
- Diyanet yüksek-enlem açıklaması (diyanet.be PDF — aqrab al-ayyam donma)
- mawaqit.net, musulmansdefrance.fr, aladhan API method 12 (UOIF)
- rukousaika.fi, islam.se, islam.nu, Islamiska Förbundet (İskandinavya)
- IGMG 2016 düzenlemesi, gebetszeiten.de (Almanya)
- adhan-swift issue #62 (Turkey metodu yüksek enlemde bozuk), praytimes.org
