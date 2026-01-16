import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';

class PazarlamaSiparisler extends StatefulWidget {
  const PazarlamaSiparisler({super.key});
  @override
  State<PazarlamaSiparisler> createState() => _PazarlamaSiparislerState();
}

class _PazarlamaSiparislerState extends State<PazarlamaSiparisler> {
  List<Map<String, dynamic>> _urunler = [];
  List<Map<String, dynamic>> _siparisGecmisi = [];
  
  Map<String, dynamic>? _secilenUrun;
  
  final TextEditingController _musteriController = TextEditingController();
  final TextEditingController _adetController = TextEditingController();

  @override
  void initState() { super.initState(); _verileriGetir(); }

  void _verileriGetir() async {
    await DbHelper.instance.cleanNullData(); 
    final data = await DbHelper.instance.queryAllRows();
    final siparisler = await DbHelper.instance.getSiparisler();
    setState(() {
      _urunler = data;
      _siparisGecmisi = siparisler;
    });
  }
  void _urunSecmeDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        List<Map<String, dynamic>> filtreli = _urunler;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              title: const Text("Ürün Ara", style: TextStyle(color: Colors.white)),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Column(
                  children: [
                    TextField(
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Ürün adı yazın...",
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        filled: true, fillColor: Colors.black26
                      ),
                      onChanged: (val) {
                        setDialogState(() {
                          filtreli = _urunler.where((u) => u['ad'].toString().toLowerCase().contains(val.toLowerCase())).toList();
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtreli.length,
                        itemBuilder: (c, i) {
                          final u = filtreli[i];
                          return ListTile(
                            title: Text(u['ad'], style: const TextStyle(color: Colors.white)),
                            subtitle: Text("Stok: ${u['stok']}", style: const TextStyle(color: Colors.grey)),
                            onTap: () {
                              setState(() => _secilenUrun = u);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      }
    );
  }

  void _siparisKaydet() async {
    if (_secilenUrun == null || _musteriController.text.isEmpty || _adetController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Eksik bilgi!"), backgroundColor: Colors.red));
      return;
    }
    int siparisAdedi = int.tryParse(_adetController.text) ?? 0;
    
    await DbHelper.instance.siparisOlustur(_musteriController.text, _secilenUrun!['id'], _secilenUrun!['ad'], siparisAdedi);
    
    _musteriController.clear();
    _adetController.clear();
    setState(() => _secilenUrun = null);
    _verileriGetir();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Sipariş Kaydedildi!"), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(title: const Text("Sipariş Yönetimi"), backgroundColor: Colors.transparent, foregroundColor: Colors.white),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                InkWell(
                  onTap: _urunSecmeDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                    decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white24)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_secilenUrun == null ? "Ürün Seçmek İçin Tıkla..." : _secilenUrun!['ad'], style: TextStyle(color: _secilenUrun == null ? Colors.grey : Colors.white, fontSize: 16)),
                        const Icon(Icons.arrow_drop_down, color: Colors.white)
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: _adetController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Adet", filled: true, fillColor: Color(0xFF1E1E1E)))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: _musteriController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Müşteri", filled: true, fillColor: Color(0xFF1E1E1E)))),
                ]),
                const SizedBox(height: 15),
                SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _siparisKaydet, icon: const Icon(Icons.add_shopping_cart), label: const Text("SİPARİŞ OLUŞTUR"), style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent, foregroundColor: Colors.black)))
              ],
            ),
          ),
          const Divider(color: Colors.white24),
          Expanded(child: ListView.builder(itemCount: _siparisGecmisi.length, itemBuilder: (context, index) {
            final s = _siparisGecmisi[index];
            bool bitti = s['durum'].toString().contains("Tamamlandı");
            return Card(color: const Color(0xFF1E1E1E), margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: ListTile(
              leading: Icon(bitti ? Icons.check_circle : Icons.hourglass_bottom, color: bitti ? Colors.green : Colors.orange),
              title: Text("${s['urunAdi']} (${s['hedef']} Adet)", style: const TextStyle(color: Colors.white)),
              subtitle: Text("${s['musteri']} - ${s['durum']}", style: TextStyle(color: Colors.grey.shade400)),
              trailing: Text("${s['gonderilen']} / ${s['hedef']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ));
          }))
        ],
      ),
    );
  }
}