import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/user/health_bloc.dart';

class GeneticTab extends StatefulWidget {
  final String uid;
  const GeneticTab({required this.uid, super.key});

  @override
  State<GeneticTab> createState() => _GeneticTabState();
}

class _GeneticTabState extends State<GeneticTab> {
  // الهوية اللونية للتبويبة (بنفسجي هادئ مع الهوية الأساسية)
  final Color geneticColor = const Color(0xFF9C27B0);
  final Color primaryColor = const Color(0xFFC08261);

  final gAgeCtrl = TextEditingController();
  final hbCtrl = TextEditingController();
  final fetalHbCtrl = TextEditingController();
  final sweatCtrl = TextEditingController();
  final sickleCtrl = TextEditingController();
  int familyHistory = 0;
  bool isGuest = false;

  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  Future<void> _checkUserStatus() async {
    final doc = await FirebaseFirestore.instance
        .collection('PregnantWomen')
        .doc(widget.uid)
        .get();
    if (doc.exists) {
      setState(() {
        isGuest = doc.data()?['isGuest'] ?? false;
      });
    }
  }
  @override
  void dispose() {
    gAgeCtrl.dispose();
    hbCtrl.dispose();
    fetalHbCtrl.dispose();
    sweatCtrl.dispose();
    sickleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF7), // نفس الخلفية الموحدة
      body: _buildList('Genetic_Analysis'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isGuest
            ? () => _showGuestRestrictionAlert(context) // دالة التنبيه
            : () => _showSheet(context),
        label: Text(
          isGuest ? "ميزة مقيدة" : "فحص وراثي جديد",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        icon: Icon(isGuest ? Icons.lock_outline : Icons.biotech_rounded),
        backgroundColor: isGuest ? Colors.grey : geneticColor,
      ),
    );
  }

  Widget _buildList(String type) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('PregnantWomen')
          .doc(widget.uid)
          .collection('HealthRecords')
          .where('type', isEqualTo: type)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          // داخل دالة _buildList في حالة عدم وجود بيانات (if snapshot.data!.docs.isEmpty)
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                      isGuest ? Icons.lock_person_outlined : Icons.biotech_outlined,
                      size: 80,
                      color: geneticColor.withOpacity(0.2)
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isGuest
                        ? "سجل التحليلات الوراثية متاح فقط بعد إكمال ملفك الطبي"
                        : "لا توجد سجلات تحليل وراثي بعد",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: geneticColor.withOpacity(0.1)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: CircleAvatar(
                  backgroundColor: geneticColor.withOpacity(0.1),
                  child: Icon(Icons.coronavirus, color: geneticColor),
                ),
                title: Text(
                  data['diagnosis_ar'] ?? "تحليل وراثي",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text("نسبة الثقة: ${data['confidence'] ?? '100%'}"),
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
                onTap: () {
                  // يمكن إضافة عرض تفاصيل التحليل هنا
                },
              ),
            );
          },
        );
      },
    );
  }

  void _showSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSt) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 20),
                Text("بيانات المختبر الوراثي", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: geneticColor)),
                const SizedBox(height: 20),

                _buildModernField(gAgeCtrl, "العمر وقت الفحص", Icons.calendar_today),

                Row(
                  children: [
                    Expanded(child: _buildModernField(hbCtrl, "الهيموغلوبين", Icons.bloodtype)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildModernField(fetalHbCtrl, "HbF (جنيني)", Icons.baby_changing_station)),
                  ],
                ),

                Row(
                  children: [
                    Expanded(child: _buildModernField(sickleCtrl, "الخلايا المنجلية %", Icons.shutter_speed)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildModernField(sweatCtrl, "كلوريد العرق", Icons.water_drop)),
                  ],
                ),

                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: geneticColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: SwitchListTile(
                    title: const Text("هل يوجد تاريخ عائلي للمرض؟", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    value: familyHistory == 1,
                    activeColor: geneticColor,
                    onChanged: (v) => setSt(() => familyHistory = v ? 1 : 0),
                  ),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: geneticColor,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    if ([gAgeCtrl, hbCtrl, fetalHbCtrl, sweatCtrl, sickleCtrl].any((c) => c.text.isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("يرجى إكمال جميع البيانات المخبرية"), behavior: SnackBarBehavior.floating)
                      );
                      return;
                    }

                    context.read<HealthBloc>().add(OnAddGeneticRecord(
                      age: int.parse(gAgeCtrl.text),
                      familyHistory: familyHistory,
                      hemoglobin: double.parse(hbCtrl.text),
                      fetalHemoglobin: double.parse(fetalHbCtrl.text),
                      sweatChloride: double.parse(sweatCtrl.text),
                      sickledRbcPercent: double.parse(sickleCtrl.text),
                    ));
                    Navigator.pop(context);
                  },
                  child: const Text("تحليل النتيجة ذكياً", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: geneticColor, size: 20),
          labelText: label,
          labelStyle: TextStyle(fontSize: 13, color: Colors.grey[600]),
          filled: true,
          fillColor: geneticColor.withOpacity(0.03),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: geneticColor, width: 1)),
        ),
      ),
    );
  }
  void _showGuestRestrictionAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.analytics_outlined, color: geneticColor),
            const SizedBox(width: 10),
            const Text("التحليل الوراثي"),
          ],
        ),
        content: const Text(
          "هذه الميزة مخصصة للمشتركين المسجلين فقط. يرجى إكمال ملفك الطبي لإتاحة تحليل الأمراض الوراثية عبر الذكاء الاصطناعي.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("لاحقاً", style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: geneticColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              // يمكنك توجيهه لصفحة البروفايل لإكمال البيانات
            },
            child: const Text("إكمال البيانات الآن", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}