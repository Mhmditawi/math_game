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
# Math Game

A fun and interactive math game designed to challenge and enhance your math skills. This project uses Flutter for the frontend and integrates a backend for logging gameplay data.

## Features
- Choose from different levels of difficulty (Level 1, Level 2).
- Select your preferred mathematical operation (Addition, Multiplication, Division).
- Get instant feedback on your answers.
- View your score summary at the end of the game.
- Responsive UI for mobile and web.

## Screenshots
<!-- Add screenshots of your app here -->
| Home Screen  | Game Screen |
|--------------|-------------|
| ![Home](assets/screenshots/home_screen.png) | ![Game](assets/screenshots/game_screen.png) |

## How It Works
1. **Registration**: Users can register by providing their name, email, and password.
2. **Login**: Authenticate using your registered email and password.
3. **Gameplay**:
   - Solve equations generated dynamically based on selected levels and operations.
   - Submit your answers and receive instant feedback.
4. **Score Summary**: View a summary of your performance at the end of the game.

## Tech Stack
- **Frontend**: Flutter (Dart)
- **Backend**: PHP scripts for user authentication and data handling
- **Database**: MySQL for storing user data and game results
- **Deployment**: Web and Mobile-ready

## Folder Structure

