# Rakip UX İnceleme Raporu — Yüksek Puanlı Namaz Uygulamaları

Muslim Pro, Athan (IslamicFinder), Pillars, Quran Majeed, Mawaqit, Diyanet
(Namaz Vaktim), Guidance/Pray Watch (Batoul) incelendi. App Store/Play
listeleri, resmî yardım dokümanları ve kullanıcı yorum derlemelerine dayanır.

## 1. Ana ekran (öncelik)
Kanıtlanmış düzen: **tek kaydırılabilir ekranda hem "sıradaki vakit" kahramanı
hem de günün tüm vakit listesi**. Yorumcular beş vaktin bir bakışta görünmesini
övüyor. Yukarıdan aşağı:
1. Konum + **Hicri tarih** (Gregorian ikincil) — kalıcı.
2. Sıradaki vakit + saat + **canlı geri sayım**.
3. İlerleme göstergesi (Pray Watch'ın radyal "namaz halkası" en sevilen özelliği;
   linear bar hafif alternatif).
4. **Her zaman görünen beş-vakit listesi**, mevcut vakit vurgulu, geçmiş soluk.
5. (Opsiyonel) satır içinde namaz başına bildirim çanı.

## 2. Ayarlar (öncelik)
- **Akıllı varsayılanlar** (Guidance/Batoul altın standart: metot+madhab'ı konuma
  göre otomatik seçer; tipik kullanıcı hiç açmaz). → Bizde uygulandı (ülke→metot,
  auto yüksek-enlem).
- **Bölümlere ayır**: Konum · Hesaplama (metot/madhab/yüksek-enlem — "Gelişmiş"
  altında) · Bildirim & Ezan · Görünüm (tema/saat/dil).
- **Satır içi tek-satır açıklamalar** (örn. "Muslim World League — Avrupa'da
  yaygın", "Hanefi — geç ikindi"). → Bizde madhab/yüksek-enlem notları eklendi.
- **Anti-örnek**: Diyanet'in yeniden tasarımı "ağır/karmaşık" eleştirisi aldı; IA
  sığ ve stabil tutulmalı.

## 3. Bildirim / izin akışı
En yaygın şikâyet: **"açık ama çalmıyor"** (sessiz ezan, geç, OS güncellemesinden
sonra durur). En iyi pratik:
1. **İzin öncesi hazırlık ekranı** (OS dialogundan önce değer anlat); grant
   oranını ~%81'e çıkarır, değerli andan sonra sorulunca ~3× artar. iOS sistem
   dialogu bir kez gösterilir → priming kritik.
2. **Açılışta sorma**; kullanıcı vakitleri gördükten sonra sor.
3. Verilince **varsayılan açık**, kullanıcı tek tek kapatsın.
4. **"Bildirimler çalışmayabilir — düzelt" tespiti** (Doze/pil optimizasyonu, DND,
   iOS critical-alert, kapalı kanal) + OS ayarına derin link. Hiçbir rakip iyi
   yapmıyor → fark yaratır. → Bizde: varsayılan kapalı + gerçek izni yansıtma
   eklendi; priming ekranı + "düzelt" banner'ı sonraki adım.

## 4. Widget'lar
Aile halinde boyutlar:
- **1×1 / iOS small**: yalnız **sıradaki vakit adı + saat + geri sayım** (kanonik
  1×1). → ekleniyor.
- **2×2 / medium**: sıradaki + geri sayım + kalan vakitler özet.
- **4×2 / large**: günün **tüm beş-vakit tablosu**, mevcut vurgulu + Hicri tarih.
- Lock screen / Live Activity: mevcut→sıradaki geri sayım (bizde var).
- Gündüz/gece görsel varyantı (Pillars) — düşük emek, premium dokunuş.

## 5. Saat formatı
En iyi pratik = **varsayılan cihazı takip et + açık Otomatik/12s/24s geçişi**.
→ Bizde aynen uygulandı.

## 6. Öncelikli 10 öneri
1. **Ana ekrana kalıcı beş-vakit listesi** (geri sayım kahramanının altında),
   mevcut vurgulu. #1 yorum talebi. *(Not: home'da `_buildPrayerRows` var; faz
   davranışı gözden geçirilmeli.)*
2. **Metot+madhab'ı konuma göre otomatik seç**, gelişmişi gizle. ✅ (kısmen)
3. **İzin öncesi priming ekranı**, vakitler görüldükten sonra.
4. **"Bildirim çalışmayabilir — düzelt" banner'ı** (Doze/DND/critical-alert).
5. **Hicri tarih + konum ana başlıkta kalıcı.**
6. **İlerleme göstergesi** (radyal halka/linear bar).
7. **3 boyutlu widget ailesi** (1×1, 2×2, 4×2) + gündüz/gece varyant.
8. **Saat formatı: cihazı takip + Otomatik/12s/24s.** ✅
9. **Ayarları sığ, stabil bölümlere ayır + satır içi açıklama.** ✅ (kısmen)
10. **Reklamsız/premium konumlandırmayı** öne çıkar (en çok övülen özellik).

## Ana çıkarım
Pazar ikiye bölünmüş: "şişkin + reklamlı" (Muslim Pro, Athan, Diyanet) vs
"temiz + reklamsız + güzel" (Pillars, Mawaqit, Pray Watch). Bizim offline/premium
kimliğimiz ikinci kampla hizalanmalı — 5 yıldızlar orada. **En büyük işlevsel
şikâyet kategori genelinde bildirim güvenilirliği**; Android timeline/reboot
sağlamlaştırmamız + teslimat-sağlığı banner'ı gerçek bir rekabet avantajı olabilir.
