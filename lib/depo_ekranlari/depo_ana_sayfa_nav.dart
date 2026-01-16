import 'package:flutter/material.dart';
import 'depo_dashboard.dart';
import 'depo_ana_ekran.dart';
import 'depo_gorevler.dart';
import 'depo_mesajlar.dart';
import '../login_page.dart'; 

class DepoAnaSayfaNav extends StatefulWidget {
  const DepoAnaSayfaNav({super.key});

  @override
  State<DepoAnaSayfaNav> createState() => _DepoAnaSayfaNavState();
}

class _DepoAnaSayfaNavState extends State<DepoAnaSayfaNav> {
  int _seciliSayfaIndex = 0;

  final List<Widget> _sayfalar = [
    const DepoDashboard(), 
    const DepoAnaEkran(),  
    const DepoGorevler(),  
    const DepoMesajlar(),  
  ];

  void _cikisYap() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _sayfalar[_seciliSayfaIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            )
          ]
        ),
        child: BottomNavigationBar(
          currentIndex: _seciliSayfaIndex,
          onTap: (index) {
            setState(() {
              _seciliSayfaIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1A237E), 
          unselectedItemColor: Colors.grey, 
          showUnselectedLabels: true,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Özet',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2),
              label: 'Stok',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.task_alt_outlined),
              activeIcon: Icon(Icons.task_alt),
              label: 'Görevler',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.message_outlined),
              activeIcon: Icon(Icons.message),
              label: 'İstekler',
            ),
          ],
        ),
      ),
    );
  }
}