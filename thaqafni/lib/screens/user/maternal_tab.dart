import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../controller/PregnancyCalculator.dart';
import '../../logic/user/health_bloc.dart';

class MaternalTab extends StatefulWidget {
  final String uid;
  const MaternalTab({required this.uid, super.key});

  @override
  State<MaternalTab> createState() => _MaternalTabState();
}

class _MaternalTabState extends State<MaternalTab> {

  // الهوية اللونية المعتمدة
  final Color primaryColor = const Color(0xFFC08261);
  final Color secondaryColor = const Color(0xFFE2C799);

  final ageCtrl = TextEditingController();
  final sysCtrl = TextEditingController();
  final diaCtrl = TextEditingController();
  final bsCtrl = TextEditingController();
  final weightCtrl = TextEditingController();
  final heightCtrl = TextEditingController();
  final tempCtrl = TextEditingController(text: "37");
  final heartCtrl = TextEditingController(text: "80");
  final childrenCountCtrl = TextEditingController();
  final pregnancyDatesCtrl = TextEditingController();
  bool isGuest = false; // افتراضياً ليس ضيفاً

  @override
  void dispose() {
    ageCtrl.dispose();
    sysCtrl.dispose();
    diaCtrl.dispose();
    bsCtrl.dispose();
    weightCtrl.dispose();
    heightCtrl.dispose();
    tempCtrl.dispose();
    heartCtrl.dispose();
    childrenCountCtrl.dispose();
    pregnancyDatesCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  DateTime? _getLMP(Map<String, dynamic> data) {
    if (data['LMP'] != null && data['LMP'] is Timestamp) {
      return (data['LMP'] as Timestamp).toDate();
    }
    return null;
  }
  Future<void> _loadUserData() async {
    final doc = await FirebaseFirestore.instance.collection('PregnantWomen').doc(widget.uid).get();
    if (!doc.exists) return;
    final data = doc.data() ?? {};
    setState(() {
      isGuest = data['isGuest'] ?? false; // قراءة حالة الضيف
      weightCtrl.text = data['weight']?.toString() ?? "";
      ageCtrl.text = data['Age']?.toString() ?? "";
      childrenCountCtrl.text = data['numberOfChildren']?.toString() ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HealthBloc, HealthState>(
      listener: (context, state) {
        if (state is HealthLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );
        }
        if (state is HealthSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                "تم الحفظ بنجاح",
                style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
              ),
              backgroundColor: const Color(0xFFC08261),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              duration: const Duration(seconds: 3),
            ),
          );
        }
        if (state is HealthError) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            duration: const Duration(seconds: 3),));
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFDFCF7),
        appBar: AppBar(
          title: Text("متابعة صحة الأم", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('PregnantWomen').doc(widget.uid).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            var userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};
            bool isDataIncomplete = userData['weight'] == null || userData['numberOfChildren'] == null;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        if (isGuest)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: primaryColor, width: 1),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.stars, color: primaryColor),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    "أنتِ تتصفحين التطبيق كضيفة. يرجى إكمال تسجيلك للحصول على التحليلات الطبية.",
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (isDataIncomplete) _buildWarningCard(context, userData),
                        _buildHeaderDashboard(userData),
                        const SizedBox(height: 20),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text("سجل الفحوصات الأخيرة", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown)),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
                _buildList('Maternal_Health'),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: isGuest
              ? _showGuestWarning // إذا كان ضيفاً اظهر التنبيه
              : () => _showAnalysisSheet(context), // إذا مستخدمة عادية افتح التحليل
          label: Text(
              isGuest ? "ميزة مقيدة" : "تحليل طبي جديد",
              style: const TextStyle(fontWeight: FontWeight.bold)
          ),
          icon: Icon(isGuest ? Icons.lock_person_outlined : Icons.analytics_outlined),
          backgroundColor: isGuest ? Colors.grey : primaryColor, // تغيير اللون ليدل على التقييد
        ),
      ),
    );
  }

  Widget _buildHeaderDashboard(Map<String, dynamic> data) {
    final lmpDate = _getLMP(data);

    String dueDateString = "غير محدد";

    if (lmpDate != null) {
      final dueDate = PregnancyUtils.calculateDueDate(lmpDate);
      dueDateString = "${dueDate.day}/${dueDate.month}/${dueDate.year}";
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoTile("الوزن الحالي", "${data['weight'] ?? '--'} كجم", Icons.monitor_weight_outlined),
              _infoTile("عدد الأطفال", "${data['numberOfChildren'] ?? '--'}", Icons.child_care),
            ],
          ),
          const Divider(height: 30),
          _infoTile("تاريخ الولادة المتوقع", dueDateString, Icons.calendar_month_outlined),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: isGuest
                ? _showGuestWarning
                : () => _showUpdateInfoSheet(context),
            icon: const Icon(Icons.edit_note),
            label: const Text("تحديث المعلومات الأساسية"),
          ),
        ],
      ),
    );
  }

  // تحديث نافذة إدخال البيانات (حذف حقل التاريخ)
  void _showUpdateInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("تحديث البيانات الأساسية",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            const SizedBox(height: 20),

            _buildModernField(weightCtrl, "الوزن الحالي (كجم)", Icons.monitor_weight_outlined),
            _buildModernField(childrenCountCtrl, "عدد الأطفال", Icons.child_care),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: () {
                context.read<HealthBloc>().add(
                  OnUpdateProfile(
                    weight: double.tryParse(weightCtrl.text) ?? 0.0,
                    numberOfChildren:
                    int.tryParse(childrenCountCtrl.text) ?? 0,
                  ),
                );

                Navigator.pop(context);
              },
              child: const Text("حفظ"),
            ),
          ],
        ),
      ),
    );
  }
  Widget _infoTile(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: primaryColor, size: 28),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.brown)),
      ],
    );
  }

  Widget _buildWarningCard(BuildContext context, Map<String, dynamic> userData) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.orange),
          const SizedBox(width: 10),
          const Expanded(
            child: Text("يرجى إكمال بيانات الوزن وعدد الأطفال."),
          ),
          TextButton(
            onPressed: () => _showUpdateInfoSheet(context),
            child: const Text("إكمال"),
          ),
        ],
      ),
    );
  }

  Widget _buildList(String type) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('PregnantWomen').doc(widget.uid).collection('HealthRecords').where('type', isEqualTo: type).orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SliverToBoxAdapter(child: SizedBox());
        if (snapshot.data!.docs.isEmpty) return const SliverFillRemaining(child: Center(child: Text("لا توجد سجلات طبية")));

        return SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
            bool isHighRisk = data['status']?.toString().contains("عالي") == true;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: isHighRisk ? Colors.red.shade50 : Colors.green.shade50,
                  child: Icon(Icons.favorite, color: isHighRisk ? Colors.red : Colors.green, size: 20),
                ),
                title: Text("الحالة: ${data['status']}", style: TextStyle(fontWeight: FontWeight.bold, color: isHighRisk ? Colors.red.shade800 : Colors.green.shade800)),
                subtitle: Text(data['comparison'] ?? "فحص جديد"),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("💡 التوصية: ${data['recommendation']}", style: const TextStyle(fontWeight: FontWeight.w500)),
                        const Divider(height: 20),
                        Text("الضغط: ${data['systolic_bp']} / ${data['diastolic_bp']}"),
                        Text("مستوى السكر: ${data['blood_sugar']}"),
                        Text("BMI: ${data['bmi']}"),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }, childCount: snapshot.data!.docs.length),
        );
      },
    );
  }



  void _showAnalysisSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 20, right: 20, top: 25),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                Text("تحليل صحة الأم الذكي", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor)),
                const SizedBox(height: 20),
                _buildModernField(ageCtrl, "العمر", Icons.cake_outlined),
                Row(
                  children: [
                    Expanded(child: _buildModernField(sysCtrl, "الضغط العالي", Icons.favorite_border)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildModernField(diaCtrl, "الضغط المنخفض", Icons.monitor_heart)),
                  ],
                ),
                _buildModernField(bsCtrl, "سكر الدم", Icons.bloodtype_outlined),
                Row(
                  children: [
                    Expanded(child: _buildModernField(weightCtrl, "الوزن (كغ)", Icons.monitor_weight)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildModernField(heightCtrl, "الطول (سم)", Icons.height)),
                  ],
                ),

                Row(
                  children: [
                    Expanded(child: _buildModernField(tempCtrl, "الحرارة", Icons.thermostat)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildModernField(heartCtrl, "نبض القلب", Icons.favorite)),
                  ],
                ),
                const SizedBox(height: 25),
                GestureDetector(
                  onTap: () {
                    if (_validateAnalysisFields(context)) return;
                    context.read<HealthBloc>().add(OnAddRecord(
                      age: int.tryParse(ageCtrl.text) ?? 0,
                      systolic: int.tryParse(sysCtrl.text) ?? 0,
                      diastolic: int.tryParse(diaCtrl.text) ?? 0,
                      bs: double.tryParse(bsCtrl.text) ?? 0,
                      temp: double.tryParse(tempCtrl.text) ?? 37,
                      heartRate: int.tryParse(heartCtrl.text) ?? 80,
                      weight: double.tryParse(weightCtrl.text) ?? 0,
                      height: double.tryParse(heightCtrl.text) ?? 170,
                      numberOfChildren: int.tryParse(childrenCountCtrl.text) ?? 0,
                      pregnancyDates: pregnancyDatesCtrl.text,
                    ));
                    Navigator.pop(context);
                    _loadUserData();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [secondaryColor, primaryColor]),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: const Center(child: Text("إرسال للتحليل", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernField(TextEditingController controller, String label, IconData icon, {bool isNumber = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: primaryColor),
          labelText: label,
          filled: true,
          fillColor: primaryColor.withOpacity(0.05),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: primaryColor, width: 1.5)),
        ),
      ),
    );
  }

  bool _validateAnalysisFields(BuildContext context) {
    if (ageCtrl.text.isEmpty || sysCtrl.text.isEmpty || diaCtrl.text.isEmpty || bsCtrl.text.isEmpty || weightCtrl.text.isEmpty || heightCtrl.text.isEmpty || tempCtrl.text.isEmpty || heartCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("يرجى تعبئة جميع بيانات الفحص الطبي"), backgroundColor: Colors.red));
      return true;
    }
    try {
      double.parse(bsCtrl.text);
      double.parse(weightCtrl.text);
      double.parse(heightCtrl.text);
      double.parse(tempCtrl.text);
      int.parse(ageCtrl.text);
      int.parse(sysCtrl.text);
      int.parse(diaCtrl.text);
      int.parse(heartCtrl.text);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تأكد من إدخال أرقام صحيحة"), backgroundColor: Colors.red));
      return true;
    }
    return false;
  }
  void _showGuestWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.lock_outline, color: primaryColor),
            const SizedBox(width: 10),
            const Text("خاصية مقيدة"),
          ],
        ),
        content: const Text("عزيزتي، هذه الميزة (الفحص الطبي الذكي) تتطلب إنشاء حساب كامل وإدخال بياناتك الطبية الأساسية أولاً."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("حسناً", style: TextStyle(color: primaryColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/register'); // وجهه لإنشاء حساب كامل
            },
            child: const Text("إنشاء حساب", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
