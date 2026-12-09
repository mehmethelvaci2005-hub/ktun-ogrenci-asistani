import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';

const String baseUrl = 'http://213.142.151.19/api';

final ValueNotifier<ThemeMode> temaBildiricisi = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final prefs = await SharedPreferences.getInstance();
    final bool isDarkMode = prefs.getBool('isDarkMode') ?? false;
    temaBildiricisi.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;
  } catch (_) {
    temaBildiricisi.value = ThemeMode.light;
  }

  runApp(const QRUygulamasi());
}

class QRUygulamasi extends StatelessWidget {
  const QRUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaBildiricisi,
      builder: (context, guncelTema, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'KTÜN Mobil',
          themeMode: guncelTema,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: const Color(0xFFC62828),
            scaffoldBackgroundColor: const Color(0xFFF3F4F6),
            cardColor: Colors.white,
            useMaterial3: true,
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFFE53935),
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardColor: const Color(0xFF1E1E1E),
            useMaterial3: true,
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
          ),
          home: const AnimasyonluBaslangicEkrani(),
        );
      },
    );
  }
}

// ---------------------------------------------------------
// ANIMASYONLU BAŞLANGIÇ EKRANI
// ---------------------------------------------------------
class AnimasyonluBaslangicEkrani extends StatefulWidget {
  const AnimasyonluBaslangicEkrani({super.key});

  @override
  State<AnimasyonluBaslangicEkrani> createState() => _AnimasyonluBaslangicEkraniState();
}

class _AnimasyonluBaslangicEkraniState extends State<AnimasyonluBaslangicEkrani>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.7, curve: Curves.easeIn)),
    );
    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const GirisEkrani(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _opacityAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/logo.png',
                      height: 160,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.school,
                        size: 110,
                        color: Color(0xFFC62828),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'KONYA TEKNİK ÜNİVERSİTESİ',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cinzel(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFC62828),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gelişimin Öncüsü',
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        color: isDark ? Colors.white70 : Colors.grey.shade600,
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 48),
                    const CircularProgressIndicator(color: Color(0xFFC62828)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// VERİ MODELLERİ
// ---------------------------------------------------------
int _toInt(dynamic val, {int fallback = 0}) {
  if (val == null) return fallback;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString()) ?? fallback;
}

double _toDouble(dynamic val, {double fallback = 0.0}) {
  if (val == null) return fallback;
  if (val is double) return val;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString()) ?? fallback;
}

class Kullanici {
  final int id;
  final String adSoyad, bolum, okulNo, email, telefon;

  Kullanici({
    required this.id,
    required this.adSoyad,
    required this.bolum,
    required this.okulNo,
    required this.email,
    required this.telefon,
  });

  factory Kullanici.fromJson(Map<String, dynamic> json, {String girilenNo = ''}) {
    return Kullanici(
      id: _toInt(json['id'] ?? json['ogrenciId'], fallback: 0),
      adSoyad: (json['adSoyad'] ?? json['ad'] ?? 'Öğrenci').toString(),
      bolum: (json['bolum'] ?? '').toString(),
      okulNo: (json['okulNo'] ?? json['ogrenciNo'] ?? girilenNo).toString(),
      email: (json['eposta'] ?? json['email'] ?? girilenNo).toString(),
      telefon: (json['telefon'] ?? '-').toString(),
    );
  }
}

class Ders {
  final int id;
  final String dersAdi, hocaAdi, saat, sinif;

  Ders({
    this.id = 0,
    required this.dersAdi,
    required this.hocaAdi,
    required this.saat,
    required this.sinif,
  });

  factory Ders.fromJson(Map<String, dynamic> json) {
    return Ders(
      id: _toInt(json['dersId'] ?? json['id'], fallback: 0),
      dersAdi: (json['dersAdi'] ?? '').toString(),
      hocaAdi: (json['akademisyenAdi'] ?? json['hocaAdi'] ?? json['ogretimElemani'] ?? '').toString(),
      saat: (json['dersSaati'] ?? json['saat'] ?? '').toString(),
      sinif: (json['sinif'] ?? json['derslik'] ?? '').toString(),
    );
  }
}

class DevamsizlikDurumu {
  final String dersAdi;
  final int islenenDersSaati, katildiginSaat, devamsizlikSiniri;
  final int? apiKalanHak;
  final double? apiYuzde;

  DevamsizlikDurumu({
    required this.dersAdi,
    required this.islenenDersSaati,
    required this.katildiginSaat,
    required this.devamsizlikSiniri,
    this.apiKalanHak,
    this.apiYuzde,
  });

  int get devamsizlikSuresi => islenenDersSaati - katildiginSaat;
  int get kalanHak => apiKalanHak ?? (devamsizlikSiniri - devamsizlikSuresi);
  double get yuzde {
    if (apiYuzde != null) {
      final oran = apiYuzde! > 1.0 ? apiYuzde! / 100.0 : apiYuzde!;
      return oran.clamp(0.0, 1.0);
    }
    if (islenenDersSaati == 0) return 1.0;
    return ((islenenDersSaati - devamsizlikSuresi) / islenenDersSaati).clamp(0.0, 1.0);
  }

  factory DevamsizlikDurumu.fromJson(Map<String, dynamic> json) {
    final toplamSaat = _toInt(json['toplamDersSaati'] ?? json['islenenDersSaati'], fallback: 0);
    final katilim = _toInt(json['katildigiSaat'] ?? json['katildiginSaat'], fallback: 0);
    final sinir = _toInt(json['devamsizlikSiniri'], fallback: 12);

    return DevamsizlikDurumu(
      dersAdi: (json['dersAdi'] ?? '').toString(),
      islenenDersSaati: toplamSaat,
      katildiginSaat: katilim,
      devamsizlikSiniri: sinir,
      apiKalanHak: json['kalanDevamsizlikHakki'] != null ? _toInt(json['kalanDevamsizlikHakki']) : null,
      apiYuzde: json['devamsizlikYuzdesi'] != null ? _toDouble(json['devamsizlikYuzdesi']) : null,
    );
  }
}

class HaberDuyuru {
  final String baslik, tarih, kategori, resimUrl;

  HaberDuyuru({
    required this.baslik,
    required this.tarih,
    required this.kategori,
    required this.resimUrl,
  });

  factory HaberDuyuru.fromJson(Map<String, dynamic> json) {
    return HaberDuyuru(
      baslik: (json['baslik'] ?? '').toString(),
      tarih: (json['tarih'] ?? '').toString(),
      kategori: (json['kategori'] ?? 'Duyuru').toString(),
      resimUrl: (json['resimUrl'] ?? '').toString(),
    );
  }
}

class AkademikDers {
  final String dersAdi;
  final int akts;
  final String harfNotu;
  final String durum;

  AkademikDers({
    required this.dersAdi,
    required this.akts,
    required this.harfNotu,
    required this.durum,
  });

  factory AkademikDers.fromJson(Map<String, dynamic> json) {
    return AkademikDers(
      dersAdi: (json['dersAdi'] ?? '').toString(),
      akts: _toInt(json['akts'], fallback: 0),
      harfNotu: (json['harfNotu'] ?? '-').toString(),
      durum: (json['durum'] ?? '').toString(),
    );
  }
}

class AkademikOzet {
  final String gno;
  final int tamamlananAkts;
  final int hedefAkts;
  final int alttanDersSayisi;
  final List<AkademikDers> dersler;

  AkademikOzet({
    required this.gno,
    required this.tamamlananAkts,
    required this.hedefAkts,
    required this.alttanDersSayisi,
    required this.dersler,
  });

  factory AkademikOzet.fromDynamic(dynamic data) {
    if (data is Map<String, dynamic>) {
      final rawList = (data['dersler'] as List<dynamic>?) ?? <dynamic>[];
      final dersListesi = <AkademikDers>[];
      for (final item in rawList) {
        if (item is Map) {
          dersListesi.add(AkademikDers.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return AkademikOzet(
        gno: (data['gno'] ?? '-').toString(),
        tamamlananAkts: _toInt(data['tamamlananAkts'], fallback: 0),
        hedefAkts: _toInt(data['hedefAkts'], fallback: 120),
        alttanDersSayisi: data['alttanDersSayisi'] != null
            ? _toInt(data['alttanDersSayisi'])
            : dersListesi.where((d) => d.harfNotu == 'FF').length,
        dersler: dersListesi,
      );
    } else if (data is List<dynamic>) {
      final dersListesi = <AkademikDers>[];
      for (final item in data) {
        if (item is Map) {
          dersListesi.add(AkademikDers.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      final tamamlanan = dersListesi
          .where((d) => d.harfNotu != 'FF' && d.harfNotu != '-')
          .fold<int>(0, (sum, d) => sum + d.akts);
      final alttan = dersListesi.where((d) => d.harfNotu == 'FF').length;
      return AkademikOzet(
        gno: '-',
        tamamlananAkts: tamamlanan,
        hedefAkts: 120,
        alttanDersSayisi: alttan,
        dersler: dersListesi,
      );
    }
    return AkademikOzet(
      gno: '-',
      tamamlananAkts: 0,
      hedefAkts: 120,
      alttanDersSayisi: 0,
      dersler: const [],
    );
  }
}

Kullanici? aktifKullanici;

// ---------------------------------------------------------
// GİRİŞ EKRANI
// ---------------------------------------------------------
class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final TextEditingController _okulNoController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();
  bool _yukleniyor = false;

  Future<void> _ogrenciGirisYap() async {
    final String girilenNo = _okulNoController.text.trim();
    final String girilenSifre = _sifreController.text.trim();

    if (girilenNo.isEmpty || girilenSifre.isEmpty) {
      _hataGoster('Lütfen okul numarası veya e-posta ve şifrenizi giriniz.');
      return;
    }

    setState(() => _yukleniyor = true);

    try {
      final url = Uri.parse('$baseUrl/Ogrenciler/login');
      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "*/*",
            },
            body: jsonEncode({
              "eposta": girilenNo,
              "ogrenciNo": girilenNo,
              "sifreHash": girilenSifre,
              "sifre": girilenSifre,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final ogrenciMap = decoded is Map<String, dynamic>
            ? (decoded['ogrenci'] is Map<String, dynamic> ? decoded['ogrenci'] : decoded)
            : <String, dynamic>{};

        aktifKullanici = Kullanici.fromJson(ogrenciMap, girilenNo: girilenNo);

        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('ogrenciId', aktifKullanici!.id);
        } catch (_) {}

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AnaEkran()),
        );
      } else {
        final hataMesaji = response.body.isNotEmpty
            ? response.body
            : 'Hatalı Okul Numarası / E-Posta veya Şifre!';
        _hataGoster(hataMesaji);
      }
    } catch (_) {
      if (mounted) {
        _hataGoster('Sunucuya bağlanılamadı. Ağ bağlantınızı kontrol edin.');
      }
    } finally {
      if (mounted) {
        setState(() => _yukleniyor = false);
      }
    }
  }

  void _hataGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(mesaj, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFC62828),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _okulNoController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logo.png',
                height: 140,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.school,
                  size: 100,
                  color: Color(0xFFC62828),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Konya Teknik Üniversitesi',
                textAlign: TextAlign.center,
                style: GoogleFonts.cinzel(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFC62828),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gelişimin Öncüsü',
                style: GoogleFonts.lato(
                  fontSize: 16,
                  color: isDark ? Colors.white70 : Colors.grey.shade500,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _okulNoController,
                style: GoogleFonts.lato(fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'Okul Numarası veya E-Posta',
                  labelStyle: GoogleFonts.lato(color: Colors.grey),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _sifreController,
                obscureText: true,
                style: GoogleFonts.lato(fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'Şifre',
                  labelStyle: GoogleFonts.lato(color: Colors.grey),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: _yukleniyor ? null : _ogrenciGirisYap,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 58),
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _yukleniyor
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        'Giriş Yap',
                        style: GoogleFonts.lato(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// ANA EKRAN
// ---------------------------------------------------------
class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: isDark ? Theme.of(context).cardColor : Colors.white,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KTÜN Mobil',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                'Öğrenci Asistanı',
                style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.account_circle, color: Color(0xFFC62828), size: 32),
              onPressed: () {
                if (aktifKullanici != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfilEkrani(kullanici: aktifKullanici!),
                    ),
                  );
                }
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFFC62828),
            labelColor: Color(0xFFC62828),
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            tabs: [
              Tab(icon: Icon(Icons.newspaper, size: 22), text: 'Duyuru'),
              Tab(icon: Icon(Icons.qr_code_scanner, size: 22), text: 'Yoklama'),
              Tab(icon: Icon(Icons.fact_check_outlined, size: 22), text: 'Devamsız'),
              Tab(icon: Icon(Icons.school, size: 22), text: 'Akademik'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            HaberDuyuruSekmesi(),
            BugunkuDerslerSekmesi(),
            DevamsizlikSekmesi(),
            AkademikDurumSekmesi(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 1. SEKME - DUYURULAR
// ---------------------------------------------------------
class HaberDuyuruSekmesi extends StatefulWidget {
  const HaberDuyuruSekmesi({super.key});

  @override
  State<HaberDuyuruSekmesi> createState() => _HaberDuyuruSekmesiState();
}

class _HaberDuyuruSekmesiState extends State<HaberDuyuruSekmesi> {
  late Future<List<HaberDuyuru>> _duyurularFuture;

  @override
  void initState() {
    super.initState();
    _duyurularFuture = _duyurulariGetir();
  }

  Future<List<HaberDuyuru>> _duyurulariGetir() async {
    final url = Uri.parse('$baseUrl/Duyurular');
    final response =
        await http.get(url, headers: {"Accept": "*/*"}).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> veri = jsonDecode(response.body);
      final liste = <HaberDuyuru>[];
      for (final item in veri) {
        if (item is Map) {
          liste.add(HaberDuyuru.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return liste;
    } else {
      throw Exception('Duyurular yüklenemedi (${response.statusCode})');
    }
  }

  Future<void> _yenile() async {
    setState(() {
      _duyurularFuture = _duyurulariGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<HaberDuyuru>>(
      future: _duyurularFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFC62828)));
        }

        if (snapshot.hasError) {
          return _DurumBilgiEkrani(
            ikon: Icons.cloud_off,
            mesaj: 'Duyurular sunucudan alınamadı.',
            onTekrarDene: _yenile,
          );
        }

        final duyurular = snapshot.data ?? [];
        if (duyurular.isEmpty) {
          return _DurumBilgiEkrani(
            ikon: Icons.newspaper,
            mesaj: 'Henüz yayınlanmış bir duyuru bulunmuyor.',
            onTekrarDene: _yenile,
          );
        }

        return RefreshIndicator(
          color: const Color(0xFFC62828),
          onRefresh: _yenile,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: duyurular.length,
            itemBuilder: (context, index) {
              final haber = duyurular[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          if (haber.resimUrl.isNotEmpty)
                            Image.network(
                              haber.resimUrl,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 120,
                                color: Colors.grey.shade300,
                                child: const Center(
                                  child: Icon(Icons.image_not_supported, color: Colors.grey),
                                ),
                              ),
                            )
                          else
                            Container(
                              height: 90,
                              width: double.infinity,
                              color: const Color(0xFFC62828).withValues(alpha: 0.08),
                              child: const Center(
                                child: Icon(Icons.campaign, size: 36, color: Color(0xFFC62828)),
                              ),
                            ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC62828).withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                haber.kategori,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  haber.tarih,
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              haber.baslik,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------
// 2. SEKME - BUGÜNKÜ DERSLER / YOKLAMA
// ---------------------------------------------------------
class BugunkuDerslerSekmesi extends StatefulWidget {
  const BugunkuDerslerSekmesi({super.key});

  @override
  State<BugunkuDerslerSekmesi> createState() => _BugunkuDerslerSekmesiState();
}

class _BugunkuDerslerSekmesiState extends State<BugunkuDerslerSekmesi> {
  late Future<List<Ders>> _derslerFuture;

  @override
  void initState() {
    super.initState();
    _derslerFuture = _dersleriGetir();
  }

  Future<List<Ders>> _dersleriGetir() async {
    final ogrenciId = aktifKullanici?.id ?? 0;
    final url = Uri.parse('$baseUrl/OgrenciDersleri/ogrenci/$ogrenciId');
    final response =
        await http.get(url, headers: {"Accept": "*/*"}).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> veri = jsonDecode(response.body);
      final liste = <Ders>[];
      for (final item in veri) {
        if (item is Map) {
          liste.add(Ders.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return liste;
    } else {
      throw Exception('Dersler yüklenemedi (${response.statusCode})');
    }
  }

  Future<void> _yenile() async {
    setState(() {
      _derslerFuture = _dersleriGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Ders>>(
      future: _derslerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFC62828)));
        }

        if (snapshot.hasError) {
          return _DurumBilgiEkrani(
            ikon: Icons.cloud_off,
            mesaj: 'Ders listesi sunucudan alınamadı.',
            onTekrarDene: _yenile,
          );
        }

        final dersler = snapshot.data ?? [];
        if (dersler.isEmpty) {
          return _DurumBilgiEkrani(
            ikon: Icons.event_available,
            mesaj: 'Bugün için tanımlı ders bulunmuyor.',
            onTekrarDene: _yenile,
          );
        }

        return RefreshIndicator(
          color: const Color(0xFFC62828),
          onRefresh: _yenile,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: dersler.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DersKarti(dersModel: dersler[index]),
              );
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------
// DERS KARTI
// ---------------------------------------------------------
class DersKarti extends StatelessWidget {
  final Ders dersModel;
  const DersKarti({super.key, required this.dersModel});

  Future<void> _izinKontrolVeKamerayiAc(BuildContext context) async {
    try {
      final servisAktif = await Geolocator.isLocationServiceEnabled();
      if (!servisAktif) {
        if (context.mounted) {
          _hataMesajiGoster(context, 'Telefonunuzun konum (GPS) servisi kapalı. Lütfen açın.');
        }
        return;
      }

      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
        if (izin == LocationPermission.denied) {
          if (context.mounted) {
            _hataMesajiGoster(context, 'Konum izni verilmedi. Yoklamaya katılamazsınız.');
          }
          return;
        }
      }

      if (izin == LocationPermission.deniedForever) {
        if (context.mounted) {
          _hataMesajiGoster(context, 'Konum ayarları kalıcı olarak kapalı. Ayarlardan açınız.');
        }
        return;
      }

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => QROkumaEkrani(ders: dersModel)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        _hataMesajiGoster(context, 'Konum izni kontrol edilirken bir hata oluştu.');
      }
    }
  }

  void _hataMesajiGoster(BuildContext context, String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.location_off, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(mesaj, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC62828).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.menu_book, color: Color(0xFFC62828)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dersModel.dersAdi,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        dersModel.hocaAdi,
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24, thickness: 0.5),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(dersModel.saat, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 16),
                const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(dersModel.sinif, style: const TextStyle(fontSize: 13)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _izinKontrolVeKamerayiAc(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text(
                  'Derse Katıl',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 3. SEKME - DEVAMSIZLIK DURUMU
// ---------------------------------------------------------
class DevamsizlikSekmesi extends StatefulWidget {
  const DevamsizlikSekmesi({super.key});

  @override
  State<DevamsizlikSekmesi> createState() => _DevamsizlikSekmesiState();
}

class _DevamsizlikSekmesiState extends State<DevamsizlikSekmesi> {
  late Future<List<DevamsizlikDurumu>> _devamsizlikFuture;

  @override
  void initState() {
    super.initState();
    _devamsizlikFuture = _devamsizlikGetir();
  }

  Future<List<DevamsizlikDurumu>> _devamsizlikGetir() async {
    final ogrenciId = aktifKullanici?.id ?? 0;
    final url = Uri.parse('$baseUrl/OgrenciDersleri/ogrenci/$ogrenciId');
    final response =
        await http.get(url, headers: {"Accept": "*/*"}).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> veri = jsonDecode(response.body);
      final liste = <DevamsizlikDurumu>[];
      for (final item in veri) {
        if (item is Map) {
          liste.add(DevamsizlikDurumu.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return liste;
    } else {
      throw Exception('Devamsızlık bilgisi yüklenemedi (${response.statusCode})');
    }
  }

  Future<void> _yenile() async {
    setState(() {
      _devamsizlikFuture = _devamsizlikGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<List<DevamsizlikDurumu>>(
      future: _devamsizlikFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFC62828)));
        }

        if (snapshot.hasError) {
          return _DurumBilgiEkrani(
            ikon: Icons.cloud_off,
            mesaj: 'Devamsızlık verileri sunucudan alınamadı.',
            onTekrarDene: _yenile,
          );
        }

        final liste = snapshot.data ?? [];
        if (liste.isEmpty) {
          return _DurumBilgiEkrani(
            ikon: Icons.fact_check_outlined,
            mesaj: 'Kayıtlı devamsızlık bilgisi bulunmuyor.',
            onTekrarDene: _yenile,
          );
        }

        return RefreshIndicator(
          color: const Color(0xFFC62828),
          onRefresh: _yenile,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: liste.length,
            itemBuilder: (context, index) {
              final durum = liste[index];
              Color barRengi = Colors.green;
              if (durum.kalanHak <= 0) {
                barRengi = Colors.red;
              } else if (durum.kalanHak <= 4) {
                barRengi = Colors.orange;
              }
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircularPercentIndicator(
                      radius: 36.0,
                      lineWidth: 8.0,
                      animation: true,
                      animationDuration: 1200,
                      percent: durum.yuzde,
                      progressColor: barRengi,
                      backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                      circularStrokeCap: CircularStrokeCap.round,
                      center: Text(
                        "%${(durum.yuzde * 100).toInt()}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            durum.dersAdi,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.history_toggle_off, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                "Toplam: ${durum.islenenDersSaati} Saat | Katılım: ${durum.katildiginSaat} Saat",
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                durum.kalanHak <= 0 ? Icons.error_outline : Icons.check_circle_outline,
                                size: 16,
                                color: barRengi,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                durum.kalanHak <= 0
                                    ? "Devamsızlıktan Kaldınız!"
                                    : "Kalan Devamsızlık Hakkı: ${durum.kalanHak} Saat",
                                style: TextStyle(
                                  color: barRengi,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------
// 4. SEKME - AKADEMİK DURUM VE NOTLAR
// ---------------------------------------------------------
class AkademikDurumSekmesi extends StatefulWidget {
  const AkademikDurumSekmesi({super.key});

  @override
  State<AkademikDurumSekmesi> createState() => _AkademikDurumSekmesiState();
}

class _AkademikDurumSekmesiState extends State<AkademikDurumSekmesi> {
  late Future<AkademikOzet> _akademikFuture;

  @override
  void initState() {
    super.initState();
    _akademikFuture = _akademikDurumGetir();
  }

  Future<AkademikOzet> _akademikDurumGetir() async {
    final ogrenciId = aktifKullanici?.id ?? 0;
    final url = Uri.parse('$baseUrl/AkademikGecmis/ogrenci/$ogrenciId');
    final response =
        await http.get(url, headers: {"Accept": "*/*"}).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      if (response.body.trim().isEmpty) {
        return AkademikOzet(
          gno: '-',
          tamamlananAkts: 0,
          hedefAkts: 120,
          alttanDersSayisi: 0,
          dersler: const [],
        );
      }
      final dynamic veri = jsonDecode(response.body);
      return AkademikOzet.fromDynamic(veri);
    } else {
      throw Exception('Akademik bilgiler yüklenemedi (${response.statusCode})');
    }
  }

  Future<void> _yenile() async {
    setState(() {
      _akademikFuture = _akademikDurumGetir();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<AkademikOzet>(
      future: _akademikFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFC62828)));
        }

        if (snapshot.hasError) {
          return _DurumBilgiEkrani(
            ikon: Icons.cloud_off,
            mesaj: 'Akademik durum bilgileri sunucudan alınamadı.',
            onTekrarDene: _yenile,
          );
        }

        final ozet = snapshot.data!;

        return RefreshIndicator(
          color: const Color(0xFFC62828),
          onRefresh: _yenile,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC62828), Color(0xFF8E0000)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Genel Not Ortalaması (GNO)',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ozet.gno,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(color: Colors.white30, height: 30, thickness: 1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildOzetBilgi('Tamamlanan', '${ozet.tamamlananAkts} AKTS'),
                        _buildOzetBilgi('Hedef', '${ozet.hedefAkts} AKTS'),
                        _buildOzetBilgi('Alttan', '${ozet.alttanDersSayisi} Ders'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Ders Durumları',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              if (ozet.dersler.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text('Kayıtlı ders notu bulunmuyor.', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ozet.dersler.length,
                  itemBuilder: (context, index) {
                    final ders = ozet.dersler[index];
                    final bool kaldiMi = ders.harfNotu == 'FF';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: kaldiMi
                              ? Colors.red.withValues(alpha: 0.5)
                              : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                          width: kaldiMi ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: kaldiMi
                                  ? Colors.red.withValues(alpha: 0.1)
                                  : Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                ders.harfNotu,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: kaldiMi
                                      ? Colors.red
                                      : (ders.harfNotu == '-' ? Colors.grey : Colors.green),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ders.dersAdi,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${ders.akts} AKTS',
                                        style: const TextStyle(
                                          color: Colors.blue,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      ders.durum,
                                      style: TextStyle(
                                        color: kaldiMi ? Colors.red : Colors.grey,
                                        fontSize: 12,
                                        fontWeight: kaldiMi ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOzetBilgi(String baslik, String deger) {
    return Column(
      children: [
        Text(baslik, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          deger,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// ORTAK BOŞ / HATA DURUM BİLGİ WIDGET'I
// ---------------------------------------------------------
class _DurumBilgiEkrani extends StatelessWidget {
  final IconData ikon;
  final String mesaj;
  final VoidCallback onTekrarDene;

  const _DurumBilgiEkrani({
    required this.ikon,
    required this.mesaj,
    required this.onTekrarDene,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ikon, size: 52, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              mesaj,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 15),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onTekrarDene,
              icon: const Icon(Icons.refresh, color: Color(0xFFC62828)),
              label: const Text('Yenile', style: TextStyle(color: Color(0xFFC62828))),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// QR OKUMA EKRANI
// ---------------------------------------------------------
class QROkumaEkrani extends StatefulWidget {
  final Ders ders;
  const QROkumaEkrani({super.key, required this.ders});

  @override
  State<QROkumaEkrani> createState() => _QROkumaEkraniState();
}

class _QROkumaEkraniState extends State<QROkumaEkrani> {
  bool isScanCompleted = false;

  Future<String> _cihazUuidGetir() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? kayitliUuid = prefs.getString('cihazUUID');
      if (kayitliUuid == null) {
        kayitliUuid = 'CIHAZ_${DateTime.now().millisecondsSinceEpoch}';
        await prefs.setString('cihazUUID', kayitliUuid);
      }
      return kayitliUuid;
    } catch (_) {
      return 'CIHAZ_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Future<void> _qrOkutVeSunucuyaGonder(String qrToken) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: Color(0xFFC62828))),
    );

    try {
      final konum = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 8),
      );
      final cihazUuid = await _cihazUuidGetir();

      final url = Uri.parse('$baseUrl/YoklamaKayitlari/qr-oku');
      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "*/*",
            },
            body: jsonEncode({
              "qrToken": qrToken,
              "ogrenciId": aktifKullanici?.id ?? 0,
              "cihazUUID": cihazUuid,
              "enlem": konum.latitude,
              "boylam": konum.longitude,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;
      Navigator.pop(context);

      if (response.statusCode == 200) {
        _sonucDialogGoster(
          'Yoklama Başarılı!',
          '${widget.ders.dersAdi} dersi için yoklamanız kaydedildi.',
          true,
        );
      } else {
        final mesaj = response.body.isNotEmpty ? response.body : 'Yoklama alınamadı.';
        _sonucDialogGoster('Yoklama Hatası', mesaj, false);
      }
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      _sonucDialogGoster(
        'Bağlantı Hatası',
        'Konum alınamadı veya sunucuya ulaşılamadı.',
        false,
      );
    }
  }

  void _sonucDialogGoster(String baslik, String mesaj, bool basarili) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(
            baslik,
            style: TextStyle(
              color: basarili ? Colors.green : const Color(0xFFC62828),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(mesaj),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (basarili) {
                  Navigator.pop(context);
                } else {
                  setState(() => isScanCompleted = false);
                }
              },
              child: const Text('Tamam', style: TextStyle(color: Color(0xFFC62828))),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.ders.dersAdi} Yoklama', style: const TextStyle(fontSize: 16)),
        backgroundColor: isDark ? Theme.of(context).cardColor : Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFFC62828)),
      ),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (!isScanCompleted) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  if (barcode.rawValue != null) {
                    setState(() {
                      isScanCompleted = true;
                    });
                    _qrOkutVeSunucuyaGonder(barcode.rawValue!);
                    break;
                  }
                }
              }
            },
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Kamerayı QR koda hizalayın',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// PROFİL EKRANI VE KARANLIK TEMA ANAHTARI
// ---------------------------------------------------------
class ProfilEkrani extends StatelessWidget {
  final Kullanici kullanici;
  const ProfilEkrani({super.key, required this.kullanici});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilim'),
        backgroundColor: isDark ? Theme.of(context).cardColor : Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFFC62828)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFFC62828),
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  kullanici.adSoyad,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  kullanici.bolum,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildBilgiKarti(Icons.badge, 'Okul Numarası', kullanici.okulNo, context),
          _buildBilgiKarti(Icons.email, 'E-Posta', kullanici.email, context),
          _buildBilgiKarti(Icons.phone, 'Telefon', kullanici.telefon, context),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.dark_mode, color: Color(0xFFC62828)),
                    SizedBox(width: 12),
                    Text('Karanlık Mod', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: temaBildiricisi,
                  builder: (context, mode, child) {
                    return Switch(
                      activeThumbColor: const Color(0xFFC62828),
                      value: mode == ThemeMode.dark,
                      onChanged: (deger) async {
                        temaBildiricisi.value = deger ? ThemeMode.dark : ThemeMode.light;
                        try {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('isDarkMode', deger);
                        } catch (_) {}
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBilgiKarti(IconData icon, String baslik, String deger, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFC62828)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(baslik, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 2),
              Text(deger, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }
}