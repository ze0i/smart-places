import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

const String apiBaseUrl =
    'https://daughters-tones-achieved-jurisdiction.trycloudflare.com';

const Color primaryColor = Color(0xff111827);
const Color accentColor = Color(0xffC98282);
const Color lightColor = Color(0xffFAF5F5);
const Color softAccentColor = Color(0xffF7EEEE);

void main() {
  runApp(const SmartPlacesApp());
}

class SmartPlacesApp extends StatelessWidget {
  const SmartPlacesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Places',
      theme: ThemeData(
        scaffoldBackgroundColor: lightColor,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: primaryColor,
          elevation: 0,
          centerTitle: true,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController nameController = TextEditingController();

  void login() {
    final userName = nameController.text.trim().isEmpty
        ? 'زائر'
        : nameController.text.trim();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MainScreen(userName: userName)),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: Container(
            width: 420,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: primaryColor,
                  child: Icon(
                    Icons.travel_explore,
                    color: Colors.white,
                    size: 46,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Smart Places',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'تطبيق لمعرفة معلومات الأماكن من الخريطة',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xff6b7280)),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'اسم المستخدم',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onSubmitted: (_) => login(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: login,
                    icon: const Icon(Icons.login),
                    label: const Text(
                      'دخول',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, required this.userName});

  final String userName;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 1;
  LatLng? selectedPoint;
  String placeName = 'اضغط على أي مكان بالخريطة';
  bool loading = false;

  Future<void> getPlaceInfo(LatLng point) async {
    setState(() {
      selectedPoint = point;
      loading = true;
      placeName = 'جاري جلب معلومات المكان...';
    });

    try {
      final url = Uri.parse(
        '$apiBaseUrl/location/?lat=${point.latitude}&lng=${point.longitude}',
      );

      final response = await http.get(url);
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      setState(() {
        placeName = data['name'] ?? 'مكان غير معروف';
        loading = false;
      });
    } catch (e) {
      setState(() {
        placeName = 'فشل الاتصال بالسيرفر';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHomePage(),
      MapPage(
        selectedPoint: selectedPoint,
        placeName: placeName,
        loading: loading,
        onMapTap: getPlaceInfo,
      ),
      buildResultsPage(),
      buildProfilePage(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Smart Places',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          leading: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ),
        body: pages[currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'الخريطة',
            ),
            NavigationDestination(
              icon: Icon(Icons.article_outlined),
              selectedIcon: Icon(Icons.article),
              label: 'النتائج',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'الحساب',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHomePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.travel_explore, color: Colors.white, size: 42),
              const SizedBox(height: 16),
              Text(
                'أهلاً ${widget.userName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'تطبيق ذكي لمعرفة معلومات الأماكن من خلال الضغط على الخريطة.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  setState(() {
                    currentIndex = 1;
                  });
                },
                icon: const Icon(Icons.map),
                label: const Text('افتح الخريطة'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        buildInfoCard(
          icon: Icons.touch_app,
          title: 'اختيار المكان',
          text: 'المستخدم يضغط على أي نقطة داخل الخريطة.',
        ),
        buildInfoCard(
          icon: Icons.cloud_sync_outlined,
          title: 'جلب البيانات',
          text: 'يتم إرسال الإحداثيات إلى Django ثم جلب اسم المكان.',
        ),
        buildInfoCard(
          icon: Icons.place_outlined,
          title: 'عرض النتيجة',
          text: 'تظهر معلومات المكان والإحداثيات داخل التطبيق.',
        ),
      ],
    );
  }

  Widget buildResultsPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'آخر نتيجة',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: selectedPoint == null
              ? const Text(
                  'لم يتم اختيار أي مكان بعد. افتح الخريطة واضغط على نقطة.',
                  style: TextStyle(fontSize: 16),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.place, color: accentColor, size: 34),
                    const SizedBox(height: 12),
                    Text(
                      placeName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Latitude: ${selectedPoint!.latitude}'),
                    Text('Longitude: ${selectedPoint!.longitude}'),
                  ],
                ),
        ),
      ],
    );
  }

  Widget buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 44,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: accentColor, size: 50),
              ),
              const SizedBox(height: 14),
              Text(
                widget.userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'مشروع مادة تطبيقات الموبايل',
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        buildAccountCard(
          icon: Icons.apps,
          title: 'اسم المشروع',
          value: 'Smart Places',
        ),
        buildAccountCard(
          icon: Icons.info_outline,
          title: 'فكرة المشروع',
          value:
              'تطبيق يعرض خريطة تفاعلية، وعند الضغط على أي مكان يعرض اسم الموقع والإحداثيات.',
        ),
        buildAccountCard(
          icon: Icons.phone_android,
          title: 'واجهة التطبيق',
          value: 'Flutter Web',
        ),
        buildAccountCard(
          icon: Icons.storage_outlined,
          title: 'الخادم',
          value: 'Django API',
        ),
        buildAccountCard(
          icon: Icons.map_outlined,
          title: 'مصدر الخريطة',
          value: 'OpenStreetMap',
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
          icon: const Icon(Icons.logout),
          label: const Text('تسجيل خروج'),
        ),
      ],
    );
  }

  Widget buildInfoCard({
    required IconData icon,
    required String title,
    required String text,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: softAccentColor,
            child: Icon(icon, color: accentColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(text, style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAccountCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: softAccentColor,
            child: Icon(icon, color: accentColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(color: Color(0xff4b5563), height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MapPage extends StatelessWidget {
  const MapPage({
    super.key,
    required this.selectedPoint,
    required this.placeName,
    required this.loading,
    required this.onMapTap,
  });

  final LatLng? selectedPoint;
  final String placeName;
  final bool loading;
  final void Function(LatLng point) onMapTap;

  @override
  Widget build(BuildContext context) {
    const baghdad = LatLng(33.3152, 44.3661);

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'اكتشف معلومات أي مكان',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'اضغط على الخريطة وسيظهر اسم المكان والإحداثيات مباشرة.',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FlutterMap(
              options: MapOptions(
                initialCenter: baghdad,
                initialZoom: 13,
                onTap: (tapPosition, point) {
                  onMapTap(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.map_app',
                ),
                if (selectedPoint != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: selectedPoint!,
                        width: 48,
                        height: 48,
                        child: const Icon(
                          Icons.location_pin,
                          color: primaryColor,
                          size: 46,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        ResultPanel(
          selectedPoint: selectedPoint,
          placeName: placeName,
          loading: loading,
        ),
      ],
    );
  }
}

class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.selectedPoint,
    required this.placeName,
    required this.loading,
  });

  final LatLng? selectedPoint;
  final String placeName;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (loading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              const Icon(Icons.place_outlined, color: accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  placeName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (selectedPoint != null) ...[
            const SizedBox(height: 12),
            Text('Latitude: ${selectedPoint!.latitude}'),
            Text('Longitude: ${selectedPoint!.longitude}'),
          ],
        ],
      ),
    );
  }
}
