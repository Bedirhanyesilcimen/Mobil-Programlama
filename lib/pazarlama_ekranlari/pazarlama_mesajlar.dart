import 'package:flutter/material.dart';
import '../db_helper.dart';

class PazarlamaMesajlar extends StatefulWidget {
  const PazarlamaMesajlar({super.key});

  @override
  State<PazarlamaMesajlar> createState() => _PazarlamaMesajlarState();
}

class _PazarlamaMesajlarState extends State<PazarlamaMesajlar> {
  final DbHelper _db = DbHelper();
  List<Map<String, dynamic>> _gonderilenler = [];
  final TextEditingController _mesajController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mesajlariGetir();
  }

  void _mesajlariGetir() async {
    final db = await _db.database;
    final res = await db.query('mesajlar', orderBy: 'id DESC');
    setState(() => _gonderilenler = res);
  }
  void _mesajGonder() async {
    if (_mesajController.text.isEmpty) return;
    
    final db = await _db.database;
    await db.insert('mesajlar', {
      'mesaj': _mesajController.text,
      'gonderen': 'Pazarlama',
      'tarih': DateTime.now().toString().substring(0, 16),
      'tamamlandiMi': 0
    });
    
    _mesajController.clear();
    Navigator.pop(context);
    _mesajlariGetir();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mesaj Depoya İletildi.")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Depoya İletişim"), backgroundColor: Colors.redAccent),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text("Depoya İstek Gönder"),
              content: TextField(
                controller: _mesajController,
                maxLines: 3,
                decoration: const InputDecoration(hintText: "Örn: 20 Koli 2G S3 ne zaman hazır olur?", border: OutlineInputBorder()),
              ),
              actions: [
                ElevatedButton(onPressed: _mesajGonder, child: const Text("GÖNDER"))
              ],
            )
          );
        },
        label: const Text("Mesaj Yaz"),
        icon: const Icon(Icons.send),
        backgroundColor: Colors.redAccent,
      ),
      body: _gonderilenler.isEmpty 
        ? const Center(child: Text("Henüz mesaj gönderilmedi."))
        : ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: _gonderilenler.length,
            itemBuilder: (c, i) {
              final msg = _gonderilenler[i];
              bool tamamlandi = msg['tamamlandiMi'] == 1;
              return Card(
                color: tamamlandi ? Colors.green[50] : Colors.white,
                child: ListTile(
                  title: Text(msg['mesaj']),
                  subtitle: Text("Tarih: ${msg['tarih']}"),
                  trailing: Chip(
                    label: Text(tamamlandi ? "Tamamlandı" : "Bekliyor"),
                    backgroundColor: tamamlandi ? Colors.green : Colors.orange,
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
          ),
    );
  }
}