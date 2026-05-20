import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/user/baby_bloc.dart';
import '../../logic/user/growth_bloc.dart';
import '../../models/BabyModel.dart';

class GrowthTab extends StatelessWidget {
  final BabyModel baby;
  final List<GrowthRecord> records;

  const GrowthTab({
    super.key,
    required this.baby,
    required this.records,
  });

  // الهوية اللونية الموحدة
  final Color primaryColor = const Color(0xFFC08261); // الوردي المترب
  final Color secondaryColor = const Color(0xFF89CFF0); // أزرق للأولاد أو وردي للبنات

  @override
  Widget build(BuildContext context) {
    final last = records.isNotEmpty ? records.last : null;
    final Color accentColor = baby.gender == 'male' ? const Color(0xFF89CFF0) : const Color(0xFFF4C2C2);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // كروت البيانات السريعة
          Row(
            children: [
              _card("آخر وزن", "${last?.weight ?? '--'}", "كغ", Icons.monitor_weight_outlined, accentColor),
              const SizedBox(width: 15),
              _card("آخر طول", "${last?.height ?? '--'}", "سم", Icons.height_rounded, accentColor),
            ],
          ),

          const SizedBox(height: 35),

          // عنوان المخطط
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "منحنى نمو الوزن",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown),
              ),
              Icon(Icons.trending_up_rounded, color: accentColor),
            ],
          ),

          const SizedBox(height: 20),

          // المخطط البياني داخل حاوية أنيقة
          Container(
            height: 250,
            padding: const EdgeInsets.only(right: 20, top: 20, bottom: 10, left: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)],
            ),
            child: _chart(accentColor),
          ),

          const SizedBox(height: 40),

          // زر الإضافة
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _addRecord(context, accentColor),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text("تحديث بيانات النمو", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, String value, String unit, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(width: 4),
                Text(unit, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chart(Color accentColor) {
    if (records.isEmpty) {
      return const Center(child: Text("لا توجد سجلات نمو لعرض المخطط"));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[100], strokeWidth: 1)),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: records.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.weight)).toList(),
            isCurved: true,
            color: accentColor,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: FlDotData(show: true, getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(radius: 4, color: Colors.white, strokeWidth: 3, strokeColor: accentColor)),
            belowBarData: BarAreaData(show: true, color: accentColor.withOpacity(0.1)),
          )
        ],
      ),
    );
  }

  void _addRecord(BuildContext context, Color accentColor) {
    final weight = TextEditingController();
    final height = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Row(
            children: [
              Icon(Icons.edit_note_rounded, color: accentColor),
              const SizedBox(width: 10),
              const Text("قياس جديد", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weight,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "الوزن الحالي (كغ)",
                  prefixIcon: Icon(Icons.monitor_weight_outlined, color: accentColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: height,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "الطول الحالي (سم)",
                  prefixIcon: Icon(Icons.height_rounded, color: accentColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("إلغاء", style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () {
                if (weight.text.isEmpty || height.text.isEmpty) return;
                final record = GrowthRecord(
                  id: '',
                  date: DateTime.now(),
                  weight: double.parse(weight.text),
                  height: double.parse(height.text),
                );
                context.read<GrowthBloc>().add(AddGrowthRecordEvent(baby.id, record));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("حفظ البيانات", style: TextStyle(color: Colors.white)),
            )
          ],
        );
      },
    );
  }
}