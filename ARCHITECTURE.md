# FitMate360 — Production-Ready Flutter Architecture

## ✅ Dependency Status
`flutter pub get` ran successfully. All packages resolved.

---

## 📁 Complete Folder Structure

```
lib/
├── main.dart                          ← App entry, MultiProvider, GoRouter, Firebase init
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart         ← Routes, keys, timeouts, supported locales
│   │   └── api_endpoints.dart         ← All REST endpoint paths
│   ├── errors/
│   │   ├── app_exception.dart         ← Typed exception hierarchy
│   │   └── result.dart                ← Sealed Result<T> (Success / Failure)
│   ├── localization/
│   │   ├── app_localizations.dart     ← JSON delegate + BuildContext.tr() extension
│   │   └── locale_provider.dart       ← Runtime locale switching + persistence
│   ├── network/
│   │   ├── dio_client.dart            ← Singleton Dio factory
│   │   ├── token_interceptor.dart     ← Bearer token + 401 refresh → retry
│   │   ├── logging_interceptor.dart   ← Pretty request/response logging
│   │   └── error_interceptor.dart     ← DioException → AppException mapping
│   ├── router/
│   │   └── app_router.dart            ← GoRouter with auth redirect guards
│   ├── services/
│   │   ├── token_service.dart         ← Encrypted token storage (FlutterSecureStorage)
│   │   └── notification_service.dart  ← FCM + local notifications abstraction
│   ├── theme/
│   │   ├── app_colors.dart            ← Full color palette + gradients
│   │   ├── app_text_styles.dart       ← Inter typography scale
│   │   ├── app_theme.dart             ← Light & Dark ThemeData (Material 3)
│   │   └── theme_provider.dart        ← Runtime theme switching + persistence
│   └── utils/
│       └── validators.dart            ← Form validation functions
│
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/user_entity.dart
│   │   │   └── repositories/auth_repository.dart   ← interface
│   │   ├── data/
│   │   │   ├── models/user_model.dart               ← fromJson/toJson/copyWith
│   │   │   └── repositories/auth_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/auth_provider.dart         ← AuthStatus state machine
│   │       └── pages/
│   │           ├── splash_page.dart                 ← Animated → auth check
│   │           ├── login_page.dart
│   │           ├── register_page.dart
│   │           └── otp_page.dart                    ← 6-box OTP + countdown
│   │
│   ├── home/
│   │   └── presentation/pages/home_page.dart
│   │
│   ├── workouts/
│   │   ├── domain/
│   │   │   ├── entities/workout_entity.dart
│   │   │   └── repositories/workout_repository.dart ← interface
│   │   ├── data/
│   │   │   └── repositories/workout_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/workouts_provider.dart
│   │       └── pages/
│   │           ├── workouts_page.dart
│   │           └── workout_detail_page.dart
│   │
│   ├── subscription/
│   │   ├── domain/entities/plan_entity.dart
│   │   └── presentation/pages/subscription_page.dart
│   │
│   └── profile/
│       └── presentation/pages/profile_page.dart
│
└── shared/
    └── widgets/
        ├── app_logo.dart
        ├── app_text_field.dart
        ├── main_shell.dart
        ├── primary_button.dart
        ├── section_header.dart
        └── stat_card.dart

assets/
├── fonts/                             ← Inter .ttf files (add manually)
├── images/
├── icons/
├── animations/
└── translations/
    ├── en.json                        ← 44 English strings
    └── ar.json                        ← 44 Arabic strings
```

---

## 🏛️ Clean Architecture Layers

| Layer | Location | Rule |
|-------|----------|------|
| **Presentation** | `features/*/presentation/` | UI only — reads from Provider |
| **Domain** | `features/*/domain/` | Pure Dart — no Flutter, no HTTP |
| **Data** | `features/*/data/` | HTTP, JSON, storage adapters |
| **Core** | `lib/core/` | Cross-cutting infrastructure |

---

## 🔌 Key Packages

| Package | Purpose |
|---------|---------|
| `provider` | ChangeNotifier state management |
| `go_router` | Declarative routing + redirect guards |
| `dio` + interceptors | Networking + token refresh + logging |
| `flutter_secure_storage` | Encrypted JWT storage |
| `shared_preferences` | Theme & locale persistence |
| `firebase_messaging` | Push notifications (FCM) |
| `flutter_local_notifications` | Scheduled / local notifications |
| `equatable` | Value equality for entities |

---

## 🎨 Theme Switching

```dart
context.read<ThemeProvider>().toggleTheme();
context.read<ThemeProvider>().setTheme(ThemeMode.dark);
```

## 🌐 Language Switching

```dart
context.read<LocaleProvider>().toggleLocale();
context.read<LocaleProvider>().setLocale(const Locale('ar'));
context.tr('welcome'); // → "Welcome Back!" or "مرحباً بعودتك!"
```

## 🔔 Notifications

```dart
await NotificationService.instance.showLocalNotification(
  id: 1, title: 'Time to train! 💪', body: 'Your workout is waiting.',
);
```

---

## ⚠️ Next Steps

> [!IMPORTANT]
> Required before production:

1. **Add Inter fonts** — Download from [Google Fonts](https://fonts.google.com/specimen/Inter) → place `.ttf` files in `assets/fonts/`
2. **Firebase setup** — Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS), then uncomment Firebase init in `main.dart`
3. **API base URL** — Update `AppConstants.baseUrl`
4. **Implement missing repos** — `SubscriptionRepository`, `ProfileRepository`
5. **Add tests** — Unit tests for providers + repositories using `mocktail`

> [!TIP]
> **New feature checklist:**
> 1. `domain/entities/` → `domain/repositories/` (interface)
> 2. `data/models/` → `data/repositories/` (impl)
> 3. `presentation/providers/` → `presentation/pages/`
> 4. Register Provider in `main.dart` MultiProvider
> 5. Add route to `app_router.dart`
