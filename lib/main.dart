import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/conversion_service.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ConversionService(),
      child: MaterialApp(
        title: 'QCR PDF→CSV変換ツール',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          cardTheme: const CardThemeData(
            elevation: 2,
            margin: EdgeInsets.all(8),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
