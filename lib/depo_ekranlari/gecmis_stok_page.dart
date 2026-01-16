import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class GecmisStokPage extends StatefulWidget {
  const GecmisStokPage({super.key});

  @override
  State<GecmisStokPage> createState() => _GecmisStokPageState();
}

class _GecmisStokPageState extends State<GecmisStokPage> {
  DateTime _selectedDay = DateTime.now();
  List<Map<String, dynamic>> _oGunkuStoklar = [];
  bool isLoading = false;

  @override
  void initState() { super.initState(); _stokHesapla(_selectedDay); }

  void _stokHesapla(DateTime tarih) async {
    setState(() => isLoading = true);

    DateTime gunSonu = DateTime(tarih.year, tarih.month, tarih.day, 23, 59, 59);
    
    final urunler = await DbHelper.instance.queryAllRows();
    List<Map<String, dynamic>> hesaplananListe = [];

    for (var urun in urunler) {
      int urunId = int.parse(urun['id'].toString());
      int stokSayisi = await DbHelper.instance.getStokAtDate(urunId, gunSonu);
      if (stokSayisi > 0) {
        hesaplananListe.add({
          'ad': urun['ad'],
          'stok': stokSayisi
        });
      }
    }

    setState(() {
      _oGunkuStoklar = hesaplananListe;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(title: const Text("Geçmiş Stok Durumu"), backgroundColor: Colors.transparent, foregroundColor: Colors.white),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            color: const Color(0xFF1E1E1E),
            child: TableCalendar(
              firstDay: DateTime.utc(2023), lastDay: DateTime.utc(2030),
              focusedDay: _selectedDay,
              currentDay: _selectedDay,
              calendarFormat: CalendarFormat.week, 
              headerStyle: const HeaderStyle(formatButtonVisible: false, titleTextStyle: TextStyle(color: Colors.white), leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white), rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white)),
              calendarStyle: const CalendarStyle(defaultTextStyle: TextStyle(color: Colors.white), weekendTextStyle: TextStyle(color: Colors.redAccent), selectedDecoration: BoxDecoration(color: Colors.cyanAccent, shape: BoxShape.circle), selectedTextStyle: TextStyle(color: Colors.black)),
              onDaySelected: (sel, foc) {
                setState(() => _selectedDay = sel);
                _stokHesapla(sel);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text("Seçilen Tarih: ${DateFormat('dd MMMM yyyy', 'tr_TR').format(_selectedDay)}", style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator()) 
              : _oGunkuStoklar.isEmpty 
                  ? const Center(child: Text("O tarihte kayıtlı stok hareketi yok.", style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: _oGunkuStoklar.length,
                      itemBuilder: (c, i) {
                        return Card(
                          color: const Color(0xFF1E1E1E),
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: ListTile(
                            leading: const Icon(Icons.history, color: Colors.grey),
                            title: Text(_oGunkuStoklar[i]['ad'], style: const TextStyle(color: Colors.white)),
                            trailing: Text("${_oGunkuStoklar[i]['stok']} Koli", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                    ),
          )
        ],
      ),
    );
  }
}