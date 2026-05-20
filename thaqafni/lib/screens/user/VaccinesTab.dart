import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../controller/NotificationService.dart';
import '../../logic/user/vaccine_bloc.dart';
import '../../models/VaccineModel.dart';

class VaccinesTab extends StatefulWidget {
  final String babyId;

  const VaccinesTab({super.key, required this.babyId});

  @override
  State<VaccinesTab> createState() => _VaccinesTabState();
}

class _VaccinesTabState extends State<VaccinesTab> {
  final Color primaryColor = const Color(0xFFC08261);
  final Color accentColor = const Color(0xFF64B5F6);

  @override
  void initState() {
    super.initState();
    context.read<VaccineBloc>().add(WatchVaccinesEvent(widget.babyId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF7),
      body: BlocBuilder<VaccineBloc, VaccineState>(
        buildWhen: (previous, current) {
          // نجعل الشاشة تعيد بناء نفسها فقط في الحالات الأساسية
          // ونتجاهل حالات النجاح المؤقتة مثل VaccineAddedSuccess
          return current is VaccinesLoaded || current is VaccineLoading || current is VaccineError;
        },
        builder: (context, state) {
          if (state is VaccinesLoaded) {
            if (state.vaccines.isEmpty) return _buildEmptyState();
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.vaccines.length,
              itemBuilder: (context, index) => _buildVaccineCard(context, state.vaccines[index]),
            );
          }
          // سيعرض التحميل فقط في أول مرة يتم فيها فتح الشاشة
          return Center(child: CircularProgressIndicator(color: accentColor));
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addVaccine(context),
        backgroundColor: accentColor,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text("إضافة لقاح", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.vaccines_outlined, size: 80, color: accentColor.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text("لا توجد لقاحات مسجلة", style: TextStyle(color: Colors.grey[400], fontSize: 16)),
        ],
      ),
    );
  }

  // تم تحديث الكرت ليدعم الحذف
  Widget _buildVaccineCard(BuildContext context, VaccineModel vaccine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: accentColor.withOpacity(0.1),
                  child: Icon(Icons.vaccines_rounded, color: accentColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vaccine.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(vaccine.type, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),
                // زر الحذف
                IconButton(
                  onPressed: () => _confirmDelete(context, vaccine),
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                ),
              ],
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDateInfo("تاريخ الجرعة", vaccine.dateGiven, Colors.grey),
                _buildDateInfo("الجرعة القادمة", vaccine.nextDoseDate, Colors.redAccent, isBold: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ديالوج تأكيد الحذف
  void _confirmDelete(BuildContext context, VaccineModel vaccine) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("حذف اللقاح", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text("هل أنتِ متأكدة من حذف لقاح (${vaccine.name})؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("إلغاء", style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              // إرسال حدث الحذف للـ Bloc
              context.read<VaccineBloc>().add(DeleteVaccineEvent(
                babyId: widget.babyId,
                vaccineId: vaccine.id!,
              ));
              Navigator.pop(context);
            },
            child: const Text("حذف", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildDateInfo(String label, DateTime date, Color color, {bool isBold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          DateFormat('yyyy-MM-dd').format(date),
          style: TextStyle(color: color, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 13),
        ),
      ],
    );
  }

  void _addVaccine(BuildContext context) {
    final name = TextEditingController();
    final type = TextEditingController();
    DateTime? dateGiven;
    DateTime? nextDose;
    TimeOfDay? givenTime;
    TimeOfDay? nextDoseTime;

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              title: const Text("إضافة لقاح جديد", style: TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: "اسم اللقاح",
                        prefixIcon: const Icon(Icons.drive_file_rename_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: type,
                      decoration: InputDecoration(
                        labelText: "نوع اللقاح",
                        prefixIcon: const Icon(Icons.category_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildPickerTile(
                      label: dateGiven == null ? "تاريخ الجرعة" : DateFormat('yyyy-MM-dd').format(dateGiven!),
                      icon: Icons.calendar_today,
                      onTap: () async {
                        final picked = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime.now(), initialDate: DateTime.now());
                        if (picked != null) setState(() => dateGiven = picked);
                      },
                    ),
                    _buildPickerTile(
                      label: givenTime == null ? "وقت الجرعة" : givenTime!.format(context),
                      icon: Icons.access_time,
                      onTap: () async {
                        final picked = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
                        if (picked != null) setState(() => givenTime = picked);
                      },
                    ),
                    const Divider(height: 30),
                    _buildPickerTile(
                      label: nextDose == null ? "تاريخ الجرعة القادمة" : DateFormat('yyyy-MM-dd').format(nextDose!),
                      icon: Icons.event_repeat,
                      onTap: () async {
                        final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime(2030), initialDate: DateTime.now());
                        if (picked != null) setState(() => nextDose = picked);
                      },
                    ),
                    _buildPickerTile(
                      label: nextDoseTime == null ? "وقت التذكير" : nextDoseTime!.format(context),
                      icon: Icons.notifications_active_outlined,
                      onTap: () async {
                        final picked = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
                        if (picked != null) setState(() => nextDoseTime = picked);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text("إلغاء", style: TextStyle(color: Colors.grey[600]))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: accentColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () {
                    if (name.text.isEmpty || type.text.isEmpty || dateGiven == null || nextDose == null || nextDoseTime == null) return;

                    final nextDoseDateTime = DateTime(nextDose!.year, nextDose!.month, nextDose!.day, nextDoseTime!.hour, nextDoseTime!.minute);

                    context.read<VaccineBloc>().add(AddVaccineEvent(
                      babyId: widget.babyId,
                      vaccine: VaccineModel(
                        id: '',
                        name: name.text,
                        type: type.text,
                        dateGiven: dateGiven!,
                        nextDoseDate: nextDoseDateTime,
                      ),
                      reminderDateTime: nextDoseDateTime,
                    ));
                    Navigator.pop(context);
                  },
                  child: const Text("حفظ", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPickerTile({required String label, required IconData icon, required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: accentColor, size: 22),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.arrow_drop_down, color: Colors.grey),
    );
  }
}