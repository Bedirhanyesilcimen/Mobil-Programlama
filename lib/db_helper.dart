import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// --- USER MODELİ ---
class User {
  final String? username;
  final String? password;
  final String? role;
  User({this.username, this.password, this.role});
  factory User.fromMap(Map<String, dynamic> json) => User(username: json['username'], password: json['password'], role: json['role']);
  Map<String, dynamic> toMap() => {'username': username, 'password': password, 'role': role};
}

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  static DbHelper get instance => _instance;
  DbHelper._internal();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('waremind_pro_v13_barkod.db'); // Sürüm değişti (Barkod için)
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // TABLOLAR
    await db.execute('CREATE TABLE users (username TEXT PRIMARY KEY, password TEXT NOT NULL, role TEXT)');
    
    // YENİ: Barkod sütunu eklendi (TEXT türünde)
    await db.execute('CREATE TABLE stoklar (id INTEGER PRIMARY KEY AUTOINCREMENT, urunAdi TEXT NOT NULL, barkod TEXT, miktar INTEGER NOT NULL, birim TEXT DEFAULT "Koli")');
    
    await db.execute('CREATE TABLE fiyatlar (id INTEGER PRIMARY KEY AUTOINCREMENT, urunAdi TEXT, fiyat REAL, paraBirimi TEXT)');
    await db.execute('CREATE TABLE gorevler (id INTEGER PRIMARY KEY AUTOINCREMENT, icerik TEXT, tarih TEXT, yapildiMi INTEGER DEFAULT 0)');
    await db.execute('CREATE TABLE mesajlar (id INTEGER PRIMARY KEY AUTOINCREMENT, mesaj TEXT, gonderen TEXT, tarih TEXT, tamamlandiMi INTEGER DEFAULT 0)');
    await db.execute('CREATE TABLE gecmis (id INTEGER PRIMARY KEY AUTOINCREMENT, islem TEXT, tarih TEXT)');
    await db.execute('CREATE TABLE siparisler (id INTEGER PRIMARY KEY AUTOINCREMENT, musteri TEXT, urunId INTEGER, urunAdi TEXT, hedef INTEGER, gonderilen INTEGER DEFAULT 0, siparisTarihi TEXT, sonIslemTarihi TEXT, durum TEXT DEFAULT "Bekliyor")');
    await db.execute('CREATE TABLE stok_log (id INTEGER PRIMARY KEY AUTOINCREMENT, urunId INTEGER, tarih TEXT, yeniMiktar INTEGER)');

    // VARSAYILAN VERİLER
    await db.insert('users', {'username': 'admin', 'password': '123', 'role': 'yonetici'});
    await db.insert('users', {'username': 'depo', 'password': '123', 'role': 'depo'});
    await db.insert('users', {'username': 'satis', 'password': '123', 'role': 'satis'});
    
    // --- İSTEDİĞİN ÖZEL TEST ÜRÜNÜ ---
    // Barkodu senin görseldeki numara ile eşleştirdik
    await db.insert('stoklar', {
      'urunAdi': 'E-202 10 No', 
      'barkod': '8680907999052', // Görseldeki numara
      'miktar': 100, 
      'birim': 'Koli'
    });
    
    // Başka bir örnek ürün
    await db.insert('stoklar', {'urunAdi': 'Samsung TV', 'barkod': '1111', 'miktar': 10, 'birim': 'Adet'});
  }

  // --- ESKİ MESAJLARI TEMİZLEME ---
  Future<void> cleanOldMessages() async {
    final db = await _instance.database;
    DateTime tenMinutesAgo = DateTime.now().subtract(const Duration(minutes: 10));
    await db.delete('mesajlar', where: 'tarih < ?', whereArgs: [tenMinutesAgo.toIso8601String()]);
  }

  // --- STOK İŞLEMLERİ (BARKOD DESTEKLİ) ---
  // queryAllRows artık barkodu da getiriyor
  Future<List<Map<String, dynamic>>> queryAllRows() async { 
    final db = await _instance.database; 
    return await db.rawQuery('SELECT id, urunAdi, urunAdi as ad, barkod, miktar, miktar as stok, birim FROM stoklar'); 
  }
  Future<List<Map<String, dynamic>>> getStoklar() async => queryAllRows();
  
  // Stok Ekleme (Barkodlu)
  Future<int> insertStok(String a, int m, {String barkod = ""}) async { 
    final db = await _instance.database; 
    int id = await db.insert('stoklar', {'urunAdi': a, 'barkod': barkod, 'miktar': m}); 
    await db.insert('stok_log', {'urunId': id, 'tarih': DateTime.now().toIso8601String(), 'yeniMiktar': m}); 
    return id; 
  }
  
  // Genel Insert
  Future<int> insert(Map<String, dynamic> r) async { 
    return await insertStok(r['ad'] ?? r['urunAdi'], r['stok'] ?? r['miktar']); 
  }

  // Akıllı Stok Güncelleme ve Loglama
  Future<void> stokGuncelleVeLogla({required int urunId, required int yeniMiktar, required bool cikisMi, int degisimMiktari = 0}) async {
    final db = await _instance.database; String t = DateTime.now().toIso8601String();
    await db.update('stoklar', {'miktar': yeniMiktar}, where: 'id = ?', whereArgs: [urunId]);
    await db.insert('stok_log', {'urunId': urunId, 'tarih': t, 'yeniMiktar': yeniMiktar});
    if (cikisMi && degisimMiktari > 0) {
      final siparisler = await db.query('siparisler', where: 'urunId = ? AND durum != ?', whereArgs: [urunId, 'Tamamlandı'], orderBy: 'id ASC');
      int dusulecek = degisimMiktari;
      for (var s in siparisler) {
        if (dusulecek <= 0) break;
        int sId = int.parse(s['id'].toString()); int hedef = int.parse(s['hedef'].toString()); int gonderilen = int.parse(s['gonderilen'].toString());
        int yeniGonderilen = gonderilen + dusulecek;
        String yeniDurum = (yeniGonderilen >= hedef) ? "Tamamlandı" : "Parçalı Gönderildi";
        await db.update('siparisler', {'gonderilen': yeniGonderilen, 'durum': yeniDurum, 'sonIslemTarihi': t}, where: 'id = ?', whereArgs: [sId]);
        dusulecek = 0;
      }
    }
  }

  Future<int> update(Map<String, dynamic> r) async { return 1; }
  Future<void> clearTable() async { final db = await _instance.database; await db.delete('stoklar'); await db.delete('stok_log'); }
  Future<void> clearStoklar() async => clearTable();
  Future<void> cleanNullData() async { final db = await _instance.database; await db.delete('stoklar', where: "urunAdi IS NULL OR trim(urunAdi) = '' OR urunAdi = 'null'"); }
  
  // DİĞER FONKSİYONLAR (AYNI KALDI)
  Future<List<User>> getAllUsers() async { final db = await _instance.database; return (await db.query('users')).map((e)=>User.fromMap(e)).toList(); }
  Future<int> addUser(User u) async { final db = await _instance.database; return await db.insert('users', u.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<int> deleteUser(String u) async { final db = await _instance.database; return await db.delete('users', where: 'username = ?', whereArgs: [u]); }
  Future<bool> loginCheck(String u, String p) async { final db = await _instance.database; return (await db.query('users', where: 'username = ? AND password = ?', whereArgs: [u, p])).isNotEmpty; }
  Future<User?> getUser(String u) async { final db = await _instance.database; final res = await db.query('users', where: 'username = ?', whereArgs: [u]); return res.isNotEmpty ? User.fromMap(res.first) : null; }
  Future<int> getStokAtDate(int uId, DateTime d) async { final db = await _instance.database; final r = await db.query('stok_log', columns: ['yeniMiktar'], where: 'urunId = ? AND tarih <= ?', whereArgs: [uId, d.toIso8601String()], orderBy: 'tarih DESC', limit: 1); return r.isNotEmpty ? (int.tryParse(r.first['yeniMiktar'].toString())??0) : 0; }
  Future<int> siparisOlustur(String m, int id, String ad, int h) async { final db = await _instance.database; return await db.insert('siparisler', {'musteri': m, 'urunId': id, 'urunAdi': ad, 'hedef': h, 'gonderilen': 0, 'siparisTarihi': DateTime.now().toString(), 'sonIslemTarihi': DateTime.now().toString(), 'durum': 'Bekliyor'}); }
  Future<List<Map<String, dynamic>>> getSiparisler() async { final db = await _instance.database; return await db.query('siparisler', orderBy: "id DESC"); }
  Future<void> sevkiyatYap(int sId, int uId, int gond, int eski, int hedef) async { final db = await _instance.database; int yeni = eski + gond; String durum = (yeni >= hedef) ? "Tamamlandı" : "Parçalı Gönderildi"; await db.update('siparisler', {'gonderilen': yeni, 'durum': durum, 'sonIslemTarihi': DateTime.now().toString()}, where: 'id = ?', whereArgs: [sId]); var stok = await db.query('stoklar', where: 'id = ?', whereArgs: [uId]); if (stok.isNotEmpty) { int m = int.tryParse(stok.first['miktar'].toString()) ?? 0; await stokGuncelleVeLogla(urunId: uId, yeniMiktar: m - gond, cikisMi: true, degisimMiktari: 0); } }
  Future<List<Map<String, dynamic>>> getFiyatlar() async { final db = await _instance.database; return await db.query('fiyatlar'); }
  Future<int> insertFiyat(String ad, double fiyat) async { final db = await _instance.database; return await db.insert('fiyatlar', {'urunAdi': ad, 'fiyat': fiyat, 'paraBirimi': 'TL'}); }
  Future<void> clearFiyatlar() async { final db = await _instance.database; await db.delete('fiyatlar'); }
  Future<List<Map<String, dynamic>>> getMesajlar() async { final db = await _instance.database; return await db.query('mesajlar', orderBy: "id DESC"); }
  Future<int> addMesaj(String m, String g) async { final db = await _instance.database; return await db.insert('mesajlar', {'mesaj': m, 'gonderen': g, 'tarih': DateTime.now().toIso8601String()}); }
  Future<List<Map<String, dynamic>>> getAllPlanlar() async { final db = await _instance.database; return await db.query('gorevler'); }
  Future<List<Map<String, dynamic>>> getPlanlarByDate(String t) async { final db = await _instance.database; return await db.query('gorevler', where: 'tarih LIKE ?', whereArgs: ['$t%'], orderBy: "id DESC"); }
  Future<int> addPlan(String i, String t) async { final db = await _instance.database; return await db.insert('gorevler', {'icerik': i, 'tarih': t, 'yapildiMi': 0}); }
  Future<int> togglePlan(int id, int s) async { final db = await _instance.database; return await db.update('gorevler', {'yapildiMi': s==0?1:0}, where: 'id = ?', whereArgs: [id]); }
  Future<int> deletePlan(int id) async { final db = await _instance.database; return await db.delete('gorevler', where: 'id = ?', whereArgs: [id]); }
  Future<int> deleteMesaj(int id) async {
    final db = await _instance.database;
    return await db.delete('mesajlar', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSiparis(int id) async {
    final db = await _instance.database;
    return await db.delete('siparisler', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearCompletedSiparisler() async {
    final db = await _instance.database;
    return await db.delete('siparisler', where: 'durum = ?', whereArgs: ['Tamamlandı']);
  }
}