import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRStokGirisPage extends StatefulWidget {
  const QRStokGirisPage({super.key});

  @override
  State<QRStokGirisPage> createState() => _QRStokGirisPageState();
}

class _QRStokGirisPageState extends State<QRStokGirisPage> {
  // Barkodun tekrar tekrar okunmasını engellemek için bir bayrak
  bool _isProcessing = false; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Depo - Hızlı Stok Girişi"),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          // 1. Kamera Alanı
          Expanded(
            flex: 2,
            child: MobileScanner(
              // QR Kod tespit edildiğinde çalışacak fonksiyon
              onDetect: (capture) {
                if (_isProcessing) return; // Zaten işlem yapılıyorsa dur.

                final List<Barcode> barcodes = capture.barcodes;
                
                for (final barcode in barcodes) {
                  if (barcode.rawValue != null) {
                    // QR Kodun içeriğini al (Örn: "URUN-12345")
                    final String code = barcode.rawValue!;
                    
                    // İşlemi başlat
                    _stogaEkle(code);
                  }
                }
              },
            ),
          ),
          
          // 2. Bilgilendirme Alanı
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              alignment: Alignment.center,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code_scanner, size: 50, color: Colors.teal),
                  SizedBox(height: 10),
                  Text(
                    "Kolinin üzerindeki QR kodu okutun",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Okunan ürün otomatik olarak stoğa eklenecektir.",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Veritabanı işlemini simüle eden fonksiyon
  void _stogaEkle(String qrCode) {
    setState(() {
      _isProcessing = true; // İşlem bitene kadar tekrar okumayı engelle
    });

    // BURADA VERİTABANI İŞLEMİ YAPILACAK (Firebase veya SQL)
    // Örnek: database.updateStock(qrCode, +1);
    
    // İşlem başarılı olmuş gibi bir diyalog gösterelim:
    showDialog(
      context: context,
      barrierDismissible: false, // Kullanıcı tıklayarak kapatamasın
      builder: (context) => AlertDialog(
        title: const Text("✅ Stok Eklendi"),
        content: Text("Ürün Kodu: $qrCode\nDepoya giriş yapıldı."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Diyaloğu kapat
              setState(() {
                _isProcessing = false; // Yeniden okumaya izin ver
              });
            },
            child: const Text("Tamam, Sıradaki"),
          ),
        ],
      ),
    );
  }
}