import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import '../gecmis_sayfasi.dart'; 
import '../login_page.dart';

class PazarlamaAnaEkran extends StatefulWidget {
  const PazarlamaAnaEkran({super.key});

  @override
  State<PazarlamaAnaEkran> createState() => _PazarlamaAnaEkranState();
}

class _PazarlamaAnaEkranState extends State<PazarlamaAnaEkran> {
  final DbHelper _db = DbHelper();
  List<Map<String, dynamic>> _urunler = [];
  
  final TextEditingController _aramaController = TextEditingController();
  String _aramaKelimesi = "";

  @override
  void initState() {
    super.initState();
    _urunleriGetir();
  }

  void _urunleriGetir() async {
    final db = await _db.database;
    final sonuc = await db.query('stoklar', orderBy: 'urunAdi ASC');
    setState(() {
      _urunler = sonuc;
    });
  }

  void _satisYapDialog(Map<String, dynamic> urun) {
    TextEditingController musteriAdiController = TextEditingController();
    TextEditingController adetController = TextEditingController();
    
    int mevcutStok = urun['miktar'];
    String urunAdi = urun['urunAdi'];
    int urunId = urun['id'];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("$urunAdi Satışı"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8)
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Mevcut Stok:", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("$mevcutStok Koli", style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: musteriAdiController,
                  decoration: const InputDecoration(
                    labelText: "Müşteri / Firma Adı",
                    hintText: "Örn: ABC Lojistik",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business_center),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: adetController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Sipariş Adedi (Koli)",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.shopping_cart),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () {
                String musteri = musteriAdiController.text.trim();
                int? adet = int.tryParse(adetController.text);

                if (musteri.isEmpty || adet == null || adet <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bilgileri kontrol ediniz.")));
                  return;
                }
                if (adet > mevcutStok) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Yetersiz Stok!")));
                  return;
                }

                _veritabaniGuncelle(urunId, urunAdi, mevcutStok, adet, musteri);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
              child: const Text("SİPARİŞİ ONAYLA"),
            ),
          ],
        );
      },
    );
  }

  void _veritabaniGuncelle(int id, String ad, int eskiStok, int satilanAdet, String musteri) async {
    final db = await _db.database;
    int yeniStok = eskiStok - satilanAdet;

    await db.update('stoklar', {'miktar': yeniStok}, where: 'id = ?', whereArgs: [id]);
    await db.insert('gecmis', {
      'islem': 'SATIŞ: $musteri firmasına $satilanAdet koli $ad satıldı.',
      'tarih': DateTime.now().toString().substring(0, 16),
    });

    _urunleriGetir();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Satış kaydedildi."), backgroundColor: Colors.green),
    );
  }
  void _cikisYap() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Çıkış Yap"),
        content: const Text("Hesabınızdan çıkış yapmak istiyor musunuz?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("İptal")),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginPage()));
            },
            child: const Text("ÇIKIŞ", style: TextStyle(color: Colors.red)),
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> goruntulenenListe = _urunler.where((urun) {
      return urun['urunAdi'].toString().toLowerCase().contains(_aramaKelimesi.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pazarlama Paneli"),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const GecmisSayfasi())),
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _urunleriGetir),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Çıkış Yap",
            onPressed: _cikisYap,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _aramaController,
              onChanged: (val) => setState(() => _aramaKelimesi = val),
              decoration: InputDecoration(
                hintText: "Ürün Ara...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: goruntulenenListe.isEmpty 
              ? const Center(child: Text("Ürün bulunamadı."))
              : ListView.builder(
                  itemCount: goruntulenenListe.length,
                  padding: const EdgeInsets.all(10),
                  itemBuilder: (context, index) {
                    final urun = goruntulenenListe[index];
                    bool stokVar = urun['miktar'] > 0;
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: stokVar ? Colors.orange[100] : Colors.grey[200],
                          child: Icon(Icons.inventory_2, color: stokVar ? Colors.deepOrange : Colors.grey),
                        ),
                        title: Text(urun['urunAdi'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Stok: ${urun['miktar']} Koli", style: TextStyle(color: stokVar ? Colors.black87 : Colors.red)),
                        trailing: ElevatedButton(
                          onPressed: stokVar ? () => _satisYapDialog(urun) : null,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[700], foregroundColor: Colors.white),
                          child: const Text("SİPARİŞ"),
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}