# Math Game

A math practice game built with **Flutter**. A **PHP/MySQL** backend handles user accounts and records every answer.

Players sign up, choose a level and an operation, solve randomly generated equations, and get instant feedback. Each answer is saved to the database.

## Features

- Register and log in (passwords hashed with `password_hash` and checked with `password_verify`)
- Two difficulty levels (Level 1, Level 2)
- Three operations: addition, multiplication, division
- Random equations, with instant feedback on each answer
- Score summary at the end of the game
- Every answer is stored in MySQL with the equation, the user's answer and whether it was correct
- Runs on web and mobile

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | Flutter (Dart), `http` |
| Backend | PHP (prepared statements) |
| Database | MySQL / MariaDB |

## Project structure

```
lib/
  main.dart          Registration screen
  login.dart         Login screen
  game.dart          Game screen: levels, operations, scoring
  config.dart        Backend base URL
backend/
  db_connection.php  Database connection
  register.php       Create an account
  login.php          Log in and return the user ID
  save_question.php  Save each answered equation
math_game_db.sql     Database schema
web/                 Flutter web entry point
```

## Getting started

### 1. Backend (XAMPP)

1. Install [XAMPP](https://www.apachefriends.org/) and start **Apache** and **MySQL**.
2. Copy the `backend` folder to `C:\xampp\htdocs\math_game\backend`.
3. Open phpMyAdmin (`http://localhost/phpmyadmin`), create a database named `math_game_db`, and import `math_game_db.sql`.
4. If your MySQL user or password isn't the XAMPP default, update `backend/db_connection.php`.

### 2. Flutter app

```bash
flutter pub get
flutter run -d chrome
```

The backend URL lives in `lib/config.dart`:

```dart
const String apiBaseUrl = 'http://localhost/math_game/backend';
```

On an Android emulator, set it to `http://10.0.2.2/math_game/backend`.

## Author

Mohammad Itawi ([@Mhmditawi](https://github.com/Mhmditawi))
