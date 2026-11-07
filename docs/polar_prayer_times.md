# Kutup / Uç-Enlem Namaz Vakitleri — Fizibilite ve Yöntem Raporu

**Soru (Erdal Atak):** Konumu algılayınca kutup bölgelerine özel şekillenen bir
namaz-vakti yazılımı mümkün mü?

**Kısa cevap: Evet.** Hem fıkhî çözümü yerleşik hem de bizim yeni yazdığımız
yüksek-enlem motorunun küçük bir uzantısı. Çok az uygulamanın düzgün yaptığı bir
**farklılaştırıcı**.

---

## 1. Kutupta ne kırılır?

Öğle (güneş tepe noktası) ve İkindi (gölge boyu) **her enlemde** hesaplanır.
Sorun, ufuk/şafak olaylarıdır: **Fajr, Güneş, Akşam, Yatsı**. Üç bant:

| Bant | Ne bozulur |
|---|---|
| **~48°'ye kadar** | Her şey normal. |
| **~48°–66.5° (geçiş)** | Yazın güneş −18°'ye inmez → **Yatsı ve Fajr kaybolur** (Stockholm, Oslo, Helsinki, İngiltere'nin çoğu). Güneş/Akşam durur. *Bizim app bu bandı gece-oranı ile zaten çözüyor.* |
| **≥ 66.5° (gerçek kutup)** | Yazın güneş hiç batmaz (**Akşam/Yatsı/Fajr/Güneş dördü birden yok**), kışın hiç doğmaz. Kutupta güneş yılda ~1 kez doğar/batar. |

Yani gerçek kutupta (Tromsø 69.6°, Longyearbyen 78°) sadece **Öğle ve İkindi**
geometrik olarak durur; kalan dört vakit **tahmin (takdir)** gerektirir.

---

## 2. Fıkhî çözümler (takdir) ve kim ne diyor

Delil: **Deccal hadisi** — "o gün bir yıl gibi" gününde namazları sorduklarında
Peygamber *"اقدروا له قدره — ona (o günün) miktarını takdir edin"* buyurdu. Tüm
kutup fetvaları bunu, gözlemin yerine hesabı koymanın dayanağı sayar.

Beş yöntem ailesi:

1. **Aqrab al-bilâd (en yakın belde):** Aynı boylamda, ekvatora doğru **normal
   24 saatlik gece-gündüzü olan en yakın enlemin** vaktini kullan. Kurul
   metinlerinde tekrar eden referans **45° (bazıları 48°)**. **Baskın kurumsal
   görüş:** İslam Fıkıh Konseyi/**MWL** (48–66° için en yakın belde; 66° ötesi
   için **45° paraleli**), **Suudi Daimî Komite** ("en yakın ılıman enlem").
2. **Aqrab al-ayyâm (en yakın gün):** Konum yerinde kalır, olayın gerçekleştiği
   **son normal günün** oranını (o günkü gecenin kesri olarak) bugüne uygula.
   **MWL'nin 2009'da resmen benimsediği "Local Relative Estimation"** budur
   (Riyad 2008 → Mekke 2009, ICOP ile).
3. **Mekke/Medine oranları:** Vahyin indiği yerin gece-gündüz oranını kullan
   (Reşid Rıza, Şeltut, **Ezher/Mısır Dâru'l-İftâ** Norveç için izin verdi).
4. **Sabit kesir:** Gecenin **1/7'si** (Yatsı = batış+1/7, Fajr = batış+6/7),
   veya **gece yarısı** kuralı.
5. **Sabit dakika:** Kuzey Amerika Fıkıh Konseyi — 12° açı ya da Maghrib–Yatsı /
   Fajr–Güneş arası **sabit 1.5 saat**.

- **ECFR (Avrupa Fetva Konseyi):** 48° / 66° üç-bölge; ötesinde en yakın normal
  belde/Mekke tahmini; ayrıca **Akşam+Yatsı'yı öne cem** etme kolaylığı.
- **Diyanet (teyit edildi):** açılar 18°/17°; **~62°K'yı sınır** kabul edip
  ötesinde açıyı takip ettirmez, **gece-oranı tahmini** uygular (Tromsø için de
  sabit takvim yayınlar). *Bizim yeni gece-oranı modelimiz tam bu ailede.*

---

## 3. Gerçekte ne yapılıyor?

**Kutup camileri (≥66.5°):** üç yaygın uygulama —
1. **En yakın normal şehir** (Iqaluit → Ottawa'yı takip eder).
2. **Mekke saati** — **Tromsø camisi 2013'te Mekke saatine geçti** (en çok atıf
   yapılan gerçek kutup kararı).
3. **Güneş battığı sürece yerel**, sadece gerçek gece-batmayan dönemde tahmine
   geçme.

**Büyük uygulamalar (Muslim Pro, Aladhan/IslamicFinder, Athan):** 48–66° bandı
için **"yüksek enlem ayarı"** (Açı-tabanlı / 1-7 / gece-yarısı) sunarlar — ama bu
oran yöntemleri **bir güneş batışı+doğuşu gerektirir**, o yüzden **gerçek
gece-batmayan durumda çökerler**; kutupta ya en-yakın-belde ya Mekke ya da sabit
takvime düşerler. (Diyanet ve Mawaqit uzak-kuzey şehirleri için canlı hesap
yerine **sabit oransal takvim** basar.)

---

## 4. Önerilen algoritma (offline, yıl boyu sürekli)

**Birincil: Aqrab al-bilâd — enlem kıstırma.** En geniş fetva desteği (MWL,
Suudi Komite, ECFR, AMJA), tamamen offline (şehir veritabanı gerekmez), yumuşak
davranır.

```
computePrayerTimes(lat, lon, date):
    t = standardCompute(lat, lon, date)      // açı-tabanlı + gerçek güneş/batış

    if {Fajr, Güneş, Akşam, Yatsı} hepsi tanımlı:
        return t                             // |lat| < ~48°: dokunma

    # bir ufuk/şafak olayı çözülemedi (bant veya kutup)
    refLat = sign(lat) * 48.0                // varsayılan 48° (opsiyon: 45°)
    tRef   = standardCompute(refLat, lon, date)   // AYNI boylam, AYNI tarih

    Öğle  = t.Öğle                           // yerel güneş tepesi (hep geçerli)
    İkindi = t.İkindi ?? tRef.İkindi
    Fajr, Güneş, Akşam, Yatsı = her biri için (t.x ?? tRef.x)
    return {...}
```

**Tasarım ilkeleri:**
- **Enlemi kıstır, boylam+tarihi koru** → mevsim kayması ve doğru Öğle korunur;
  "aynı meridyende en yakın belde" tam olarak budur, offline şehir listesi yok.
- **Varsayılan 48°** (son tam-normal kenar), **45° opsiyon** (MWL/IFC'nin harfî
  sayısı ama tepe yaz günlerinde Yatsı marjinal olabilir). En sadık versiyon:
  "o tarihte olayın hâlâ çözüldüğü **en yüksek enlemi** ara" (küçük bir kök-arama).
- **Olay-bazlı yamala**, toptan değil — **Öğle/İkindi'ye asla dokunma**, sadece
  null dönen vakitleri değiştir.
- **Sıra/monotonluk kontrolü** (Fajr < Güneş < Öğle < İkindi < Akşam < Yatsı;
  günden güne zıplama olmasın).

**İkincil (ayar olarak):** 48–66° bandı için **oran yöntemleri** (Açı-tabanlı
varsayılan, 1/7, gece-yarısı) — büyük-uygulama davranışını isteyenler için; ve
**Mekke-oranı modu** — Tromsø gibi o fetvayı seçen topluluklar için.

| Yöntem | Artı | Eksi |
|---|---|---|
| **Aqrab al-bilâd (48°/45° kıstır)** | En geniş fetva; offline; yıl boyu sürekli; Öğle doğru | Referans enlem seçimi yargı işi; derin kutup gününde yerel gökle kopuk hissettirir |
| **Oran (açı/1-7/gece-yarısı)** | Muslim Pro/Aladhan davranışı; yerel | **Gerçek batış+doğuş şart** → gece-batmayanda çöker |
| **Aqrab al-ayyâm (MWL LRE)** | En yerel-sadık; MWL resmî | "Son normal gün" oranı gerekir; geçiş gününde süreksizlik |
| **Mekke oranları** | Basit; Tromsø pratiğine uyar | Boylam/mevsimi yok sayar |

---

## 5. Bizim uygulamaya uyumu ve efor

Altyapının çoğu **hazır**: anormallik tespiti (güneş deklinasyonu), gece-oranı,
metot/madhab/yüksek-enlem zinciri, ayar UI'ı hepsi mevcut. Eklenecek:
- Enlem-kıstırma (aqrab al-bilâd) yardımcı fonksiyonu + olay-bazlı yamalama.
- "Kutup modu"nu **konumdan otomatik** tetikleme (enlem eşiği / olay çözülemedi).
- Bir ayar: referans (48° / 45° / Mekke / en-yakın-şehir / "sadece oluşanı kıl").
- Kutup durumunda kullanıcıya kısa bir bilgi notu (hangi yöntemin kullanıldığı).

**Tahmini efor:** orta — yaklaşık yarım–bir oturum (yüksek-enlem işinin doğrudan
uzantısı). Test için birkaç kutup şehri (Tromsø, Longyearbyen, Murmansk) resmî/
cami takvimleriyle karşılaştırılır.

**Sonuç:** Teknik fizibilite **yüksek**. Erdal Bey'in tarif ettiği "konuma göre
şekillenen kutup yazılımı" tam olarak mümkün; önerilen varsayılan **aqrab al-bilâd
(48° kıstır)** + alternatif modlar. İş birliği/detay tarafı ayrı bir karar.

### Kaynaklar
- IslamOnline — High-latitude prayer times · IslamicFiqh.net — Prayer in Polar Areas
- Astronomy Center — MWL "Local Relative Estimation" (2008/2009)
- The Arctic Institute — Arctic Islam (Tromsø/Mekke 2013)
- AMJA · Fiqh Council of North America · ECFR · PrayTimes.org · Aladhan
