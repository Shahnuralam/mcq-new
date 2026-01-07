# Textbook MCQ

A gamified mobile application for Bangladesh's education system.

## Setup

1. Install Flutter: https://flutter.dev/docs/get-started/install

2. Clone or use this project.

3. Run `flutter pub get` to install dependencies.

4. Set up Supabase:
   - Create account at supabase.com
   - Create project
   - Run the SQL in schema.sql to create tables
   - Update anon key and URL in main.dart

5. For web: `flutter build web`

6. Deploy build/web to Vercel.

## Features

- OTP-based authentication
- User profiles
- MCQ quizzes with timer
- Results and feedback
- Leaderboards
- Gamification (XP, badges)

## Database Schema

See schema.sql for tables.

## TODO

- Add more modules
- Localization
- Offline support
- Notifications
- Admin panel
