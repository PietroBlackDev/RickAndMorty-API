import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:rickmorty/pages/my_home_page.dart';
import 'package:rickmorty/pages/splashScreen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark(useMaterial3: true);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rick & Morty Space List',
      theme: base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: const Color(0xFF00FFB2), // verde neon
          secondary: const Color(0xFF8A2BE2), // roxo neon
          surface: const Color(0xFF0C0F1A),
          background: const Color(0xFF070911),
        ),
        textTheme: GoogleFonts.orbitronTextTheme(
          base.textTheme,
        ).apply(bodyColor: Colors.white, displayColor: Colors.white),
        listTileTheme: const ListTileThemeData(
          iconColor: Colors.white,
          textColor: Colors.white,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/home': (context) => MyHomePage(),
      },
    );
  }
}
