import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/login_page.dart';
// Tarih formatı için bu iki paketi ekledik
import 'package:intl/date_symbol_data_local.dart'; 
import 'package:intl/intl.dart';

void main() async {
  // Flutter motorunu hazırlar
  WidgetsFlutterBinding.ensureInitialized();
  
  // Türkçe tarih formatını başlatır (Planlayıcı hatasını çözen satır)
  await initializeDateFormatting('tr_TR', null);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AynenEldiven',
      theme: ThemeData(
        // Koyu tema ağırlıklı tasarım
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF121212), 
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}