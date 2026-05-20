import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'documents_tab.dart';
import 'genetic_tab.dart';
import 'maternal_tab.dart';


class HealthView extends StatefulWidget {
  const HealthView({super.key});

  @override
  State<HealthView> createState() => _HealthViewState();
}

class _HealthViewState extends State<HealthView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Color primaryColor = const Color(0xFFC08261); // الوردي المترب المعتمد

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text("سجلي الصحي الذكي",
            style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primaryColor,
          labelColor: primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: "صحة الأم"),
            Tab(text: "التحليل الوراثي"),
            Tab(text: "الفحوصات"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          MaternalTab(uid: uid),
          GeneticTab(uid: uid,),
          DocumentsTab(uid:uid),
        ],
      ),
    );
  }
}