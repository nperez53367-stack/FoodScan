import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/product_screen.dart';
import 'screens/camera_screen.dart';
import 'models/product_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const FoodScanApp(),
    ),
  );
}

class FoodScanApp extends StatelessWidget {
  const FoodScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtener el tema del provider
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodScan',
      theme: themeProvider.getThemeData(),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const MainScreen(), //  Ahora usa MainScreen
        '/scanner': (context) => const ScannerScreen(),
        '/camera': (context) => const CameraScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/producto') {
          final producto = settings.arguments as ProductModel;
          return MaterialPageRoute(
            builder: (context) => ProductScreen(producto: producto),
          );
        }
        return null;
      },
    );
  }
}
