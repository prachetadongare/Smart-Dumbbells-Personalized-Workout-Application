
Integration README
==================

1. Copy files:
   - Place the Dart files from this package into your Flutter project's `lib/` folder:
     login.dart
     signup.dart
     auth_service.dart
     verifyemail.dart
     forgot.dart
     wrapper.dart
     main.dart (sample)

2. Update pubspec.yaml:
   - Add the dependencies shown in pubspec.txt
   - Run: flutter pub get

3. Firebase setup:
   - Add your Android app and iOS app in Firebase console.
   - For Android, add SHA-1 and SHA-256 keys. Download google-services.json to android/app/.
   - For iOS, configure Google sign-in plist and bundle id.

4. Configure routes:
   - The sample main.dart uses routes for '/', '/login', '/signup', '/verify', '/forgot'.
   - Implement your HomePage and register it as route '/home'.

5. Notes:
   - The AuthService implements a 30-day re-login policy. Change forceReloginDays in auth_service.dart if you want a different period.
   - For social sign-in, ensure OAuth clients are set up in Google Cloud Console and linked to Firebase.

6. Troubleshooting common errors:
   - "invalid-credential" -> sign out and sign in again. AuthService.signInWithGoogle already retries once.
   - "user-not-found" / "wrong-password" -> shown as friendly messages by userFriendlyError().

7. Testing:
   - Test Email/Password sign-up flow, verify email flow, Google Sign-In sign-in and sign-out.
   - Test after clearing app data / reinstall — user should be required to login.

