import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';

class OrtakPlanlayiciPage extends StatefulWidget {
  const OrtakPlanlayiciPage({super.key});

  @override
  State<OrtakPlanlayiciPage> createState() => _OrtakPlanlayiciPageState();
}

class _OrtakPlanlayiciPageState extends State<OrtakPlanlayiciPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  
  // Seçilen güne ait görevler
  List<Map<String, dynamic>> _gunlukGorevler = [];
  
  // Takvimde nokta koymak için tüm görevler
  Map<DateTime, List> _tumGorevler = {}; 

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _tumVerileriYukle(); // Takvimdeki noktaları yükle
    _gunlukGorevGetir(_selectedDay!); // Seçili günün işlerini yükle
  }

  // Veritabanından tüm işleri çekip tarihlerine göre gruplar (Nokta işareti için)
  void _tumVerileriYukle() async {
    final veriler = await DbHelper.instance.getAllPlanlar();
    Map<DateTime, List> gruplanmis = {};
    
    for (var veri in veriler) {
      if (veri['tarih'] != null) {
        DateTime tarih = DateTime.parse(veri['tarih']);
        // Saati sıfırlayıp sadece gün olarak alıyoruz
        DateTime gun = DateTime.utc(tarih.year, tarih.month, tarih.day);
        
        if (gruplanmis[gun] == null) {
          gruplanmis[gun] = [];
        }
        gruplanmis[gun]!.add(veri);
      }
    }
    setState(() {
      _tumGorevler = gruplanmis;
    });
  }

  // Sadece seçilen güne ait verileri getir
  void _gunlukGorevGetir(DateTime tarih) async {
    String formatliTarih = DateFormat('yyyy-MM-dd').format(tarih);
    final data = await DbHelper.instance.getPlanlarByDate(formatliTarih);
    setState(() {
      _gunlukGorevler = data;
    });
  }

  // Yeni Görev Ekleme Penceresi
  void _gorevEkle() {
    TextEditingController ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Yeni Görev Ekle", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tarih: ${DateFormat('dd MMMM yyyy', 'tr_TR').format(_selectedDay!)}",
              style: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Örn: Müşteri aranacak...",
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyanAccent,
              foregroundColor: Colors.black,
            ),
            onPressed: () async {
              if (ctrl.text.isNotEmpty) {
                // Seçili güne kaydet
                String kayitTarihi = DateFormat('yyyy-MM-dd').format(_selectedDay!);
                await DbHelper.instance.addPlan(ctrl.text, kayitTarihi);
                
                Navigator.pop(c);
                _gunlukGorevGetir(_selectedDay!); // Listeyi yenile
                _tumVerileriYukle(); // Noktaları yenile
              }
            },
            child: const Text("KAYDET"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Ajanda & Planlayıcı"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _gorevEkle,
        label: const Text("Görev Ekle"),
        icon: const Icon(Icons.add_task),
        backgroundColor: Colors.cyanAccent,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // --- 1. TAKVİM KARTI ---
          Card(
            margin: const EdgeInsets.all(12),
            color: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              locale: 'tr_TR', // Türkçe olması için (pubspec.yaml'da intl var)
              
              // Stil Ayarları
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
                rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
              ),
              calendarStyle: const CalendarStyle(
                defaultTextStyle: TextStyle(color: Colors.white),
                weekendTextStyle: TextStyle(color: Colors.redAccent),
                todayDecoration: BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle),
                selectedDecoration: BoxDecoration(color: Colors.cyanAccent, shape: BoxShape.circle),
                selectedTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                markerDecoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle), // İş olan günler nokta
                outsideDaysVisible: false,
              ),
              
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              
              // GÜN SEÇİLİNCE
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                _gunlukGorevGetir(selectedDay);
              },
              
              onFormatChanged: (format) => setState(() => _calendarFormat = format),
              
              // Veritabanından gelen işleri takvimde nokta olarak göster
              eventLoader: (day) {
                // UTC dönüşümü yaparak karşılaştırıyoruz
                DateTime gun = DateTime.utc(day.year, day.month, day.day);
                return _tumGorevler[gun] ?? [];
              },
            ),
          ),

          const SizedBox(height: 10),
          
          // Seçili Gün Başlığı
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd MMMM yyyy', 'tr_TR').format(_selectedDay!),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "${_gunlukGorevler.length} Görev",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // --- 2. GÖREV LİSTESİ ---
          Expanded(
            child: _gunlukGorevler.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_available, size: 60, color: Colors.white.withOpacity(0.1)),
                      const SizedBox(height: 10),
                      const Text("Bugün için plan yok.", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 80), // Altta buton için boşluk
                  itemCount: _gunlukGorevler.length,
                  itemBuilder: (context, index) {
                    final gorev = _gunlukGorevler[index];
                    bool yapildi = gorev['yapildiMi'] == 1;
                    
                    return Dismissible(
                      key: Key(gorev['id'].toString()),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) async {
                        await DbHelper.instance.deletePlan(gorev['id']);
                        _gunlukGorevGetir(_selectedDay!);
                        _tumVerileriYukle();
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(color: Colors.red.shade900, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: yapildi ? Colors.green.withOpacity(0.5) : Colors.white10
                          ),
                        ),
                        child: CheckboxListTile(
                          activeColor: Colors.green,
                          checkColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          title: Text(
                            gorev['icerik'],
                            style: TextStyle(
                              color: yapildi ? Colors.grey : Colors.white,
                              decoration: yapildi ? TextDecoration.lineThrough : null,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            yapildi ? "Tamamlandı" : "Bekliyor",
                            style: TextStyle(color: yapildi ? Colors.green : Colors.orangeAccent, fontSize: 12),
                          ),
                          value: yapildi,
                          onChanged: (val) async {
                            await DbHelper.instance.togglePlan(gorev['id'], gorev['yapildiMi']);
                            _gunlukGorevGetir(_selectedDay!);
                          },
                          secondary: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle),
                            child: const Icon(Icons.access_time, color: Colors.white70, size: 20),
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