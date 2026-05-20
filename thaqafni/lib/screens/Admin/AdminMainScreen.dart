import 'package:flutter/material.dart';
import 'AccountsManagementPage.dart';
import 'AdminProfileView.dart';
import 'ContentManagementPage.dart';



class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  _AdminMainScreenState createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;

  // القوائم التي سينتقل بينها الأدمن
  final List<Widget> _pages = [
    AccountsManagementPage(),
    ContentManagementPage(),
    AdminProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.teal, // لون احترافي يتناسب مع التطبيقات الصحية
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'الحسابات'),
          BottomNavigationBarItem(icon: Icon(Icons.article), label: 'المحتوى'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الملف الشخصي'),
        ],
      ),
    );
  }
}