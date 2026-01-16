import 'package:flutter/material.dart';
import 'db_helper.dart'; // Veritabanına bağlanmak için

class GecmisSayfasi extends StatefulWidget {
  const GecmisSayfasi({super.key});

  @override
  State<GecmisSayfasi> createState() => _GecmisSayfasiState();
}

class _GecmisSayfasiState extends State<GecmisSayfasi> {
  final DbHelper _db = DbHelper();
  List<Map<String, dynamic>> _kayitlar = [];

  @override
  void initState() {
    super.initState();
    _gecmisiGetir();
  }

  // Veritabanından geçmişi çek
  void _gecmisiGetir() async {
    final db = await _db.database;
    // En son yapılan işlem en üstte görünsün diye 'DESC' (Azalan) sıralama
    final sonuc = await db.query('gecmis', orderBy: 'id DESC');
    setState(() {
      _kayitlar = sonuc;
    });
  }

  // Tüm geçmişi temizle
  void _gecmisiTemizle() async {
    final db = await _db.database;
    await db.delete('gecmis');
    _gecmisiGetir();
    
    // Asenkron işlem sonrası context kontrolü (Mavi uyarıyı önlemek için)
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("İşlem geçmişi temizlendi."))
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İşlem Geçmişi"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: "Geçmişi Temizle",
            onPressed: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text("Temizle?"),
                  content: const Text("Tüm işlem kayıtları silinecek."),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c), child: const Text("İptal")),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(c);
                        _gecmisiTemizle();
                      }, 
                      child: const Text("SİL", style: TextStyle(color: Colors.red))
                    ),
                  ],
                )
              );
            },
          )
        ],
      ),
      body: _kayitlar.isEmpty
          ? const Center(child: Text("Henüz bir işlem kaydı yok."))
          : ListView.builder(
              itemCount: _kayitlar.length,
              itemBuilder: (context, index) {
                final kayit = _kayitlar[index];
                String islemMetni = kayit['islem'] ?? "";
                String tarih = kayit['tarih'] ?? "";

                // Renklendirme Mantığı:
                // İçinde "Satış", "sevk" veya "çıkış" geçiyorsa Kırmızı/Turuncu ikon
                // Değilse (Giriş vb.) Yeşil ikon
                bool cikisIslemi = islemMetni.toLowerCase().contains('satış') || 
                                   islemMetni.toLowerCase().contains('sevk') ||
                                   islemMetni.toLowerCase().contains('çıkış');

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cikisIslemi ? Colors.orange[100] : Colors.green[100],
                      child: Icon(
                        // HATA BURADAYDI, DÜZELTİLDİ:
                        // Eskiden Colors.local_shipping yazıyordu, Icons.local_shipping yaptık.
                        cikisIslemi ? Icons.local_shipping : Icons.add_circle,
                        color: cikisIslemi ? Colors.deepOrange : Colors.green,
                      ),
                    ),
                    title: Text(islemMetni, style: const TextStyle(fontSize: 14)),
                    subtitle: Text(tarih, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ),
                );
              },
            ),
    );
  }
}