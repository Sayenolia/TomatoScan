# 🍅 TomatoScan

**Yapay zeka destekli domates hastalığı tespit uygulaması**

TomatoScan, domates bitkilerindeki hastalıkları fotoğraf üzerinden tespit eden, iOS için geliştirilmiş bir mobil uygulamadır. Uygulamada kullanılan yapay zeka modeli, **sıfırdan toplanan özgün bir veri seti** ve **transfer learning** yöntemiyle eğitilmiştir.

---

## ✨ Özellikler

- 📸 **Kamera & Galeri Desteği** — Anlık çekim veya galeriden seçim
- 🤖 **Özgün Yapay Zeka Modeli** — Kendi datasetimizle eğitilmiş
- 🔌 **Çevrimdışı Çalışma** — İnternet bağlantısı gerektirmez, veriler cihazdan çıkmaz
- 🌿 **10+ Hastalık Tespiti** — Yüksek doğruluk oranıyla sınıflandırma
- 📚 **Hastalık Ansiklopedisi** — Detaylı açıklama ve tedavi önerileri
- ⚡️ **Anında Sonuç** — Saniyeler içinde analiz

---

## 🧠 Nasıl Geliştirildi?

| Adım | Açıklama |
|------|----------|
| **1. Veri Toplama** | Domates hastalıklarına ait görüntüler sıfırdan bizzat toplanarak özgün bir veri seti oluşturuldu. |
| **2. Transfer Learning** | EfficientNetV2 mimarisi üzerine transfer learning uygulanarak model özelleştirildi. |
| **3. Model Eğitimi** | %95+ doğruluk oranına ulaşana kadar fine-tuning ile optimize edildi. |
| **4. Mobil Entegrasyon** | Eğitilen model Core ML formatına dönüştürülerek cihaz üzerinde çalışır hale getirildi. |

---

## 🦠 Tespit Edilen Hastalıklar

- Bakteriyel Benek
- Bakteriyel Kanser
- Bakteriyel Leke
- Çiçek Ucu Çürüklüğü
- Lekeli Solgunluk Virüsü
- Gri Küf
- Güneş Yanıklığı
- Kediyüzü (Catface)
- Mildiyö
- Yeşil Kurt

---

## 🛠️ Teknolojiler

- **SwiftUI** — Modern, deklaratif arayüz
- **Core ML & Vision** — Cihaz üzerinde model çalıştırma
- **TensorFlow / Keras** — Model eğitimi (EfficientNetV2)
- **iki aşamalı pipeline** — Önce domates tespiti, ardından hastalık sınıflandırması

---

## 📱 Ekran Görüntüleri

> _Ekran görüntülerini buraya ekleyebilirsin (Splash, Ana Sayfa, Sonuç, Ansiklopedi)._

---

## 👩‍💻 Geliştirici

**Ayşe Sude Özkaynak**

Model, veri seti ve uygulama tamamen özgün olarak geliştirilmiştir.

---

## 📄 Lisans

Bu proje kişisel/eğitim amaçlıdır.
