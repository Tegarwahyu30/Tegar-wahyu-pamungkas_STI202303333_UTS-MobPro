import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const PersonalJournalApp());
}

class PersonalJournalApp extends StatelessWidget {
  const PersonalJournalApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Personal Journal',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF8FB),
        primaryColor: const Color(0xFF7FB3FF),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF7FB3FF),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
        ),
        textTheme: const TextTheme(
          titleLarge:
              TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontFamily: 'Poppins'),
        ),
      ),
      home: const HomePage(),
    );
  }
}
