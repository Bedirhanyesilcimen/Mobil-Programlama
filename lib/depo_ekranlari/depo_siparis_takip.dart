import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';

class DepoSiparisTakipPage extends StatefulWidget {
  const DepoSiparisTakipPage({super.key});

  @override
  State<DepoSiparisTakipPage> createState() => _DepoSiparisTakipPageState();
}

class _DepoSiparisTakipPageState extends State<DepoSiparisTakipPage> {
  List<Map<String, dynamic>> siparisler = [];

  @override
  void initState() {
    super.initState();
    _siparisleriGetir();
  }

  void _siparisleriGetir() async {
    final data = await DbHelper.instance.getSiparisler();
    setState(() {
      siparisler = data;
    });
  }

  void _sil(int id) async {
    await DbHelper.instance.deleteSiparis(id);
    _siparisleriGetir();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sipariş silindi."), backgroundColor: Colors.red));
  }

  void _tamamlananlariTemizle() async {
    await DbHelper.instance.clearCompletedSiparisler();
    _siparisleriGetir();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tamamlananlar temizlendi."), backgroundColor: Colors.green));
  }

  void _sevkiyatYap(Map<String, dynamic> siparis) {
    TextEditingController miktarController = TextEditingController();
    int kalan = (int.tryParse(siparis['hedef'].toString()) ?? 0) - (int.tryParse(siparis['gonderilen'].toString()) ?? 0);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("${siparis['urunAdi']} Sevkiyatı", style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Kalan Hedef: $kalan", style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
            TextField(
              controller: miktarController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Gönderilecek Miktar",
                labelStyle: TextStyle(color: Colors.orangeAccent),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.orangeAccent)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              int gonderilecek = int.tryParse(miktarController.text) ?? 0;
              if (gonderilecek > 0) {
                await DbHelper.instance.sevkiyatYap(
                  siparis['id'], 
                  siparis['urunId'], 
                  gonderilecek, 
                  int.tryParse(siparis['gonderilen'].toString()) ?? 0, 
                  int.tryParse(siparis['hedef'].toString()) ?? 0
                );
                Navigator.pop(context);
                _siparisleriGetir();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sevkiyat kaydedildi."), backgroundColor: Colors.green));
              }
            }, 
            child: const Text("GÖNDER", style: TextStyle(color: Colors.white))
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Sipariş & Sevkiyat"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services, color: Colors.orangeAccent),
            onPressed: _tamamlananlariTemizle,
            tooltip: "Tamamlananları Sil",
          )
        ],
      ),
      body: siparisler.isEmpty
          ? const Center(child: Text("Bekleyen sipariş yok.", style: TextStyle(color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: siparisler.length,
              itemBuilder: (context, index) {
                final s = siparisler[index];
                bool tamamlandi = s['durum'] == 'Tamamlandı';
                
                return Card(
                  color: const Color(0xFF1E1E1E),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: tamamlandi ? Colors.green.withOpacity(0.5) : Colors.red.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: ListTile(
                    leading: Icon(tamamlandi ? Icons.check_circle : Icons.local_shipping, color: tamamlandi ? Colors.green : Colors.orange, size: 30),
                    title: Text("${s['urunAdi']} (${s['hedef']} Adet)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Müşteri: ${s['musteri']}", style: const TextStyle(color: Colors.grey)),
                        Text("Durum: ${s['gonderilen']} / ${s['hedef']} Gönderildi", style: TextStyle(color: tamamlandi ? Colors.greenAccent : Colors.orangeAccent)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _sil(s['id']),
                    ),
                    onTap: () {
                      if (!tamamlandi) _sevkiyatYap(s);
                    },
                  ),
                );
              },
            ),
    );
  }
}