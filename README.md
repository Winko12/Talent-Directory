# 🌟 Talent Directory App

A professional **Flutter application** for managing a structured directory of talent — **Stars, Models, and JAV performers** — with a fully integrated **movie database**. Built for performance, offline reliability, and clean UX using **Isar Database** and **Material 3**.

This app is designed for serious local data management: deep relationships, advanced filtering, and rock-solid backup & restore.

---

## 🚀 Features

### 🧩 Talent Management

- **Categorized Tabs**: Separate views for Stars, Models, and JAV performers.
- **Detailed Profiles**:
  - Personal info (Date of Birth with real-time age calculation)
  - Alternative names
  - External web links (auto-sanitized)
- **Dynamic Attributes**:
  - Nationalities
  - Ethnicities
  - Body Types  
  (centrally managed and reusable)

### 🎬 Movie Database

- **Many-to-Many Relationships** between people and movies using `IsarLinks`.
- View a person’s **full filmography** instantly.
- Add and manage cast directly from movie detail pages.

### 🔍 Advanced Search & Filtering

- Search by **name**
- Filter by **age range**
- Filter by **ethnicity** and **nationality**
- Optimized for large datasets

### ⚡ Performance & UX

- Lazy loading with pagination
- Smooth **Hero animations**
- Material 3 UI
- Lucide Icons
- Long-form friendly UI (Save button in AppBar)

### 💾 Backup & Restore

- Full **CSV export/import**
- Excel-compatible backups
- Safe restore without blind overwrites

### 🌐 External Links

- Automatically detects missing `https://`
- Opens trailers or profiles in the system browser

---

## 🛠 Tech Stack

- **Framework**: Flutter (latest stable)
- **Database**: Isar (NoSQL, local-first)
- **State Management**: StatefulWidget / FutureBuilder
- **UI**: Material 3
- **Icons**: Lucide Icons
- **File Handling**: Path Provider, File Picker
- **App Metadata**: Package Info Plus

---

## 📂 Project Structure

```text
lib/
├── core/
│   └── services/          # Backup & database utilities
├── domain/
│   └── models/            # Isar collections (Person, Movie, Attribute)
├── features/
│   ├── people/
│   │   ├── domain/        # Person & attribute logic
│   │   └── presentation/  # Add/Edit screens & lists
│   └── movies/
│       ├── domain/        # Movie model
│       └── presentation/  # Movie detail & cast linking
├── main.dart              # App entry & Isar initialization
assets/
└── fonts/                 # Custom fonts & static assets

---

## 📦 Installation & Setup

### ✅ Prerequisites
- Flutter SDK (latest stable)
- Android Studio or VS Code
- **Android SDK 36** (required for current plugin compatibility)

---

### 🔽 Clone the Repository
```bash
git clone https://github.com/yourusername/talent_directory.git
cd talent_directory

---

### 📥 Install Dependencies
```bash
flutter pub get

---

### 🧬 Generate Isar Schemas

Required whenever models change:
```bash
dart run build_runner build --delete-conflicting-outputs

---

### ▶️ Run the App

```bash
flutter run

---

### 🏗 Build Instructions
### ⚠️ Android Build Note

This project is configured to use Android SDK 36.

If you encounter resource linking errors or plugin mismatches, ensure the following files match the forced SDK overrides included in this project:
android/app/build.gradle.kts

build.gradle.kts (root)

---

### 📦 Build Release APK
```bash 
flutter clean
flutter build apk --release

###📍 Output location:
```text
build/app/outputs/flutter-apk/app-release.apk

---

### 📝 Usage Tips
### 🔗 Adding Links

Just type google.com — the app automatically treats it as https://google.com.

### 🧩 Managing Attributes

Use the side drawer to add Nationalities, Ethnicities, or Body Types.
They instantly appear in dropdown menus.

🎬 Linking Cast to Movies

Open a movie → tap Add Cast → search existing people → link instantly.

---

### 🤝 Contributing

Pull requests are welcome.
For major changes, please open an issue first to discuss your ideas.

---

Built with ❤️ using Flutter + Isar
Fast. Offline. Clean. Scalable.

---
