import 'dart:io';
import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' hide Border;

class PazarlamaFiyatlar extends StatefulWidget {
  const PazarlamaFiyatlar({super.key});

  @override
  State<PazarlamaFiyatlar> createState() => _PazarlamaFiyatlarState();
}

class _PazarlamaFiyatlarState extends State<PazarlamaFiyatlar> {
  List<Map<String, dynamic>> _fiyatlar = [];
  bool isLoading = false;

  @override
  void initState() { super.initState(); _fiyatlariGetir(); }

  void _fiyatlariGetir() async {
    final res = await DbHelper.instance.getFiyatlar();
    setState(() => _fiyatlar = res);
  }
  void _excelYukle() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['xlsx', 'xls']);
      if (result != null) {
        setState(() => isLoading = true);
        var bytes = File(result.files.single.path!).readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);
        final table = excel.tables[excel.tables.keys.first];
        
        int eklenen = 0;
        for (var row in table!.rows) {
          if (row.isEmpty) continue;
          String ad = row[0]?.value.toString().trim() ?? "";
          double fiyat = double.tryParse(row.length > 1 ? row[1]?.value.toString() ?? "0" : "0") ?? 0.0;
          
          if (ad.isNotEmpty && fiyat > 0) {
            await DbHelper.instance.insertFiyat(ad, fiyat);
            eklenen++;
          }
        }
        setState(() => isLoading = false);
        _fiyatlariGetir();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$eklenen fiyat eklendi."), backgroundColor: Colors.green));
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red));
    }
  }

  void _temizle() async {
    await DbHelper.instance.clearFiyatlar();
    _fiyatlariGetir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Fiyat Listesi"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.delete_forever, color: Colors.red), onPressed: _temizle),
          IconButton(icon: const Icon(Icons.upload_file, color: Colors.greenAccent), onPressed: _excelYukle),
        ],
      ),
      body: isLoading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _fiyatlar.length,
        itemBuilder: (c, i) {
          final item = _fiyatlar[i];
          return Card(
            color: const Color(0xFF1E1E1E),
            child: ListTile(
              leading: const Icon(Icons.sell, color: Colors.greenAccent),
              title: Text(item['urunAdi'], style: const TextStyle(color: Colors.white)),
              trailing: Text("${item['fiyat']} TL", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.greenAccent)),
            ),
          );
        },
      ),
    );
  }
}