import 'package:flutter/material.dart';
import '../db_helper.dart';

class PazarlamaPlanlayici extends StatefulWidget {
  const PazarlamaPlanlayici({super.key});

  @override
  State<PazarlamaPlanlayici> createState() => _PazarlamaPlanlayiciState();
}

class _PazarlamaPlanlayiciState extends State<PazarlamaPlanlayici> {
  final DbHelper _db = DbHelper();
  List<Map<String, dynamic>> _gorevler = [];
  final TextEditingController _notController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notlariGetir();
  }

  void _notlariGetir() async {
    final db = await _db.database;
    final res = await db.query('gorevler', orderBy: 'id DESC');
    setState(() => _gorevler = res);
  }

  void _notEkle() async {
    if (_notController.text.isEmpty) return;
    final db = await _db.database;
    await db.insert('gorevler', {'icerik': _notController.text, 'yapildiMi': 0});
    _notController.clear();
    Navigator.pop(context);
    _notlariGetir();
  }

  void _notSil(int id) async {
    final db = await _db.database;
    await db.delete('gorevler', where: 'id = ?', whereArgs: [id]);
    _notlariGetir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Planlayıcı"), backgroundColor: Colors.purple),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        onPressed: () {
          showDialog(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text("Not Ekle"),
              content: TextField(controller: _notController, decoration: const InputDecoration(hintText: "Müşteri aranacak...")),
              actions: [ElevatedButton(onPressed: _notEkle, child: const Text("EKLE"))],
            )
          );
        },
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: _gorevler.length,
        itemBuilder: (c, i) {
          final gorev = _gorevler[i];
          return Card(
            child: ListTile(
              title: Text(gorev['icerik']),
              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _notSil(gorev['id'])),
            ),
          );
        },
      ),
    );
  }
}