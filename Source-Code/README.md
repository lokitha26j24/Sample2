# Servora

Servora is a Flutter government-services portal application designed with a clean civic Material 3 theme, persistent local SQLite storage, salted cryptographic authentication, and responsive mobile/tablet/web layouts.

> **Demo Notice:** All application records, statuses, notifications, and community posts are stored locally on the device for demonstration purposes and are not live government integrations.

---

## Features

- **Onboarding & Authentication**
  - Animated **Splash Screen** with automatic session restoration.
  - **Welcome Screen** with **Login** and **Register** navigation.
  - **Registration Screen** with Full Name, Username, Email, Phone, Password, Confirm Password, inline validation, and independent password visibility toggles.
  - **Login Screen** with credential validation, **Forgot Password** screen, and error handling.
  - **Profile Screen** for viewing/editing Full Name, Email, and Phone, plus **Logout**.
- **Government Services Discovery**
  - **Home Dashboard** with personalized welcome banner, quick actions, category card grid, filter chips, and responsive service cards.
  - **4 Service Categories:** Identity Services, Certificates, Welfare Schemes, and Public Services.
  - **Catalog:** Aadhaar Card Services, PAN Card Services, Voter ID Services, Birth Certificate Copy, Income Certificate, Residency Certificate, Housing Support Scheme, Student Grant Application, Driver License Renewal, and Civic Issue Report.
  - **Global Search Screen** filtering services by name, category, or description.
  - **Service Details Screen** displaying eligibility, required documents, numbered procedure, fee/duration pills, copyable official website link, **View Application Guide**, and **Apply Now**.
  - **Application Guide Screen** with a service selector dropdown and step-by-step checklist.
- **Applications & Tracking**
  - Reusable **Service Application Form** with validation and loading state.
  - Unique reference number generation (`SRV-YYYYMMDD-XXXXXX`) saved to SQLite.
  - **Application Confirmation Screen** displaying reference number and summary.
  - **Application Tracking Screen** (lookup by reference number) clearly labeled as local demo data.
  - **Application History Screen** filtered for the logged-in user with empty-state handling.
- **Community & Notifications**
  - **Community Screen** and **Community Post Details Screen** for public-service discussions.
  - **Create Post Screen** persisting posts to SQLite linked to the logged-in user.
  - **Notifications Screen** with read/unread states and **Mark all read**.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| Framework | Flutter & Dart (Material 3) |
| Local Database | `sqflite` (SQLite schema v4), `path` |
| Security | `crypto` (iterated salted SHA-256 + `Random.secure()`) |
| State Management | `ChangeNotifier` (`AppProvider`) + `InheritedNotifier` (`AppScope`) |
| Testing | `flutter_test`, `sqflite_common_ffi` |

---

## Project Structure

```text
Source-Code/
├── lib/
│   ├── data/           # Default seeded services, community posts, notifications
│   ├── models/         # Immutable data models with JSON & SQLite mapping
│   ├── providers/      # AppProvider & AppScope state management
│   ├── repositories/   # SQLite & in-memory repositories
│   ├── screens/        # App screens (Splash, Auth, Home, Services, Community, Profile)
│   ├── services/       # Business logic (Authentication, Catalog, Booking, Submission)
│   ├── storage/        # AppDatabase (SQLite v4), SessionStorage, LocalStorage
│   ├── theme/          # AppColors, AppTypography, AppTheme
│   ├── utils/          # AppConstants, Validators, PasswordHasher, Responsive
│   ├── widgets/        # Reusable cards, form fields, headers, ResponsiveContainer
│   ├── app.dart        # ServoraApp root widget & dependency wiring
│   └── main.dart       # Entry point
└── test/               # Unit, repository, and widget tests (46 tests)
```

---

## Database Design (SQLite Schema v4)

Managed by `AppDatabase` (`servora.db`) with `onCreate` and `onUpgrade` migrations:

- **`users`** (`id` PK, `full_name`, `username` `UNIQUE COLLATE NOCASE`, `email` `UNIQUE COLLATE NOCASE`, `phone`, `password_salt`, `password_hash`, `created_at`)
- **`sessions`** (`id` PK, `user_id`, `token` `UNIQUE`, `created_at`)
- **`applications`** (`id` PK / reference number, `service_id`, `service_title`, `category`, `applicant_name`, `email`, `phone`, `address`, `notes`, `status`, `submitted_at`)
- **`community_posts`** (`id` PK, `title`, `author_name`, `author_id`, `category`, `summary`, `body`, `posted_at`, `likes_count`, `replies_count`)

---

## Authentication & Session Flow

- Passwords are **never** stored in plain text.
- On registration, `PasswordHasher.generateSalt()` creates a unique 16-byte random hex salt (`Random.secure()`), and `PasswordHasher.hashPassword()` derives an iterated SHA-256 hash (`10,000` rounds).
- On login, password verification uses a constant-time comparison.
- A random session token is saved to the `sessions` table on login/register, restored automatically on `SplashScreen`, and cleared securely on `logout()`.

```mermaid
flowchart LR
    Splash["SplashScreen"] -->|restoreSession() valid| Home["HomeScreen"]
    Splash -->|no active session| Welcome["WelcomeScreen"]
    Welcome --> Login["LoginScreen"]
    Welcome --> Register["RegisterScreen"]
    Login --> Forgot["ForgotPasswordScreen"]
    Login -->|auth success| Home
    Register -->|creates salted hash & session| Home
    Home -->|logout() clears session| Welcome
```

---

## Screen-to-Screen Data Flow

```mermaid
flowchart TD
    Home["HomeScreen"] --> Categories["CategoryServicesScreen"]
    Home --> Search["GlobalSearchScreen"]
    Home --> Notifications["NotificationsScreen"]
    Home --> Tracking["ApplicationTrackingScreen"]
    Home --> History["ApplicationHistoryScreen"]
    Home --> Community["CommunityScreen"]
    Home --> Profile["ProfileScreen"]

    Categories --> Details["ServiceDetailsScreen"]
    Search --> Details
    Home --> Details

    Details --> Guide["ApplicationGuideScreen"]
    Details --> Apply["ServiceApplicationScreen"]
    Guide --> Apply
    Apply -->|saves to SQLite & generates SRV ref| Confirm["ApplicationConfirmationScreen"]
    Confirm --> Home

    Community --> CreatePost["CreatePostScreen"]
    Community --> PostDetails["CommunityPostDetailsScreen"]
    CreatePost -->|saves to SQLite with authorId| Community
```

---

## Setup Instructions

Run all Flutter commands from `Common-Template/Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # Web
flutter run                              # Android device / emulator
```

### Verification Commands

```powershell
dart format lib test
flutter analyze
flutter test
```
