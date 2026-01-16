import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';

class PazarlamaStok extends StatefulWidget {
  const PazarlamaStok({super.key});
  @override
  State<PazarlamaStok> createState() => _PazarlamaStokState();
}

class _PazarlamaStokState extends State<PazarlamaStok> {
  List<Map<String, dynamic>> _stoklar = [];
  String _arama = "";

  @override
  void initState() { super.initState(); _verileriCek(); }

  void _verileriCek() async {
    final data = await DbHelper.instance.queryAllRows();
    setState(() {
      _stoklar = data.where((u) => (int.tryParse(u['miktar'].toString()) ?? 0) > 0).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> liste = _stoklar.where((s) => s['urunAdi'].toString().toLowerCase().contains(_arama.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(title: const Text("Canlı Stok"), backgroundColor: Colors.transparent, foregroundColor: Colors.white),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(10), child: TextField(onChanged: (v)=>setState(()=>_arama=v), style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "Ürün Ara...", filled: true, fillColor: Color(0xFF1E1E1E), prefixIcon: Icon(Icons.search, color: Colors.cyanAccent), border: OutlineInputBorder()))),
        Expanded(child: ListView.builder(itemCount: liste.length, itemBuilder: (c, i) {
          final u = liste[i];
          return Card(color: const Color(0xFF1E1E1E), margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), child: ListTile(leading: const Icon(Icons.inventory_2, color: Colors.cyanAccent), title: Text(u['urunAdi'], style: const TextStyle(color: Colors.white)), trailing: Text("${u['miktar']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))));
        }))
      ]),
    );
  }
}