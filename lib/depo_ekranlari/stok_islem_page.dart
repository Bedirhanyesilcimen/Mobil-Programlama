import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';

class StokIslemPage extends StatefulWidget {
  final String islemTuru;
  const StokIslemPage({super.key, required this.islemTuru});
  @override
  State<StokIslemPage> createState() => _StokIslemPageState();
}

class _StokIslemPageState extends State<StokIslemPage> {
  bool isScanning = true;
  List<Map<String, dynamic>> tumUrunler = [];
  List<Map<String, dynamic>> filtrelenmisUrunler = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() { super.initState(); _urunleriGetir(); }

  void _urunleriGetir() async {
    await DbHelper.instance.cleanNullData();
    final data = await DbHelper.instance.queryAllRows();
    List<Map<String, dynamic>> islenenData;

    if (widget.islemTuru == 'cikis') {
      islenenData = data.where((u) => (int.tryParse(u['miktar'].toString()) ?? 0) > 0).toList();
    } else {
      islenenData = data;
    }

    setState(() {
      tumUrunler = islenenData;
      filtrelenmisUrunler = islenenData;
    });
  }

  void _filtrele(String kelime) {
    setState(() {
      filtrelenmisUrunler = tumUrunler.where((urun) => 
        urun['ad'].toString().toLowerCase().contains(kelime.toLowerCase()) || 
        (urun['barkod'] ?? '').toString().contains(kelime)
      ).toList();
    });
  }

  void _manuelIslemPenceresi(int id, String urunAdi, int mevcutStok) {
    TextEditingController adetCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("$urunAdi", style: const TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text("Stok: $mevcutStok", style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          TextField(controller: adetCtrl, keyboardType: TextInputType.number, autofocus: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Miktar", filled: true, fillColor: Colors.black26))
        ]),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: widget.islemTuru == 'giris' ? Colors.green : Colors.orange),
            onPressed: () async {
              int girilen = int.tryParse(adetCtrl.text) ?? 0;
              if (girilen <= 0) return;
              int yeni = widget.islemTuru == 'giris' ? mevcutStok + girilen : mevcutStok - girilen;
              if (widget.islemTuru == 'cikis' && mevcutStok < girilen) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Stok Yetersiz!"))); return; }
              
              await DbHelper.instance.stokGuncelleVeLogla(urunId: id, yeniMiktar: yeni, cikisMi: widget.islemTuru == 'cikis', degisimMiktari: girilen);
              Navigator.pop(ctx); _urunleriGetir(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("İşlem Başarılı!")));
            },
            child: const Text("ONAYLA", style: TextStyle(color: Colors.black))
          )
        ],
      ),
    );
  }

  void _qrIleIslemYap(String okunanKod) async {
    setState(() => isScanning = false);
    final bulunan = tumUrunler.where((u) {
      String dbBarkod = (u['barkod'] ?? '').toString().trim();
      String dbAd = u['ad'].toString().trim();
      return dbBarkod == okunanKod.trim() || dbAd == okunanKod.trim();
    });

    if (bulunan.isEmpty) { 
      showDialog(context: context, builder: (c) => AlertDialog(backgroundColor: const Color(0xFF1E1E1E), title: const Text("Bulunamadı", style: TextStyle(color: Colors.red)), content: Text("Bu barkod kayıtlı değil:\n$okunanKod", style: const TextStyle(color: Colors.white)), actions: [TextButton(onPressed: (){Navigator.pop(c); setState(()=>isScanning=true);}, child: const Text("Tamam"))]));
    } else {
      var urun = bulunan.first;
      _manuelIslemPenceresi(int.parse(urun['id'].toString()), urun['ad'], int.parse(urun['stok'].toString()));
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => isScanning = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool giris = widget.islemTuru == 'giris';
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(title: Text(giris ? "Hızlı Giriş" : "Hızlı Sevkiyat"), backgroundColor: Colors.transparent, foregroundColor: Colors.white),
      body: Column(children: [
        Expanded(flex: 3, child: Container(margin: const EdgeInsets.all(16), decoration: BoxDecoration(border: Border.all(color: giris?Colors.green:Colors.orange), borderRadius: BorderRadius.circular(20)), child: ClipRRect(borderRadius: BorderRadius.circular(18), child: isScanning ? MobileScanner(onDetect: (c) { if(c.barcodes.isNotEmpty && c.barcodes.first.rawValue!=null) _qrIleIslemYap(c.barcodes.first.rawValue!); }) : const Center(child: CircularProgressIndicator())))),
        Expanded(flex: 5, child: Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: Color(0xFF1E1E1E), borderRadius: BorderRadius.vertical(top: Radius.circular(30))), child: Column(children: [
          TextField(controller: searchController, onChanged: _filtrele, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: "Ürün veya Barkod Ara...", filled: true, fillColor: Colors.black26, prefixIcon: const Icon(Icons.search, color: Colors.grey), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
          const SizedBox(height: 10),
          Expanded(child: ListView.builder(itemCount: filtrelenmisUrunler.length, itemBuilder: (c, i) {
            final u = filtrelenmisUrunler[i];
            int s = int.tryParse(u['stok'].toString()) ?? 0;
            return Card(color: Colors.black12, child: ListTile(
              leading: Icon(Icons.qr_code, color: giris?Colors.green:Colors.orange), 
              title: Text(u['ad'], style: const TextStyle(color: Colors.white)), 
              subtitle: Text("Barkod: ${u['barkod'] ?? '-'} | Stok: $s", style: TextStyle(color: Colors.grey.shade400, fontSize: 12)), 
              onTap: () => _manuelIslemPenceresi(u['id'], u['ad'], s),
              trailing: Icon(giris?Icons.add_circle_outline:Icons.remove_circle_outline, color: giris?Colors.green:Colors.orange)
            ));
          }))
        ])))
      ]),
    );
  }
}