import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart'; 

class DepoAnaEkran extends StatefulWidget {
  const DepoAnaEkran({Key? key}) : super(key: key);

  @override
  State<DepoAnaEkran> createState() => _DepoAnaEkranState();
}

class _DepoAnaEkranState extends State<DepoAnaEkran> {
  List<Map<String, dynamic>> urunListesi = [];
  bool isLoading = false; 

  @override
  void initState() {
    super.initState();
    _verileriGetir();
  }
  Future<void> _verileriGetir() async {
    final data = await DbHelper.instance.queryAllRows();
    setState(() {
      urunListesi = data;
    });
  }
  Future<void> exceldenYukle() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        allowMultiple: false,
      );

      if (result == null) return;

      setState(() { isLoading = true; }); 
      var bytes = result.files.single.bytes;
      if (bytes == null && result.files.single.path != null) {
        bytes = File(result.files.single.path!).readAsBytesSync();
      }

      var excel = Excel.decodeBytes(bytes!);
      var table = excel['Sayfa1']; 
      if (table.rows.isEmpty) {
        table = excel.tables.values.first;
      }

      int eklenen = 0;

      for (var row in table.rows) {
       if (row.isEmpty || row.length < 2) continue;

        var colAd = row[0]?.value;  
        var colStok = row[1]?.value; 

        if (colAd == null || colStok == null) continue;

        String urunAdi = colAd.toString().trim();
        
        if (urunAdi.toLowerCase().contains('ürün adı') || urunAdi.isEmpty) continue;

        int stok = int.tryParse(colStok.toString()) ?? 0;

        String otomatikId = "OTO-${DateTime.now().millisecondsSinceEpoch}-$eklenen";

        await DbHelper.instance.insert({
          'id': otomatikId,
          'ad': urunAdi,
          'stok': stok,
        });

        eklenen++;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ $eklenen adet ürün başarıyla yüklendi!")),
      );

      _verileriGetir(); 

    } catch (e) {
      print("Excel Hatası: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() { isLoading = false; });
    }
  }

  Future<void> listeyiTemizle() async {
    await DbHelper.instance.clearTable();
    _verileriGetir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Depo Stok Yönetimi"),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: listeyiTemizle, 
            tooltip: "Tüm Listeyi Sil",
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blue.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Toplam Ürün", style: TextStyle(fontSize: 16, color: Colors.grey)),
                    Text("${urunListesi.length}", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: isLoading ? null : exceldenYukle,
                  icon: isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                    : const Icon(Icons.upload_file),
                  label: const Text("Excel Yükle"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: urunListesi.isEmpty
                ? const Center(child: Text("Henüz ürün yok.\nExcel'den yüklemek için butona bas.", textAlign: TextAlign.center))
                : ListView.builder(
                    itemCount: urunListesi.length,
                    itemBuilder: (context, index) {
                      final urun = urunListesi[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text("${index + 1}"),
                          ),
                          title: Text(urun['ad'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Kod: ${urun['id']}"),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "${urun['stok']} Adet",
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange),
                            ),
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