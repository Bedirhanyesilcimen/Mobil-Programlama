import 'package:flutter/material.dart';
import 'pazarlama_dashboard.dart';    
import 'pazarlama_siparisler.dart';   
import 'pazarlama_stok.dart';       
import 'pazarlama_mesajlar.dart';   

class PazarlamaAnaSayfaNav extends StatefulWidget {
  const PazarlamaAnaSayfaNav({super.key});

  @override
  State<PazarlamaAnaSayfaNav> createState() => _PazarlamaAnaSayfaNavState();
}

class _PazarlamaAnaSayfaNavState extends State<PazarlamaAnaSayfaNav> {
  int _seciliSayfaIndex = 0;

  final List<Widget> _sayfalar = [
    const PazarlamaDashboard(),
    const PazarlamaSiparisler(),
    const PazarlamaStok(),
    const PazarlamaMesajlar(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _sayfalar[_seciliSayfaIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))]
        ),
        child: BottomNavigationBar(
          currentIndex: _seciliSayfaIndex,
          onTap: (index) => setState(() => _seciliSayfaIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.orange[800],
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Özet'),
            BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), activeIcon: Icon(Icons.shopping_cart), label: 'Sipariş'),
            BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'Stok'),
            BottomNavigationBarItem(icon: Icon(Icons.message_outlined), activeIcon: Icon(Icons.message), label: 'Mesaj'),
          ],
        ),
      ),
    );
  }
}