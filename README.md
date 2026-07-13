# 🚗 Car Style

Car Style is a Flutter application that connects customers with mechanics and administrators to simplify vehicle maintenance, service requests, and spare parts management.

---

## 📱 Features

### Customer
- User Registration & Login
- Reset Password
- Browse Available Services
- Create Maintenance Orders
- Track Order Status
- Receive Notifications

### Mechanic
- View Assigned Orders
- Update Order Status
- Manage Customer Requests

### Admin
- Manage Users
- Add/Edit/Delete Services
- Assign Roles
- Monitor Orders
- Full Dashboard Management

---

## 🛠️ Technologies Used

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- BLoC (flutter_bloc)
- GetIt (Dependency Injection)
- Injectable
- Shared Preferences

---

## 📂 Project Structure

```
lib/
 ├── core/
 ├── features/
 │    ├── authentication
 │    ├── customer
 │    ├── technician
 │    ├── admin
 │    ├── register
 │    └── splash_onboarding
 ├── firebase_options.dart
 └── main.dart
```

The project follows **Clean Architecture** with:

- Presentation
- Domain
- Data


---

## 🔥 Firebase

This project uses Firebase for:

- Authentication
- Cloud Firestore

Make sure Firebase is configured correctly before running the application.

---

## 👤 Admin Account

Use the following credentials to access the Admin Dashboard:

**Email**

```
admin@gmail.com
```

**Password**

```
admin
```

---

## 📦 Release Build

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be located at:

```
build/app/outputs/flutter-apk/app-release.apk
```

---

## 📌 Notes

- Internet connection is required.
- Firebase services must be enabled.
- The Admin account is pre-configured for testing and evaluation purposes.

---

## 👨‍💻 Developed By

Abdo Moshref

Flutter Developer