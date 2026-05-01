# Task Manager App 📝

A Flutter-based CRUD application that utilizes Back4App (BaaS) for seamless backend management, database storage, and user authentication.

## 🚀 Features
* **Student Authentication:** Secure registration and login restricted exclusively to `@bits.edu` domain users.
* **Cloud Database:** Real-time data storage using Back4App (Parse Server).
* **Full CRUD Operations:** Users can Create, Read, Update, and Delete their own specific tasks.
* **Data Privacy:** Pointers ensure users only have access to tasks they created.
* **State Management:** Dynamic UI updates and secure session management.

## 🛠️ Technology Stack
* **Frontend:** Flutter (Dart)
* **Backend as a Service (BaaS):** Back4App
* **Database:** Back4App Cloud NoSQL Database

## 📸 Screenshots
1. Login Screen:

![alt text](image.png)

2. Task Screen:

![alt text](image-1.png)


## ⚙️ How to Run Locally
1. Clone this repository.
2. Ensure Flutter is installed and configured.
3. Run `flutter pub get` to install the Parse SDK dependencies.
4. To run this app, you must provide your Back4App credentials using `--dart-define` flags:
```bash
flutter run -d chrome \
  --dart-define=BACK4APP_APP_ID=your_app_id \
  --dart-define=BACK4APP_CLIENT_KEY=your_client_key
