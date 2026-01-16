import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/login_page.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import 'package:stok_takip_uygulamasi/pazarlama_ekranlari/pazarlama_stok.dart';
import 'package:stok_takip_uygulamasi/pazarlama_ekranlari/pazarlama_fiyatlar.dart';
import 'package:stok_takip_uygulamasi/pazarlama_ekranlari/pazarlama_siparisler.dart';
import 'package:stok_takip_uygulamasi/pazarlama_ekranlari/pazarlama_mesajlar.dart';
import 'package:stok_takip_uygulamasi/ortak_planlayici.dart';

class PazarlamaDashboard extends StatefulWidget {
  const PazarlamaDashboard({super.key});

  @override
  State<PazarlamaDashboard> createState() => _PazarlamaDashboardState();
}

class _PazarlamaDashboardState extends State<PazarlamaDashboard> {
  int toplamUrunSayisi = 0;
  int mesajSayisi = 0;

  @override
  void initState() {
    super.initState();
    _verileriGuncelle();
  }

  void _verileriGuncelle() async {
    final data = await DbHelper.instance.queryAllRows();
    final msj = await DbHelper.instance.getMesajlar();
    
    setState(() {
      toplamUrunSayisi = data.length;
      mesajSayisi = msj.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final koyuKart = const Color(0xFF1E1E1E);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Pazarlama & Satış", style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Text("Aynen Eldiven", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white70),
                    onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage())),
                  )
                ],
              ),
              
              const SizedBox(height: 25),
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.shade900, Colors.deepOrange.shade500],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.analytics, color: Colors.white70, size: 20),
                            const SizedBox(width: 8),
                            Text("AKTİF KATALOG", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, letterSpacing: 1)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text("$toplamUrunSayisi", style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        const Text("Toplam Ürün Çeşidi", style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bar_chart, color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 25),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.3,
                  children: [
                    _buildMenuCard(
                      title: "Canlı Stok",
                      subtitle: "Anlık Takip",
                      icon: Icons.inventory_2_outlined,
                      color: Colors.cyanAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PazarlamaStok())),
                    ),
                    _buildMenuCard(
                      title: "Fiyat Listesi",
                      subtitle: "Güncel Fiyatlar",
                      icon: Icons.price_change_outlined,
                      color: Colors.greenAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PazarlamaFiyatlar())),
                    ),
                    _buildMenuCard(
                      title: "Sipariş Gir",
                      subtitle: "Satış Yap",
                      icon: Icons.shopping_cart_outlined,
                      color: Colors.orangeAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PazarlamaSiparisler())).then((_) => _verileriGuncelle()),
                    ),
                    _buildMenuCard(
                      title: "Planlayıcı",
                      subtitle: "Takvimi Aç",
                      icon: Icons.calendar_month,
                      color: Colors.purpleAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const OrtakPlanlayiciPage())),
                    ),
                    _buildMenuCard(
                      title: "Mesajlar",
                      subtitle: "Depo İletişim",
                      icon: Icons.message_outlined,
                      color: Colors.redAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PazarlamaMesajlar())),
                      badgeCount: mesajSayisi,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildMenuCard({
    required String title, 
    required String subtitle, 
    required IconData icon, 
    required Color color, 
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: color),
                ),
                const Spacer(),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
            if (badgeCount > 0)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "$badgeCount",
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}