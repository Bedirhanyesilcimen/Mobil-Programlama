import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import 'package:stok_takip_uygulamasi/depo_ekranlari/depo_dashboard.dart';
import 'package:stok_takip_uygulamasi/admin_panel.dart';
// DOĞRU YOL BURASI:
import 'package:stok_takip_uygulamasi/pazarlama_ekranlari/pazarlama_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _isLoading = false;

  void _girisYap() async {
    setState(() => _isLoading = true);
    String username = _userController.text.trim();
    String password = _passController.text.trim();

    bool girisBasarili = await DbHelper.instance.loginCheck(username, password);

    if (girisBasarili) {
      User? user = await DbHelper.instance.getUser(username);
      if (user != null) {
        if (!mounted) return;
        
        // YÖNLENDİRME MANTIĞI
        if (user.role == 'yonetici') {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AdminPanel()));
        } else if (user.role == 'satis') {
          // Satış rolü artık doğru dosyaya gidiyor
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PazarlamaDashboard()));
        } else {
          // Depo rolü
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DepoDashboard()));
        }
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text("Hatalı Kullanıcı Adı veya Şifre"), backgroundColor: Colors.red.shade700),
      );
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFCCFF00).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.inventory_2, size: 60, color: Color(0xFFCCFF00)),
              ),
              const SizedBox(height: 24),
              const Text("Aynen Eldiven", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              const Text("Stok Takip ve ERP Sistemi", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 48),
              
              TextField(
                controller: _userController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: "Kullanıcı Adı", prefixIcon: Icon(Icons.person_outline, color: Colors.grey)),
              ),
              const SizedBox(height: 16),
              
              TextField(
                controller: _passController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: "Şifre", prefixIcon: Icon(Icons.lock_outline, color: Colors.grey)),
              ),
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _girisYap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFCCFF00),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                  ),
                  child: _isLoading ? const CircularProgressIndicator() : const Text("GİRİŞ YAP", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}