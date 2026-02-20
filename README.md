# 📝 Paylaşımlı Not Uygulaması

> **Flutter & Firebase** ile geliştirilmiş, gerçek zamanlı paylaşımlı not alma uygulaması.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License](https://img.shields.io/badge/Lisans-MIT-green.svg)](LICENSE)

---

## 🌟 Özellikler

| Özellik | Açıklama |
|---------|----------|
| 🔐 **Kimlik Doğrulama** | Email/şifre ile güvenli kayıt & giriş |
| 📁 **Klasör Yönetimi** | Oluşturma, düzenleme, silme |
| 📄 **Not Yönetimi** | Zengin not oluşturma, düzenleme, silme |
| 👥 **Paylaşım** | Email ile klasör paylaşma |
| 🎭 **Rol Tabanlı Erişim** | Sahip & Düzenleyen rolleri |
| ⚡ **Gerçek Zamanlı** | Anlık veri senkronizasyonu |
| 🌙 **Modern UI** | Material 3 dark tema, glassmorphism |

---

## 📱 Ekran Görüntüleri

<div align="center">

| Giriş Ekranı | Klasörlerim | Not Düzenleme | Paylaşım |
|:---:|:---:|:---:|:---:|
| 🔑 | 📂 | ✏️ | 👥 |

</div>

---

## 🏗️ Mimari

```
lib/
├── main.dart                          # Uygulama giriş noktası
├── models/
│   ├── user_model.dart                # Kullanıcı veri modeli
│   ├── folder_model.dart              # Klasör & üye modeli
│   └── note_model.dart                # Not veri modeli
├── services/
│   ├── auth_service.dart              # Firebase Auth işlemleri
│   ├── folder_service.dart            # Klasör CRUD (real-time)
│   ├── note_service.dart              # Not CRUD (real-time)
│   └── sharing_service.dart           # Paylaşım & üye yönetimi
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart          # Giriş ekranı
│   │   └── register_screen.dart       # Kayıt ekranı
│   ├── home/
│   │   └── folder_list_screen.dart    # Ana ekran (klasör listesi)
│   ├── notes/
│   │   ├── note_list_screen.dart      # Not listesi
│   │   └── note_detail_screen.dart    # Not detay & düzenleme
│   └── sharing/
│       └── sharing_screen.dart        # Paylaşım yönetimi
├── widgets/
│   ├── empty_state.dart               # Boş durum bileşeni
│   ├── folder_card.dart               # Klasör kartı
│   └── note_card.dart                 # Not kartı
└── theme/
    └── app_theme.dart                 # Dark tema tanımları
```

---

## 🔥 Firebase Yapısı

```
Cloud Firestore
├── users/
│   └── {uid}
│       ├── email: string
│       ├── displayName: string
│       └── createdAt: timestamp
├── folders/
│   └── {folderId}
│       ├── ownerId: string
│       ├── folderName: string
│       ├── createdAt: timestamp
│       ├── memberUids: array<string>
│       ├── members: array
│       │   └── { uid, email, role }
│       └── notes/                      ← Alt koleksiyon
│           └── {noteId}
│               ├── title: string
│               ├── content: string
│               ├── createdBy: string
│               ├── createdByEmail: string
│               ├── createdAt: timestamp
│               └── updatedAt: timestamp
```

---

## 🚀 Kurulum

### Gereksinimler

- Flutter SDK 3.x+
- Firebase projesi
- Android Studio / VS Code

### Adımlar

**1. Projeyi klonlayın**
```bash
git clone https://github.com/kullanici/paylasimli-not-uygulamasi.git
cd paylasimli-not-uygulamasi
```

**2. Bağımlılıkları yükleyin**
```bash
flutter pub get
```

**3. Firebase yapılandırması**

- [Firebase Console](https://console.firebase.google.com)'da yeni proje oluşturun
- **Authentication → Email/Password** aktif edin
- **Cloud Firestore** veritabanı oluşturun
- Android uygulaması ekleyin (`com.example.shared_notes`)
- `google-services.json` dosyasını `android/app/` dizinine koyun

**4. Firestore güvenlik kurallarını yükleyin**

Firebase Console → Firestore → Rules sekmesinde `firestore.rules` dosyasındaki kuralları yapıştırın.

**5. Uygulamayı çalıştırın**
```bash
flutter run
```

---

## 🔒 Güvenlik Kuralları

Uygulama role-based access control (RBAC) kullanır:

| Rol | Klasör | Notlar |
|-----|--------|--------|
| **Sahip (Owner)** | Tam yetki (CRUD + paylaşım) | Tam yetki |
| **Düzenleyen (Editor)** | Sadece okuma | Oluşturma, düzenleme, kendi notlarını silme |

---

## 🛠️ Teknoloji Yığını

| Teknoloji | Kullanım |
|-----------|----------|
| **Flutter** | Cross-platform mobil geliştirme |
| **Firebase Auth** | Kullanıcı kimlik doğrulama |
| **Cloud Firestore** | NoSQL gerçek zamanlı veritabanı |
| **Provider** | State management |
| **Google Fonts** | Modern tipografi |
| **Material 3** | UI design system |

---

## 📋 Bağımlılıklar

```yaml
dependencies:
  firebase_core: ^3.15.2
  firebase_auth: ^5.7.0
  cloud_firestore: ^5.6.12
  provider: ^6.1.5
  intl: ^0.19.0
  google_fonts: ^6.3.3
```

---

## 📄 Lisans

Bu proje [MIT Lisansı](LICENSE) kapsamında lisanslanmıştır.

---

<div align="center">

**Flutter 💙 & Firebase 🔥 ile geliştirildi**

</div>
