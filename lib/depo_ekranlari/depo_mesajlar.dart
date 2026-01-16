import 'package:flutter/material.dart';
import '../db_helper.dart';

class DepoMesajlar extends StatefulWidget {
  const DepoMesajlar({super.key});

  @override
  State<DepoMesajlar> createState() => _DepoMesajlarState();
}

class _DepoMesajlarState extends State<DepoMesajlar> {
  final DbHelper _db = DbHelper();
  List<Map<String, dynamic>> _mesajlar = [];

  @override
  void initState() {
    super.initState();
    _mesajlariGetir();
  }

  void _mesajlariGetir() async {
    final db = await _db.database;
    final res = await db.query('mesajlar', orderBy: 'id DESC');
    setState(() => _mesajlar = res);
  }
  void _testMesajEkle() async {
    final db = await _db.database;
    await db.insert('mesajlar', {
      'mesaj': 'Acil 50 Koli 2G S3 lazım, hazırlayıp çıkış yapar mısın?',
      'gonderen': 'Pazarlama (Ayşe)',
      'tarih': DateTime.now().toString().substring(0, 16),
      'tamamlandiMi': 0
    });
    _mesajlariGetir();
  }

  void _durumDegistir(int id, int suankiDurum) async {
    final db = await _db.database;
    await db.update('mesajlar', {'tamamlandiMi': suankiDurum == 0 ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
    _mesajlariGetir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gelen İstekler"),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _testMesajEkle) 
        ],
      ),
      body: _mesajlar.isEmpty
          ? const Center(child: Text("Gelen mesaj/istek yok."))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _mesajlar.length,
              itemBuilder: (context, index) {
                final msg = _mesajlar[index];
                bool tamamlandi = msg['tamamlandiMi'] == 1;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: tamamlandi ? Colors.green : Colors.red, width: 1),
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(msg['gonderen'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                            Text(msg['tarih'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const Divider(),
                        Text(
                          msg['mesaj'],
                          style: TextStyle(
                            fontSize: 16,
                            decoration: tamamlandi ? TextDecoration.lineThrough : null,
                            color: tamamlandi ? Colors.grey : Colors.black87
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            tamamlandi 
                              ? const Text("TAMAMLANDI", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
                              : const Text("BEKLİYOR", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 10),
                            Checkbox(
                              value: tamamlandi,
                              activeColor: Colors.green,
                              onChanged: (val) => _durumDegistir(msg['id'], msg['tamamlandiMi']),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}