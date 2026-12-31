# Talenta

A peer-to-peer skill-sharing and mentorship Flutter application powered by **Firebase Authentication** and **Cloud Firestore**, styled with a **Material 3** blue-purple theme.

---

## 1. Overview

- **App Name:** `talenta`
- **Application ID / Bundle ID:** `com.app254.talenta`
- **Firebase Project:** `talenta-254`
- **UI & Design:** Material 3 (`AppTheme.light` & `AppTheme.dark`), `Plus Jakarta Sans` typography (`google_fonts`), rounded cards, responsive layout constraints (`AppResponsiveBody`), and unified loading, empty, and error states (`AppLoadingState`, `AppEmptyState`, `AppErrorState`).

---

## 2. Features

- **Authentication & Persistent Sessions:** Email/password Login (`LoginScreen`), Registration (`SignupScreen`), Forgot Password reset dialog, Logout, and persistent session routing (`AppAuthProvider` / `AuthScope`).
- **5-Tab Navigation:** `MainShell` with Material 3 `NavigationBar` (`Home`, `Explore`, `Create`, `Request`, `Profile`).
- **Home Feed:** Personalized welcome banner, real-time search, category chips (`Technology`, `Art`, `Music`, `Language`, `Fitness`, `Business`), Recent Skill Offers, Request Updates, Completed Exchanges, and Chat Activity.
- **Explore, Search & Sort:** Responsive `SkillCard` grid backed by Firestore `skills`, multi-field search (skill name, category, mentor name), category filters, and sorting (`Newest`, `Top Rated`, `A-Z`).
- **Skill Details & Mentor Profiles:** `SkillDetailScreen` with description, mentor profile link (`MentorProfileScreen`), favorite toggle, and `LearningRequestFormScreen` (message + preferred learning method).
- **Skill Publishing & Management:** Validated skill submission form (`CreateScreen`) and `MySkillsScreen` to view, edit, and delete published skills.
- **Learning Requests & Real-Time Statuses:** `RequestScreen` with **Sent** and **Received** tabs, authorized status transitions (`Pending`, `Accepted`, `Rejected`, `Completed`), and live Firestore stream synchronization (`RequestProvider` / `RequestScope`).
- **Real-Time Chat:** Deterministic chat creation on request acceptance (preventing duplicates) and `ChatDetailScreen` with message bubbles, timestamps, sender details, and auto-scroll.
- **Saved Skills, Ratings & Notifications:** `SavedSkillsScreen` for Firestore favorites, learner 1–5 star ratings and reviews on completed exchanges (`ReviewRepository`), and `NotificationsScreen` with unread badge tracking.

---

## 3. Architecture & Folder Structure

```text
lib/
├── main.dart                         # App entry, Firebase init, AuthScope & RequestScope
├── firebase_options.dart             # FlutterFire configuration for talenta-254
├── models/                           # Data models & Firestore serialization
│   ├── app_notification.dart
│   ├── chat_thread.dart
│   ├── favorite_item.dart
│   ├── learn_request.dart
│   ├── skill_item.dart
│   ├── skill_review.dart
│   └── user_profile.dart
├── repositories/                     # Cloud Firestore data access & security checks
│   ├── chat_repository.dart
│   ├── favorite_repository.dart
│   ├── notification_repository.dart
│   ├── request_repository.dart
│   ├── review_repository.dart
│   ├── skill_repository.dart
│   └── user_repository.dart
├── services/                         # Auth service & Firestore collection constants
│   ├── auth_service.dart
│   └── firestore_collections.dart
├── providers/                        # Reactive state management
│   ├── auth_provider.dart
│   └── request_provider.dart
├── screens/                          # Application screens & navigation shell
├── widgets/                          # Reusable SkillCard & shared state widgets
└── theme/                            # Material 3 light & dark themes
```

- **Firestore Collections:** `users`, `skills`, `requests`, `chats` (with `messages` subcollection), `favorites`, `notifications`, and `reviews`, secured via [firestore.rules](firestore.rules).

---

## 4. Setup & Installation

### Prerequisites
- **Flutter SDK** (Dart `^3.14.4`)
- **Firebase CLI** & **FlutterFire CLI** (for deploying Firestore rules or reconfiguring platforms)

### Steps
```bash
# 1. Navigate to the Flutter project
cd Common-Template/Source-Code/talenta

# 2. Install dependencies
flutter pub get

# 3. (Optional) Re-run FlutterFire configuration if needed
flutterfire configure --project=talenta-254

# 4. Deploy Firestore security rules
firebase deploy --only firestore:rules --project talenta-254

# 5. Run the application
flutter run
```

---

## 5. Testing & Verification

Run static analysis and the widget/unit test suite from `Common-Template/Source-Code/talenta`:

```bash
flutter analyze
flutter test
```

- `flutter analyze`: **0 issues** (`No issues found!`)
- `flutter test`: **26 tests passing** covering authentication flows, bottom navigation, `SkillCard`, Explore search/sort/filter, `SkillDetailScreen`, `CreateScreen`, `MySkillsScreen`, `ProfileScreen`, `EditProfileScreen`, `MentorProfileScreen`, `LearningRequestFormScreen`, `RequestScreen` (Sent/Received & authorized status transitions), `RequestScope` live streams, deterministic `ChatRepository`, `ChatDetailScreen` real-time messaging, `SavedSkillsScreen`, learner ratings/reviews, and `NotificationsScreen`.
