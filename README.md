# Smart Resume Builder & Job Application Tracker

> A complete offline-first Flutter mobile application for building resumes and tracking job applications.

[![Flutter](https://img.shields.io/badge/Flutter-3.32.0-blue?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.8.0-blue?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## 📱 Features

### Resume Builder
- ✅ Create multiple resumes
- ✅ Edit & delete resumes
- ✅ Preview resumes in document format
- ✅ Personal details (name, email, phone, address)
- ✅ Education (college, degree, CGPA, years)
- ✅ Dynamic skills with chip input
- ✅ Optional work experience (add/edit/delete)
- ✅ Form validation on all fields
- ✅ Referential integrity (linked resumes protected from deletion)

### Job Application Tracker
- ✅ Add/edit/delete applications
- ✅ UUID-generated unique application IDs
- ✅ Link applications to specific resumes
- ✅ Status tracking (Applied → Shortlisted → Interview → Rejected/Selected)
- ✅ Color-coded status badges
- ✅ Notes and location fields

### Dashboard
- ✅ Total stats (applications, resumes, selected, interviews)
- ✅ Interactive pie chart (fl_chart)
- ✅ Bar chart by status
- ✅ Recent applications list

### Search & Filter
- ✅ Real-time search by company/role/location
- ✅ Filter by application status
- ✅ Date range filter (from/to)
- ✅ Clear all filters

### Offline Support
- ✅ 100% offline with Hive local storage
- ✅ Internet detection via connectivity_plus
- ✅ Offline banner indicator
- ✅ Sync queue for Firebase when reconnected
- ✅ Firebase integration stub (ready to enable)

### Authentication
- ✅ Splash screen with animation
- ✅ Login screen (local auth, no Firebase required)
- ✅ Register screen
- ✅ Skip login option
- ✅ Persistent session via Hive

### UI/UX
- ✅ Material 3 design
- ✅ Dark mode support
- ✅ Poppins typography (Google Fonts)
- ✅ Smooth animations and transitions
- ✅ Bottom navigation bar
- ✅ Empty state illustrations

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.32.0+
- Dart 3.8.0+
- Android Studio / VS Code
- Android emulator or physical device

### Installation

```bash
# Clone the repository
git clone https://github.com/your-username/smart_resume_builder.git
cd smart_resume_builder

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## 🔥 Firebase Setup (Optional)

The app works **fully offline** without Firebase. To enable cloud sync:

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add Android app with package name `com.smartresume.smart_resume_builder`
3. Download `google-services.json` → place in `android/app/`
4. In `lib/services/firebase_service.dart`, set `isAvailable = true`
5. Uncomment Firebase import and implementation code

---

## 📁 Folder Structure

```
lib/
 ├── core/
 │    ├── constants/         # App constants, colors, box names
 │    ├── theme/             # Material 3 light/dark themes
 │    └── utils/             # Validators, date formatter
 ├── features/
 │    ├── auth/
 │    │    └── screens/      # Splash, Login, Register
 │    ├── resume/
 │    │    ├── screens/      # List, Form, Preview
 │    │    └── widgets/      # ResumeCard, SkillChipInput, SectionHeader
 │    ├── applications/
 │    │    ├── screens/      # List, Form
 │    │    └── widgets/      # ApplicationCard, StatusBadge
 │    ├── dashboard/
 │    │    └── screens/      # Dashboard with charts
 │    └── search/
 │         └── screens/      # Search & Filter
 ├── models/                 # ResumeModel, JobApplicationModel, etc.
 ├── repositories/           # Resume + Application repositories
 ├── services/               # Hive, Connectivity, Firebase
 ├── providers/              # Riverpod providers
 ├── widgets/                # Shared widgets
 ├── routes/                 # go_router configuration
 └── main.dart
```

---

## 📦 Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| flutter_riverpod | ^2.6.1 | State management |
| go_router | ^14.6.2 | Navigation |
| hive_flutter | ^1.1.0 | Local storage |
| hive | ^2.2.3 | NoSQL database |
| firebase_core | ^3.9.0 | Firebase (optional) |
| firebase_auth | ^5.4.0 | Authentication (optional) |
| cloud_firestore | ^5.5.0 | Cloud sync (optional) |
| uuid | ^4.5.0 | Unique ID generation |
| connectivity_plus | ^6.1.1 | Internet detection |
| fl_chart | ^0.70.0 | Charts & graphs |
| google_fonts | ^6.2.1 | Poppins typography |
| intl | ^0.20.2 | Date formatting |

---

## 🗃️ Database Models

### ResumeModel
```dart
id, title, fullName, email, phone, address,
education (EducationModel), skills (List<String>),
experiences (List<ExperienceModel>), updatedAt, createdAt, isSynced
```

### JobApplicationModel
```dart
id (UUID), company, role, dateApplied, resumeId, resumeTitle,
notes, location, status, createdAt, updatedAt, isSynced
```

### EducationModel
```dart
college, degree, cgpa, startYear, endYear
```

### ExperienceModel
```dart
company, role, duration, description
```

---

## 📸 Screenshots

| Splash | Login | Dashboard |
|--------|-------|-----------|
| _placeholder_ | _placeholder_ | _placeholder_ |

| Resume List | Resume Form | Application Tracker |
|-------------|-------------|---------------------|
| _placeholder_ | _placeholder_ | _placeholder_ |

---

## 🔄 Recommended Git Commit Structure

```
feat: Project initialization - Flutter setup + pubspec
feat: Core - theme, constants, validators
feat: Models - ResumeModel, JobApplicationModel with Hive adapters
feat: Services - Hive, Connectivity, Firebase stub
feat: Repositories - Resume + Application with offline sync
feat: Providers - Riverpod StateNotifiers
feat: Module 1&2 - Resume Builder + List screens
feat: Module 3&4 - Job Applications + Status Tracking
feat: Module 5 - Dashboard with fl_chart
feat: Module 7 - Search & Filter screen
feat: Auth - Splash, Login, Register screens
feat: Routing - go_router configuration
docs: README.md
```

---

## 📝 License

MIT © 2025 Smart Resume Builder
