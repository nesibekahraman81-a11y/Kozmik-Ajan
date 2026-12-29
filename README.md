<p align="center">
  <img src="docs/kapak.png" alt="Kozmik Ajan kapak görseli: Lyra ve ikizi Aryl" width="630">
</p>

# Kozmik Ajan

Zamanı yavaşlatabilen bir uzay-zaman ajanının, kendisine tıpatıp benzeyen bir yabancının peşinde beş farklı evrenden geçtiği 2D platform oyunu.

**Oyna:** [itch.io sayfası](https://nesibe-kahraman.itch.io/kozmik-ajan)

![Lazerlerin arasından zamanı yavaşlatarak geçiş](docs/ekran/oynanis.gif)

## İçindekiler

1. [Proje Hakkında](#proje-hakkında)
2. [Oynanış](#oynanış)
3. [Kontroller](#kontroller)
4. [Özellikler](#özellikler)
5. [Ekran Görüntüleri](#ekran-görüntüleri)
6. [Kurulum ve Çalıştırma](#kurulum-ve-çalıştırma)
7. [Teknolojiler](#teknolojiler)
8. [Kaynaklar ve Krediler](#kaynaklar-ve-krediler)

## Proje Hakkında

Lyra, Dünya'da doğmuş bir çocukken zaman çizgisi kırılır. Uzay-zaman ajanları onu kurtarır, eğitir ve ona zamanı yavaşlatmayı öğretir. Ama kırılan çizgide biri daha kalmıştır: kimsenin kurtarmadığı bir Lyra. Adı **Aryl**, yani Lyra'nın tersten okunuşu.

Aryl, kozmik kristalleri toplayıp zamanı geri sarmak ve bu kez kurtarılan kişi olmak ister. Oyuncu, Lyra olarak onun izini beş evren boyunca sürer.

Oyunun temel fikri, ana mekaniği hikâyenin kendisinden çıkarmaktır: zaman hem Lyra'nın gücü hem de iki karakteri birbirinden ayıran şeydir.

Proje, İstanbul Medipol Üniversitesi Oyun Programlama dersi için Nesibe Kahraman tarafından geliştirildi.

## Oynanış

**Amaç:** Kristalleri toplayarak her bölümün sonundaki portala ulaşmak ve son bölümde Aryl ile yüzleşmek.

**Oyun döngüsü:**

```mermaid
flowchart LR
    A[Engeli gör] --> B[Zamanlamayı kur]
    B --> C[Zıpla ya da zamanı yavaşlat]
    C --> D[Kristali topla]
    D --> E[Zaman gücü dolar]
    E --> F[Portala ulaş]
    F --> A
    C -- Hata --> G[Son bayraktan yeniden doğ]
    G --> A
```

**Temel mekanikler:**

- **Zamanı yavaşlatma:** Boşluk tuşu basılıyken düşmanlar, lazerler ve hareketli platformlar yavaşlar, Lyra normal hızında kalır. Güç en fazla 2,5 saniye sürer ve kendiliğinden yenilenir. Toplanan her kristal de gücün bir bölümünü geri verir.
- **Ezme:** Boşluk Gölgesi adlı düşmanların üstüne zıplamak onları yok eder, yanlarından değmek öldürür.
- **Kristal atışı:** Dördüncü bölümde açılır. Düşmanlara ve Aryl'a karşı kullanılır.
- **Yankı:** Dördüncü bölümde Lyra'nın yankısı, attığı her adımı 1,5 saniye geriden tekrarlar. Duran oyuncuyu yakalar.
- **Final dövüşü:** Aryl üç saldırıyı sırayla kullanır: hücum, zaman kırıkları ve sıçrayış. Her saldırıdan önce parlayarak uyarır. Vurulan Lyra ölmez, geri sıçrar. Dövüş, Aryl'ın can çubuğu bitince sona erer.

**Kaybetme:** Galaktik suya düşmek ya da lazere değmek Lyra'yı son dokunduğu bayrağa geri gönderir. Deneme hakkı sınırsızdır.

## Kontroller

| Tuş | İşlev |
|---|---|
| Sol / Sağ ok | Hareket |
| Yukarı ok | Zıplama |
| Boşluk (basılı tut) | Zamanı yavaşlatma |
| X veya C | Kristal atışı (4. bölümden itibaren) |
| Enter | Konuşmayı ilerletme, menüde seçim |
| Esc veya P | Duraklatma, konuşmayı geçme |

## Özellikler

- Her biri kendi rengi, arka planı ve engelleri olan beş bölüm
- Zamanı yavaşlatma gücü ve bu güce göre tasarlanmış engeller
- Lyra ile Aryl arasında geçen, bölüm içi konuşmalarla anlatılan hikâye
- Üç saldırılı final dövüşü
- Bölümler arasında Lyra ile Aryl'ı karşı karşıya getiren dört geçiş videosu
- Tamamı shader ile çizilen, hareketli galaktik su
- Kameraya göre farklı hızlarda kayan arka plan katmanları
- Kontrol noktaları, duraklatma menüsü, müzik açma ve kapatma
- Kristal, ölüm ve süre bilgisini gösteren bitiş ekranı
- 40 kristal

## Ekran Görüntüleri

| | |
|---|---|
| ![Ana menü](docs/ekran/01_menu.png) | ![Kozmik Uyanış](docs/ekran/02_kozmik_uyanis.png) |
| Ana menü | 1. Kozmik Uyanış |
| ![Kristal Kanyon](docs/ekran/03_kristal_kanyon.png) | ![Kozmik Ufuk](docs/ekran/04_kozmik_ufuk.png) |
| 2. Kristal Kanyon | 3. Kozmik Ufuk |
| ![Ayna Boyutu](docs/ekran/05_ayna_boyutu.png) | ![Zamanın Kalbi](docs/ekran/06_zamanin_kalbi.png) |
| 4. Ayna Boyutu | 5. Zamanın Kalbi |

## Kurulum ve Çalıştırma

Oyunu kurmadan, tarayıcıda oynamak için [itch.io sayfasını](https://nesibe-kahraman.itch.io/kozmik-ajan) açabilirsiniz.

Projeyi Godot'ta açmak için:

1. [Godot 4.7](https://godotengine.org/download) veya üzerini indirin. Standart sürüm yeterlidir, .NET sürümü gerekmez.
2. Depoyu bilgisayarınıza alın:
   ```bash
   git clone https://github.com/nesibekahraman81-a11y/Kozmik-Ajan.git
   ```
   Git kullanmıyorsanız **Code > Download ZIP** seçeneğiyle indirip klasöre çıkarabilirsiniz.
3. Godot'un proje listesinde **İçe Aktar** (Import) düğmesine basın ve `project.godot` dosyasını seçin.
4. İlk açılışta görsel ve seslerin içe aktarılmasını bekleyin.
5. **F5** ile oyunu başlatın.

## Teknolojiler

- **Godot Engine 4.7**, GL Compatibility işleyicisi
- **GDScript**: oyun kodunun tamamı
- **Godot Shading Language**: su ve arka plan renkleri
- **Adobe Illustrator**: çizimler

### Proje yapısı

```
Assets/              Yazı tipi, ses, müzik ve geçiş videoları
CosmicAgentAssets/   Karakter, karo, arka plan ve arayüz görselleri
Scenes/
  Levels/            Beş bölümün oynanış sahneleri
  Visuals/           Bölümlerin yalnızca görsel katmanları
  Prefabs/           Oyuncu, düşman, lazer, platform, kapı, Aryl
  UI/                Menü, konuşma kutusu, hikâye ve bitiş ekranları
  Managers/          Ses ve sahne geçişi yöneticileri
Scripts/             GDScript dosyaları
Shaders/             Su ve arka plan shader'ları
```

### Öne çıkan teknik kararlar

- **Zaman yavaşlatma `Engine.time_scale` kullanmaz.** Engeller `TimeControl.world_scale` değerini kendileri okur. Böylece dünya yavaşlarken Lyra, arayüz ve sesler normal hızda kalır.
- **Görsel ve fizik katmanları ayrıdır.** Çarpışma `Levels` sahnelerinde, görünüm `Visuals` sahnelerinde durur. Bölümlerin görünümü, oynanış bozulmadan değiştirilebilir.
- **Zıplama toleranslıdır.** Kenardan ayrıldıktan sonraki 0,1 saniye ve yere değmeden önceki 0,12 saniye içinde basılan zıplama tuşu geçerli sayılır.

## Kaynaklar ve Krediler

**Geliştirme ve tasarım:** Nesibe Kahraman

| Kaynak | Kullanım | Sahibi | Lisans |
|---|---|---|---|
| [Platformer 2D Starter Kit](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit) | Başlangıç projesi: temel oyuncu kontrolü, sahne geçişi, kristal ve kapı sistemi | Games2Play Studios, © 2022 Leon Oscar Kidando | MIT ([LICENSE](LICENSE)) |
| [Kenney](https://kenney.nl) platform karoları | Çarpışma katmanının altlığı. Oyunda üzeri özgün karolarla örtülüdür | Kenney | CC0 |
| [Jersey 10 ve Jersey 25](https://github.com/scfried/soft-type-jersey) | Oyundaki yazılar ve oyunun adı | The Soft Type Project Authors | SIL OFL 1.1 ([metin](Assets/Fonts/Jersey-OFL.txt)) |
| Karakter, arka plan, karo, kristal ve portal görselleri | Oyunun görsel dünyası | Nesibe Kahraman, yapay zekâ destekli görsel araçlar ve Adobe Illustrator ile | |
| Müzikler ve ses efektleri | Üç müzik ve bütün efektler | Bu proje için Claude ile, kodla üretildi | |
| Geçiş videoları | Dört bölüm geçişi | Oyunun kendi çizimlerinden Claude ile, kodla üretildi | |

### Yapay zekâ kullanımı

Bu projede yapay zekâ araçlarından yararlanıldı:

- **Claude (Anthropic):** Final sürümündeki kodların büyük bölümü, 4. ve 5. bölümler, düşman ve dövüş sistemi, arayüz, shader'lar, müzik, ses efektleri ve geçiş videoları. Ayrıca Lyra'nın mevcut çiziminden hareket karelerinin üretilmesi ve Aryl'ın renk uyarlaması.
- **OpenAI Codex ve ChatGPT:** İlk üç bölümün geliştirilmesi sırasında kod desteği, planlama ve sorun çözme.
- **Yapay zekâ destekli görsel araçlar:** Karakter ve çevre çizimlerinin hazırlanması.

Oyunun fikri, Lyra karakteri, ikiz hikâyesi, tasarım kararları ve oynanış testleri Nesibe Kahraman'a aittir.
