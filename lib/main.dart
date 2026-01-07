import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/home_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/selection_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/results_screen.dart';
import 'screens/leaderboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://itgcpjokocrnguslyyjh.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml0Z2Nwam9rb2Nybmd1c2x5eWpoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc3NzQwNTAsImV4cCI6MjA4MzM1MDA1MH0.QUxjoy6mN0fs5K395A3Ls-PGW6eDkZftcPxnj5pcfIA',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Textbook MCQ',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      routes: {
        '/auth': (context) => const AuthScreen(),
        '/profile_setup': (context) => const ProfileSetupScreen(),
        '/home': (context) => const HomeScreen(),
        '/selection': (context) => const SelectionScreen(),
        '/quiz': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
          return QuizScreen(
            grade: args['grade']!,
            subject: args['subject']!,
            chapter: args['chapter']!,
          );
        },
        '/results': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ResultsScreen(
            score: args['score'],
            total: args['total'],
            answers: args['answers'],
            mcqs: args['mcqs'],
          );
        },
        '/leaderboard': (context) => const LeaderboardScreen(),
      },
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final session = snapshot.data?.session;
        if (session != null) {
          return FutureBuilder(
            future: Supabase.instance.client
                .from('users')
                .select()
                .eq('id', session.user.id)
                .single(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (userSnapshot.hasData && userSnapshot.data != null) {
                return const HomeScreen();
              } else {
                return const ProfileSetupScreen();
              }
            },
          );
        } else {
          return const AuthScreen();
        }
      },
    );
  }
}
