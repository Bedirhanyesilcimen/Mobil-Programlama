import 'package:flutter/material.dart';
import '../db_helper.dart';

class DepoGorevler extends StatefulWidget {
  const DepoGorevler({super.key});

  @override
  State<DepoGorevler> createState() => _DepoGorevlerState();
}

class _DepoGorevlerState extends State<DepoGorevler> {
  final DbHelper _db = DbHelper();
  List<Map<String, dynamic>> _gorevler = [];
  final TextEditingController _gorevController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _gorevleriGetir();
  }

  void _gorevleriGetir() async {
    final db = await _db.database;
    final res = await db.query('gorevler', orderBy: 'id DESC');
    setState(() => _gorevler = res);
  }

  void _gorevEkle() async {
    if (_gorevController.text.isEmpty) return;
    final db = await _db.database;
    await db.insert('gorevler', {'icerik': _gorevController.text, 'yapildiMi': 0});
    _gorevController.clear();
    Navigator.pop(context);
    _gorevleriGetir();
  }

  void _gorevDurumDegistir(int id, int suankiDurum) async {
    final db = await _db.database;
    await db.update('gorevler', {'yapildiMi': suankiDurum == 0 ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
    _gorevleriGetir();
  }

  void _gorevSil(int id) async {
    final db = await _db.database;
    await db.delete('gorevler', where: 'id = ?', whereArgs: [id]);
    _gorevleriGetir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Görev Listesi & Notlar"),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        onPressed: () {
          showDialog(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text("Yeni Görev"),
              content: TextField(
                controller: _gorevController,
                decoration: const InputDecoration(hintText: "Örn: A rafını düzenle"),
              ),
              actions: [
                ElevatedButton(onPressed: _gorevEkle, child: const Text("EKLE"))
              ],
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _gorevler.isEmpty
          ? const Center(child: Text("Yapılacak görev yok. Tadını çıkar!"))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _gorevler.length,
              itemBuilder: (context, index) {
                final gorev = _gorevler[index];
                bool yapildi = gorev['yapildiMi'] == 1;

                return Card(
                  color: yapildi ? Colors.purple[50] : Colors.white,
                  child: ListTile(
                    leading: Checkbox(
                      value: yapildi,
                      activeColor: Colors.purple,
                      onChanged: (val) => _gorevDurumDegistir(gorev['id'], gorev['yapildiMi']),
                    ),
                    title: Text(
                      gorev['icerik'],
                      style: TextStyle(
                        decoration: yapildi ? TextDecoration.lineThrough : null,
                        color: yapildi ? Colors.grey : Colors.black,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _gorevSil(gorev['id']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}