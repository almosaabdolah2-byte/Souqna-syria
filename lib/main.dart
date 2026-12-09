import 'package:flutter/material.dart';
void main() => runApp(const SouqnaApp());
const green = Color(0xFF16834A);

class SouqnaApp extends StatelessWidget {
  const SouqnaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'سوقنا',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: green), scaffoldBackgroundColor: const Color(0xFFF7F9F7)),
    home: const HomePage(),
  );
}
class Listing {
  final String title, price, location, category;
  final IconData icon;
  const Listing(this.title, this.price, this.location, this.category, this.icon);
}
const listings = <Listing>[
  Listing('هاتف سامسونغ بحالة جيدة', '1,500,000 ل.س', 'الرقة', 'إلكترونيات', Icons.phone_android),
  Listing('غرفة نوم مستعملة', '2,800,000 ل.س', 'تل أبيض', 'أثاث', Icons.bed),
  Listing('دراجة هوائية', '850,000 ل.س', 'الرقة', 'مركبات', Icons.pedal_bike),
  Listing('غسالة أوتوماتيك', '2,200,000 ل.س', 'الطبقة', 'منزل', Icons.local_laundry_service),
];
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  final search = TextEditingController();
  String category = 'الكل';
  int tab = 0;
  final favorites = <int>{};
  final categories = const ['الكل', 'إلكترونيات', 'أثاث', 'مركبات', 'منزل'];
  @override
  void dispose() { search.dispose(); super.dispose(); }
  void notice(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  @override
  Widget build(BuildContext context) {
    final shown = listings.asMap().entries.where((e) {
      final x = e.value;
      return (category == 'الكل' || x.category == category) &&
        (x.title.contains(search.text.trim()) || x.location.contains(search.text.trim())) &&
        (tab != 1 || favorites.contains(e.key));
    }).toList();
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(backgroundColor: green, foregroundColor: Colors.white,
        title: const Row(children: [Icon(Icons.storefront), SizedBox(width: 8), Text('سوقنا', style: TextStyle(fontWeight: FontWeight.bold))]),
        actions: [IconButton(onPressed: () => notice('قسم الحساب قيد التجهيز'), icon: const Icon(Icons.person_outline))]),
      body: tab == 2 ? accountPage() : Column(children: [
        Container(color: green, padding: const EdgeInsets.fromLTRB(16, 4, 16, 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('اشترِ وبِع بسهولة في منطقتك', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: search, onChanged: (_) => setState(() {}), decoration: InputDecoration(
            hintText: 'ابحث عن منتج أو غرض...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
        ])),
        if (tab == 0) SizedBox(height: 58, child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), scrollDirection: Axis.horizontal,
          itemCount: categories.length, separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) => ChoiceChip(label: Text(categories[i]), selected: category == categories[i], onSelected: (_) => setState(() => category = categories[i])))),
        Expanded(child: shown.isEmpty ? const Center(child: Text('لا توجد إعلانات مطابقة حالياً')) : ListView(
          padding: const EdgeInsets.all(12), children: [
            const Padding(padding: EdgeInsets.only(bottom: 10), child: Text('أحدث الإعلانات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ...shown.map((e) => listingCard(e.key, e.value)),
          ])),
      ]),
      floatingActionButton: tab == 2 ? null : FloatingActionButton.extended(backgroundColor: green, foregroundColor: Colors.white,
        onPressed: () => notice('إضافة الإعلانات ستُفعّل بعد تجهيز التسجيل ومراجعة الإعلانات'),
        icon: const Icon(Icons.add), label: const Text('أضف إعلاناً')),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
        NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'المفضلة'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
      ]),
    ));
  }
  Widget listingCard(int index, Listing item) => Card(margin: const EdgeInsets.only(bottom: 12), clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(item: item, onContact: () => notice('سيتم تفعيل الاتصال والواتساب بعد ربط بيانات البائعين')))),
      child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        Container(width: 82, height: 82, decoration: BoxDecoration(color: const Color(0xFFE7F3EB), borderRadius: BorderRadius.circular(12)), child: Icon(item.icon, size: 42, color: green)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6), Text(item.price, style: const TextStyle(color: green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5), Text(item.location, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ])),
        IconButton(onPressed: () => setState(() { if (!favorites.add(index)) favorites.remove(index); }),
          icon: Icon(favorites.contains(index) ? Icons.favorite : Icons.favorite_border, color: favorites.contains(index) ? Colors.red : Colors.grey)),
      ]))));
  Widget accountPage() => const Center(child: Padding(padding: EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.account_circle_outlined, size: 72, color: green), SizedBox(height: 12),
    Text('حسابك في سوقنا', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), SizedBox(height: 8),
    Text('التسجيل بالبريد الإلكتروني وكلمة المرور سيكون متاحاً بعد ربط نظام الحسابات.'),
    SizedBox(height: 8), Text('سوقنا — الرقة وريفها', style: TextStyle(color: green)),
  ])));
}
class DetailPage extends StatelessWidget {
  final Listing item;
  final VoidCallback onContact;
  const DetailPage({super.key, required this.item, required this.onContact});
  @override
  Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('تفاصيل الإعلان')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(height: 210, decoration: BoxDecoration(color: const Color(0xFFE7F3EB), borderRadius: BorderRadius.circular(18)), child: Icon(item.icon, size: 100, color: green)),
      const SizedBox(height: 20), Text(item.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10), Text(item.price, style: const TextStyle(fontSize: 20, color: green, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), Text('الموقع: ${item.location}'),
      const SizedBox(height: 8), Text('القسم: ${item.category}'), const Spacer(),
      FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.all(14)),
        onPressed: onContact, icon: const Icon(Icons.chat), label: const Text('تواصل مع البائع')),
    ]))));
}
