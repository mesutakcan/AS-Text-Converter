# AS Text Converter

[![Version](https://img.shields.io/badge/Version-1.3-brightgreen.svg)](https://github.com/mesutakcan/AS-Text-Converter/releases)
[![AutoHotkey](https://img.shields.io/badge/Language-AutoHotkey_v2-green.svg)](https://www.autohotkey.com/)
[![Platform](https://img.shields.io/badge/Platform-Windows-blue.svg)](https://www.microsoft.com/windows)
[![GitHub release](https://img.shields.io/github/v/release/mesutakcan/AS-Text-Converter)](https://github.com/mesutakcan/AS-Text-Converter/releases)
[![GitHub downloads](https://img.shields.io/github/downloads/mesutakcan/AS-Text-Converter/total)](https://github.com/mesutakcan/AS-Text-Converter/releases)
[![License](https://img.shields.io/github/license/mesutakcan/AS-Text-Converter)](https://github.com/mesutakcan/AS-Text-Converter/blob/main/LICENSE)
[![GitHub issues](https://img.shields.io/github/issues/mesutakcan/AS-Text-Converter)](https://github.com/mesutakcan/AS-Text-Converter/issues)
[![GitHub stars](https://img.shields.io/github/stars/mesutakcan/AS-Text-Converter?style=social)](https://github.com/mesutakcan/AS-Text-Converter/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/mesutakcan/AS-Text-Converter?style=social)](https://github.com/mesutakcan/AS-Text-Converter/forks)

[Türkçe](README-TR.md) | [English](README.md)

TextConverter, **AutoHotkey v2.0** ile geliştirilmiş bir Windows masaüstü aracıdır. Metni siz yazarken dönüştürür ve temizler; karakter, sözcük ve satır sayılarını anlık olarak gösterir. Metni arama, dosya adı, veri girişi ve benzeri günlük işler için hazırlamak üzere uygulamayla gelen dil eşlemelerini kullanabilir veya kendi kurallarınızı tanımlayabilirsiniz.

![Main Interface Screenshot](docs/ss-1.png)

## Özellikler

- **Canlı önizleme:** Giriş metnini düzenlerken dönüştürülmüş metin ile karakter, sözcük ve satır sayıları güncellenir.
- **Dile duyarlı harf dönüştürme:** Düzenlenebilir alfabe dosyalarını kullanarak dile özgü harfleri dönüştürebilir; 19 dil için eşleme dosyası dahildir.
- **Yerel ayara duyarlı harf biçimi:** Harflerin biçimini koruyabilir veya metni küçük harfe, büyük harfe ya da başlık biçimine dönüştürebilir. Harf dönüştürme açıkken ASCII çıktıyı korumak için yerel ayardan bağımsız harf biçimi kullanılır. Kapalıyken seçili eşlemenin yerel ayarı, Türkçe `i/İ` ve `ı/I`, Almanca `ß → SS` ve Yunancada sözcük sonundaki `σ → ς` gibi dile özgü kuralları uygulayabilir.
- **Esnek boşluk işlemleri:** Boşlukları olduğu gibi bırakabilir, yatay boşlukları silebilir veya özel bir metinle değiştirebilir, art arda gelen boşlukları teke indirebilir ve satır sonlarını boşluklara dönüştürebilir.
- **Özel karakter kuralları:** Seçili karakterleri silebilir veya eşleşen karakter listelerini kullanarak bire bir değiştirebilir.
- **Temizleme seçenekleri:** ASCII rakamlarını, noktalama işaretleri ve sembolleri veya ASCII dışındaki tüm karakterleri silebilir.
- **Kolay giriş ve çıktı:** Giriş alanında bir `.txt` dosyası (ANSI, UTF-8 veya BOM'lu UTF-16) açılabilir, metin yapıştırılabilir veya alanlardan birindeki metin kopyalanabilir, dönüştürülen metin UTF-8 `.txt` dosyası olarak kaydedilebilir, giriş temizlenebilir ya da metin giriş alanına sürüklenebilir. Sürüklenen dosyaların içeriği yerine dosya adları eklenir.
- **Ayarlanabilir arayüz:** Pencere yeniden boyutlandırılabilir; giriş/çıktı alanlarının boyutları ayırıcı çubuklar sürüklenerek değiştirilebilir.
- **Uygulama menüsü:** Metin açma/kaydetme, giriş alanını temizleme/yapıştırma/kopyalama, alfabe klasörünü açma/alfabeleri yenileme gibi File, Edit ve View işlemleri kullanılabilir. Settings menüsünden otomatik kopyalama, yapıştırılan metni seçme ve her zaman üstte tutma ayarlanabilir. Help menüsünde About (F1) bulunur.
- **Sistem tepsisi menüsü:** Tepsi menüsünden TextConverter açılabilir veya uygulamadan çıkılabilir; standart AutoHotkey menü öğeleri kaldırılmıştır. Tepsi ve uygulama penceresinde `app.ico` simgesi kullanılır.
- **Klavye kısayolları:** Ctrl+O ile metin dosyası açılır, Ctrl+S ile dönüştürülen metin kaydedilir, Ctrl+L ile giriş temizlenir, Ctrl+Shift+C ile sonuç kopyalanır, F1 ile About açılır.
- **İsteğe bağlı yardımcılar:** Boş olmayan sonuçları otomatik kopyalayabilir, yapıştırılan metni seçebilir ve pencereyi her zaman üstte tutabilir.
- **Kalıcı ayarlar:** Dönüştürme seçenekleri ve arayüz boyutları, uygulama kapatıldığında `settings.ini` dosyasına kaydedilir.

## Gereksinimler

- Windows
- [AutoHotkey v2.0](https://www.autohotkey.com/) yalnızca `.ahk` betiğini çalıştırmak için gereklidir. Derlenmiş sürüm EXE dosyaları çalışma zamanını içerir.

## Başlarken

### GitHub Releases'teki EXE'yi çalıştırma

1. [GitHub Releases](https://github.com/mesutakcan/AS-Text-Converter/releases) sayfasından `TextConverter_x64.exe` veya `TextConverter_x86.exe` dosyasını indirin. 64 bit Windows için x64, 32 bit Windows için x86 sürümünü kullanın.
2. EXE dosyasını, `alphabets/` klasörünün yanında ve yazma izniniz olan bir klasörde tutun. Yalnızca EXE'yi indirdiyseniz sürümün **Source code (zip)** arşivinde `TextConverter.ahk` dosyasının bulunduğu klasördeki `alphabets/` klasörünü EXE ile aynı klasöre kopyalayın. Simgeler EXE dosyasının içindedir; `.ahk` yardımcı dosyaları gerekmez. Alfabe dosyaları olmadan uygulama yine çalışır, ancak dile göre harf değiştirme kullanılamaz.
3. Uygulamayı başlatmak için EXE dosyasına çift tıklayın. AutoHotkey'i ayrıca yüklemeniz gerekmez. Uygulama `settings.ini` dosyasını EXE'nin yanına kaydeder; bu nedenle klasör yazılabilir olmalıdır.

İndirilen EXE dosyaları için Windows bir güvenlik uyarısı gösterebilir. Dosyayı yalnızca projenin resmi sürüm sayfasından indirdiyseniz çalıştırın; çalıştırmak için Windows güvenlik özelliklerini devre dışı bırakmayın.

### Kaynak koddan çalıştırma

1. [AutoHotkey v2.0](https://www.autohotkey.com/) uygulamasını yükleyin.
2. `TextConverter.ahk`, `IconButton.ahk`, `CtrlToolTip.ahk`, `icons/` ve `alphabets/` öğelerini aynı klasörde tutun.
3. Uygulamayı başlatmak için `TextConverter.ahk` dosyasına çift tıklayın.
4. **Original Text** alanına metin yazın veya yapıştırın. Metni ya da dosyaları giriş alanına sürükleyebilirsiniz; sürüklenen dosyalar içeriği yerine dosya adlarıyla eklenir.
5. Bir dil seçin ve dönüştürme seçeneklerini etkinleştirin veya devre dışı bırakın. Sonuç anında **Converted Text** alanında görünür.

Giriş alanının altındaki düğmelerle metni temizleyebilir, `.txt` dosyası açabilir, kopyalayabilir veya yapıştırabilirsiniz. 5 MiB'tan büyük dosyalar yüklenmeden önce uyarı gösterir ve onay ister. Çıktı alanının altındaki kopyalama ve kaydetme düğmeleriyle dönüştürülmüş metni kopyalayabilir veya `.txt` dosyasına kaydedebilirsiniz. Giriş ve çıktı bölmelerinin boyutunu ayırıcı çubukları sürükleyerek değiştirebilirsiniz.

## Dönüştürme Sırası

Birden fazla seçenek etkin olduğunda TextConverter önce giriş metnini birleşik Unicode biçimine (NFC) dönüştürür, ardından işlemleri şu sırayla uygular:

1. Özel karakter değiştirme
2. Seçili dilin karakter eşlemesi
3. Özel karakter silme
4. Rakamları silme
5. Noktalama işaretlerini ve sembolleri silme
6. ASCII dışı karakterleri silme
7. Satır sonlarını birleştirme
8. Art arda gelen yatay boşlukları teke indirme
9. Harf biçimini dönüştürme
10. Boşlukları silme veya değiştirme

Bu sıra önemlidir. Örneğin özel karakter değiştirme, dil eşlemesinden önce; harf biçimi dönüştürme ise temizleme işlemlerinden sonra yapılır.

## Dahil Olan Diller

`TextConverter.ahk` (veya EXE) ile aynı klasördeki `alphabets/` klasöründe şu diller için eşleme dosyaları bulunur:

Arapça, Bulgarca, Hırvatça, Çekçe, Fransızca, Almanca, Yunanca, Litvanca, Lehçe, Portekizce, Rumence, Rusça, Sırpça (Kiril), Sırpça (Latin), Slovakça, İspanyolca, Türkçe, Ukraynaca, Vietnamca

### Alfabe Dosyaları Ekleme veya Düzenleme

`alphabets/` klasörünü açmak için dil listesinin yanındaki **klasör simgesine** tıklayın. Bir `.txt` dosyası ekleyin veya düzenleyin; ardından listeyi yenilemek için **yenile simgesine** tıklayın.

Biçim:
- `;` veya `#` ile başlayan satırlar yorum satırıdır.
- Harf biçimi kuralları için yerel ayar başlığı isteğe bağlıdır: `; locale: tr-TR`
- Eşlemeler `kaynak=hedef` biçimindedir (ayraç olarak ilk `=` kullanılır).
- Hedef boş bırakılırsa harf dönüştürme açıkken kaynak karakter silinir.
- Dosyayı UTF-8 olarak kaydedin; uzantısı (`.txt`) olmadan dosya adı dil listesinde gösterilir.

Örnek (`alphabets/Turkish.txt`):

```ini
; Turkish to English (ASCII)
; locale: tr-TR
Ç=C
Ğ=G
İ=I
Ö=O
Ş=S
Ü=U
ç=c
ğ=g
ı=i
ö=o
ş=s
ü=u
Â=A
Î=I
Û=U
â=a
î=i
û=u
```

Özel karakter değiştirme için ilk alana kaynak karakterleri, ikinci alana karşılık gelen karakterleri girin. Değiştirme, yalnızca iki alandaki karakter sayısı aynı olduğunda etkinleşir; karakterler konumlarına göre eşleştirilir.

## Bilinen Sorunlar

- **Noktalama işaretlerini temizleme işlemi sembolleri ve emojileri de siler.** Unicode harflerini, birleştirici işaretleri, rakamları ve boşlukları korur; diğer karakterleri siler.
- **Rakam temizleme yalnızca ASCII rakamlarını (`0–9`) siler.** Diğer yazı sistemlerindeki rakamlar bu seçenek kapsamında değildir.
- **Dosyaları sürükleyip bırakmak içeriklerini içe aktarmaz.** Dosya adları giriş metnine eklenir.

## Proje Yapısı

- `src/TextConverter.ahk`: ana uygulama
- `src/IconButton.ahk`: simgeli düğme yardımcı kitaplığı (bağımlılık)
- `src/CtrlToolTip.ahk`: araç ipucu yardımcı kitaplığı (bağımlılık)
- `src/alphabets/`: dil eşlemelerini içeren `.txt` dosyaları
- `src/icons/`: araç çubuğu ve düğmeler için `.ico` simgeleri
- `docs/`: ekran görüntüleri ve dokümantasyon görselleri

## Lisans

Bu proje GNU Genel Kamu Lisansı v3.0 ile lisanslanmıştır.

## Katkıda Bulunanlar

TextConverter, Mesut Akcan tarafından geliştirilen şu AutoHotkey v2 yardımcı kitaplıklarını içerir:

- [IconButton](https://github.com/mesutakcan/IconButton) (`IconButton.ahk`): GUI düğmelerine simge ekler.
- [CtrlToolTip](https://github.com/mesutakcan/CtrlToolTip) (`CtrlToolTip.ahk`): GUI denetimlerine standart Windows araç ipuçları ekler.

## İletişim

**Geliştirici**: Mesut Akcan\
**E-posta**: <makcan@gmail.com>\
**Blog**: [mesutakcan.blogspot.com](http://mesutakcan.blogspot.com)\
**YouTube**: [youtube.com/mesutakcan](http://youtube.com/mesutakcan)\
**GitHub**: [mesutakcan](http://github.com/mesutakcan)
