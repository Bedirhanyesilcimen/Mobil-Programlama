import 'dart:io';
import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' hide Border; 

class StokListesiPage extends StatefulWidget {
  const StokListesiPage({super.key});

  @override
  State<StokListesiPage> createState() => _StokListesiPageState();
}

class _StokListesiPageState extends State<StokListesiPage> {
  List<Map<String, dynamic>> tumUrunler = []; 
  bool isLoading = false;
  bool sifirlariGizle = false; 

  @override
  void initState() {
    super.initState();
    _getir();
  }

  void _getir() async {
    final data = await DbHelper.instance.getStoklar();
    setState(() {
      tumUrunler = data;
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
              _getir();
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

  // --- EXCEL YÜKLEME ---
  void _excelYukle() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        setState(() => isLoading = true);
        var bytes = File(result.files.single.path!).readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);
        final table = excel.tables[excel.tables.keys.first];
        int eklenenSayisi = 0;

        for (var row in table!.rows) {
          if (row.isEmpty) continue;
          String ad = row[0]?.value.toString().trim() ?? "";
          int miktar = int.tryParse(row.length > 1 ? row[1]?.value.toString() ?? "0" : "0") ?? 0;
          String barkod = row.length > 2 ? row[2]?.value.toString().trim() ?? "" : "";

          if (ad.isNotEmpty && ad.toLowerCase() != "ürün adı") {
            await DbHelper.instance.insertStok(ad, miktar, barkod: barkod);
            eklenenSayisi++;
          }
        }
        setState(() => isLoading = false);
        _getir();
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ $eklenenSayisi ürün eklendi"), backgroundColor: Colors.green));
        }
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _temizle() async {
    await DbHelper.instance.clearStoklar();
    _getir();
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> goruntulenenListe = sifirlariGizle 
        ? tumUrunler.where((u) => (int.tryParse(u['miktar'].toString()) ?? 0) > 0).toList()
        : tumUrunler;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text("Stok (${goruntulenenListe.length})"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: "Sıfır Stokları Gizle/Göster",
            icon: Icon(
              sifirlariGizle ? Icons.visibility_off : Icons.visibility, 
              color: sifirlariGizle ? Colors.grey : Colors.orangeAccent,
            ),
            onPressed: () {
              setState(() {
                sifirlariGizle = !sifirlariGizle;
              });
            },
          ),
          IconButton(icon: const Icon(Icons.delete_forever, color: Colors.red), onPressed: _temizle),
          IconButton(icon: const Icon(Icons.upload_file, color: Colors.greenAccent), onPressed: _excelYukle)
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tumUrunler.isEmpty
              ? const Center(child: Text("Liste Boş. Excel Yükleyin.", style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: goruntulenenListe.length,
                  itemBuilder: (context, index) {
                    final urun = goruntulenenListe[index];
                    return Card(
                      color: const Color(0xFF1E1E1E),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.inventory_2, color: Colors.white),
                        title: Text(
                          urun['urunAdi'] ?? "",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Barkod: ${urun['barkod'] == null || urun['barkod'].toString().isEmpty ? 'YOK' : urun['barkod']}",
                          style: TextStyle(
                            color: (urun['barkod'] == null || urun['barkod'].toString().isEmpty) ? Colors.redAccent : Colors.cyanAccent, 
                            fontSize: 13
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "${urun['miktar']}",
                              style: const TextStyle(color: Colors.greenAccent, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 15),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orangeAccent),
                              onPressed: () => _elleDuzenle(urun),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}