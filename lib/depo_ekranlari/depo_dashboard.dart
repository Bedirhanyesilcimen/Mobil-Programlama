import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import 'package:stok_takip_uygulamasi/login_page.dart';
import 'package:stok_takip_uygulamasi/depo_ekranlari/stok_islem_page.dart';
import 'package:stok_takip_uygulamasi/ortak_planlayici.dart';
import 'package:stok_takip_uygulamasi/depo_ekranlari/depo_siparis_takip.dart';
import 'package:stok_takip_uygulamasi/depo_ekranlari/gecmis_stok_page.dart';
import 'package:stok_takip_uygulamasi/depo_ekranlari/stok_listesi_page.dart'; 

class DepoDashboard extends StatefulWidget {
  const DepoDashboard({super.key});

  @override
  State<DepoDashboard> createState() => _DepoDashboardState();
}

class _DepoDashboardState extends State<DepoDashboard> {
  List<Map<String, dynamic>> urunlerListesi = [];
  List<Map<String, dynamic>> mesajlar = [];
  int toplamStok = 0;

  @override
  void initState() {
    super.initState();
    _verileriGetir();
  }

  void _verileriGetir() async {
    final urunler = await DbHelper.instance.getStoklar();
    final msj = await DbHelper.instance.getMesajlar();
    
    int t = 0;
    for (var u in urunler) {
      t += (int.tryParse(u['miktar'].toString()) ?? 0);
    }
    
    setState(() {
      urunlerListesi = urunler;
      toplamStok = t;
      mesajlar = msj;
    });
  }
  void _elleDuzenle(Map<String, dynamic> urun) {
    TextEditingController barkodController = TextEditingController(text: urun['barkod']?.toString() ?? "");
    TextEditingController miktarController = TextEditingController(text: urun['miktar'].toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("Düzenle: ${urun['urunAdi']}", style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: barkodController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Barkod Numarası",
                labelStyle: TextStyle(color: Colors.cyanAccent),
                prefixIcon: Icon(Icons.qr_code, color: Colors.cyanAccent),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.cyanAccent)),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: miktarController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Stok Miktarı",
                labelStyle: TextStyle(color: Colors.greenAccent),
                prefixIcon: Icon(Icons.numbers, color: Colors.greenAccent),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.greenAccent)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              final db = await DbHelper.instance.database;
              await db.rawUpdate(
                'UPDATE stoklar SET barkod = ?, miktar = ? WHERE id = ?',
                [barkodController.text.trim(), int.tryParse(miktarController.text) ?? 0, urun['id']]
              );
              Navigator.pop(context);
              _verileriGetir(); 
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("✅ Güncellendi"), backgroundColor: Colors.green)
              );
            },
            child: const Text("KAYDET", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Depo Yönetimi", style: TextStyle(color: Colors.grey)), Text("Aynen Eldiven", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))]),
                  IconButton(icon: const Icon(Icons.logout, color: Colors.white70), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginPage()))),
                ],
              ),
              const SizedBox(height: 20),

              InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const StokListesiPage())).then((_) => _verileriGetir()),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.blue.shade900, Colors.purple.shade900]), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white10)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text("TOPLAM ENVANTER", style: TextStyle(color: Colors.white70, fontSize: 12)), const SizedBox(height: 5), Text("$toplamStok", style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)), const Text("Yönetmek için dokunun", style: TextStyle(color: Colors.cyanAccent, fontSize: 12))]),
                    const Icon(Icons.arrow_forward, color: Colors.white)
                  ]),
                ),
              ),
              const SizedBox(height: 20),

      
              Expanded(
                flex: 4,
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.3,
                  children: [
                    _menuBtn("Mal Kabul", "Giriş Yap", Icons.download, Colors.greenAccent, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const StokIslemPage(islemTuru: 'giris'))).then((_) => _verileriGetir())),
                    _menuBtn("Sevkiyat (Hızlı)", "Manuel Çıkış", Icons.upload, Colors.orangeAccent, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const StokIslemPage(islemTuru: 'cikis'))).then((_) => _verileriGetir())),
                    _menuBtn("Sipariş & Sevkiyat", "Listeden Düş", Icons.local_shipping, Colors.pinkAccent, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const DepoSiparisTakipPage())).then((_) => _verileriGetir())),
                    _menuBtn("Geçmiş Stok", "Tarihli Kayıt", Icons.history, Colors.tealAccent, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const GecmisStokPage()))),
                    _menuBtn("Mesajlar", "${mesajlar.length} Okunmamış", Icons.message, Colors.blueAccent, () {
                      showDialog(
                        context: context, 
                        builder: (c) => StatefulBuilder(
                          builder: (context, setStateDialog) {
                            return AlertDialog(
                              backgroundColor: const Color(0xFF1E1E1E), 
                              title: const Text("Mesajlar", style: TextStyle(color: Colors.white)), 
                              content: SizedBox(
                                height: 300, 
                                width: 300, 
                                child: mesajlar.isEmpty 
                                  ? const Center(child: Text("Mesaj yok.", style: TextStyle(color: Colors.grey))) 
                                  : ListView.builder(
                                      itemCount: mesajlar.length, 
                                      itemBuilder: (c,i) {
                                        final m = mesajlar[i];
                                        return Card(
                                          color: Colors.white10,
                                          child: ListTile(
                                            title: Text(m['mesaj'], style: const TextStyle(color: Colors.white)), 
                                            subtitle: Text(m['gonderen'], style: const TextStyle(color: Colors.grey)),
                                            trailing: IconButton(
                                              icon: const Icon(Icons.delete, color: Colors.red),
                                              onPressed: () async {
                                                await DbHelper.instance.deleteMesaj(m['id']);
                                                final yeni = await DbHelper.instance.getMesajlar();
                                                setStateDialog(() => mesajlar = yeni); 
                                                _verileriGetir(); 
                                              },
                                            ),
                                          ),
                                        );
                                      }
                                    )
                              )
                            );
                          }
                        )
                      );
                    }),
                    
                    _menuBtn("Planlayıcı", "Takvimi Aç", Icons.calendar_month, Colors.purpleAccent, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const OrtakPlanlayiciPage()))),
                  ],
                ),
              ),

              const SizedBox(height: 10),
              const Text("Hızlı Stok Bakış", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Expanded(
                flex: 2, 
                child: urunlerListesi.isEmpty 
                  ? const Center(child: Text("Veri yok.", style: TextStyle(color: Colors.grey))) 
                  : ListView.builder(
                      itemCount: urunlerListesi.length, 
                      itemBuilder: (c, i) {
                        final u = urunlerListesi[i];
                        return Card(
                          color: const Color(0xFF1E1E1E), 
                          child: ListTile(
                            leading: Icon(Icons.circle, size: 10, color: (int.tryParse(u['miktar'].toString())??0)>0 ? Colors.cyanAccent : Colors.red), 
                            title: Text(u['urunAdi'], style: const TextStyle(color: Colors.white)), 
                            subtitle: Text("Barkod: ${u['barkod'] ?? 'YOK'}", style: const TextStyle(color: Colors.grey, fontSize: 10)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("${u['miktar']}", style: const TextStyle(color: Colors.white)),
                                IconButton(icon: const Icon(Icons.edit, color: Colors.orangeAccent), onPressed: () => _elleDuzenle(u))
                              ],
                            )
                          )
                        );
                      }
                    )
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuBtn(String t, String s, IconData i, Color c, VoidCallback f) {
    return InkWell(
      onTap: f,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Icon(i, color: c, size: 28), const Spacer(), Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(s, style: TextStyle(color: Colors.grey.shade600, fontSize: 11))]),
      ),
    );
  }
}