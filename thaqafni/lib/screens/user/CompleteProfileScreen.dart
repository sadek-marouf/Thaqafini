import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // ستحتاجين إضافة حزمة intl في pubspec.yaml لتنسيق التاريخ

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _ageController = TextEditingController();
  DateTime? _selectedDate;
  bool _isLoading = false;

  // دالة اختيار التاريخ
  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025), // لا يمكن أن يكون الحمل بدأ قبل سنوات طويلة من الآن
      lastDate: DateTime.now(),
      locale: const Locale("ar", "SA"), // لدعم الواجهة العربية
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // دالة حفظ البيانات والانتقال للرئيسية
  Future<void> _saveData() async {
    if (_ageController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إكمال جميع البيانات")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('PregnantWomen').doc(uid).update({
        'Age': int.parse(_ageController.text),
        'LMP': _selectedDate, // تاريخ آخر دورة شهرية
        'isProfileComplete': true,
      });


      Navigator.pushReplacementNamed(context, '/pregnant_home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("خطأ في الحفظ: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF64B5F6), Color(0xFF1976D2)]),
        ),
        child: Center(
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 10,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, size: 50, color: Colors.blueAccent),
                  const SizedBox(height: 15),
                  const Text(
                    "خطوة واحدة تفصلنا!",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "نحتاج هذه المعلومات لنتمكن من حساب أسابيع حملك بدقة وتفعيل ميزات الذكاء الاصطناعي",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 30),

                  // حقل العمر
                  TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "العمر",
                      prefixIcon: const Icon(Icons.cake),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // حقل اختيار التاريخ
                  InkWell(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_month, color: Colors.blue),
                          const SizedBox(width: 10),
                          Text(
                            _selectedDate == null
                                ? "تاريخ آخر دورة شهرية"
                                : DateFormat('yyyy-MM-dd').format(_selectedDate!),
                            style: TextStyle(color: _selectedDate == null ? Colors.grey : Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  _isLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                    onPressed: _saveData,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text("ابدئي رحلتكِ الآن", style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}