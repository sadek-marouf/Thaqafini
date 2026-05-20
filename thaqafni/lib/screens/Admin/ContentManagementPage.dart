import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'AdviceAdminPage.dart';
import 'DietaryPlansAdminPage.dart';
import 'ExercisesAdminPage.dart';
import 'PregnancyAdminPage.dart';

class ContentManagementPage extends StatelessWidget {
  const ContentManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إدارة المحتوى الصحي"),
        backgroundColor: Colors.teal,
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        children: [

          _contentCard(
            context,
            title: "الخطط الغذائية",
            icon: Icons.restaurant,
            page: const DietaryPlansAdminPage(),
          ),

          _contentCard(
            context,
            title: "التمارين",
            icon: Icons.fitness_center,
            page: const ExercisesAdminPage(),
          ),

          _contentCard(
            context,
            title: "نصائح التحفيز",
            icon: Icons.lightbulb,
            page: AdviceAdminPage(), // لاحقاً
          ),

          _contentCard(
            context,
            title: "مراحل الحمل",
            icon: Icons.pregnant_woman,
            page: PregnancyAdminPage(),
          ),
        ],
      ),
    );
  }

  Widget _contentCard(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Widget page,
      }) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.teal),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}