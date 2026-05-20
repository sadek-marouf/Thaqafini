import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../logic/user/consultation_bloc.dart';
import '../../models/ConsultationModel.dart';
import '../../repositories/consultation_repo.dart';
import 'consultation_details_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ConsultationListScreen extends StatefulWidget {
  const ConsultationListScreen({super.key});

  @override
  State<ConsultationListScreen> createState() => _ConsultationListScreenState();
}

class _ConsultationListScreenState extends State<ConsultationListScreen> {
  // الألوان المعتمدة للهوية
  final Color primaryColor = const Color(0xFFC08261); // الوردي المترب
  final Color scaffoldBg = const Color(0xFFFDFCF7);

  bool isGuest = false; // متغير حالة الضيف

  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  // دالة التحقق من نوع المستخدم
  Future<void> _checkUserStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('PregnantWomen')
            .doc(user.uid)
            .get();
        if (mounted) {
          setState(() {
            isGuest = doc.data()?['isGuest'] ?? false;
          });
        }
      } catch (e) {
        debugPrint("Error fetching user status: $e");
      }
    }
  }

  Future<File?> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    context.read<ConsultationBloc>().add(WatchConsultations(user?.uid ?? ""));

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text("استشاراتي", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<ConsultationBloc, ConsultationState>(
        builder: (context, state) {
          if (state is ConsultationLoading) {
            return Center(child: CircularProgressIndicator(color: primaryColor));
          }

          if (state is ConsultationLoaded) {
            if (state.consultations.isEmpty) {
              return _buildEmptyState();
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: state.consultations.length,
              itemBuilder: (context, index) => _buildCard(context, state.consultations[index]),
            );
          }

          if (state is ConsultationOperationSuccess) {
            return Center(child: CircularProgressIndicator(color: primaryColor));
          }

          if (state is ConsultationError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, size: 60, color: Colors.red[200]),
                  const SizedBox(height: 16),
                  Text("حدث خطأ: ${state.error}"),
                  TextButton(
                    onPressed: () {
                      final user = FirebaseAuth.instance.currentUser;
                      context.read<ConsultationBloc>().add(WatchConsultations(user?.uid ?? ""));
                    },
                    child: const Text("إعادة المحاولة"),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: isGuest ? Colors.grey : primaryColor,
        onPressed: isGuest
            ? () => _showGuestRestrictionAlert(context)
            : () => _showAddSheet(context, user!),
        icon: Icon(isGuest ? Icons.lock_outline_rounded : Icons.add_comment_rounded, color: Colors.white),
        label: Text(
            isGuest ? "ميزة للمشتركين" : "استشارة جديدة",
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                isGuest ? Icons.verified_user_outlined : Icons.chat_bubble_outline_rounded,
                size: 80,
                color: primaryColor.withOpacity(0.2)
            ),
            const SizedBox(height: 16),
            Text(
              isGuest
                  ? "خدمة الاستشارات الطبية المباشرة متاحة فقط للعضوات المسجلات لضمان دقة التشخيص بناءً على ملفك الطبي."
                  : "لا توجد استشارات بعد",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  void _showGuestRestrictionAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("استشارة الطبيب"),
        content: const Text("للحصول على استشارة طبية دقيقة، يجب أن يكون لدى الطبيب وصول إلى بياناتك الصحية. يرجى إكمال تسجيلك لتفعيل هذه الميزة."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("لاحقاً")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            onPressed: () => Navigator.pop(context),
            child: const Text("إكمال الملف", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, ConsultationModel item) {
    final bool isAnswered = item.status == 'answered';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          item.messages.isNotEmpty ? item.messages.first['text'] ?? "" : "استشارة بدون نص",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person_pin_rounded, size: 14, color: primaryColor.withOpacity(0.6)),
                const SizedBox(width: 4),
                Text("د. ${item.dName}", style: TextStyle(color: Colors.grey[700])),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isAnswered ? Colors.green[50] : Colors.orange[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isAnswered ? 'تم الرد' : 'بانتظار الرد',
                    style: TextStyle(
                      color: isAnswered ? Colors.green[700] : Colors.orange[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (item.isRated)
                  RatingBarIndicator(
                    rating: item.rating ?? 0,
                    itemBuilder: (context, index) => const Icon(Icons.star, color: Colors.amber),
                    itemCount: 5,
                    itemSize: 16,
                  ),
              ],
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[300]),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ConsultationDetailsScreen(consultation: item)),
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context, User user) async {
    final List<Map<String, dynamic>> doctors = await context.read<ConsultationRepository>().getAllDoctors();
    String actualName = "مريضة";
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('PregnantWomen')
          .doc(user.uid)
          .get();

      if (userDoc.exists && userDoc.data() != null) {
        actualName = userDoc.data()?['name'] ?? userDoc.data()?['Name'] ?? "مريضة";
      }
    } catch (e) {
      debugPrint("Error fetching name: $e");
    }

    if (doctors.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("نعتذر، لا يوجد أطباء متاحون حالياً."),
            backgroundColor: primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
        );
      }
      return;
    }

    final controller = TextEditingController();
    File? selectedImage;
    String selectedDocId = doctors.first['uid'];
    String selectedDocName = doctors.first['Name'];

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              left: 20, right: 20, top: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                const Text("طلب استشارة طبية", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedDocId,
                      isExpanded: true,
                      items: doctors.map((d) => DropdownMenuItem<String>(
                        value: d['uid'] as String,
                        child: Row(
                          children: [
                            CircleAvatar(radius: 12, backgroundColor: primaryColor.withOpacity(0.1), child: Icon(Icons.person, size: 14, color: primaryColor)),
                            const SizedBox(width: 10),
                            Text(d['Name'] as String),
                            const Spacer(),
                            const Icon(Icons.star, color: Colors.amber, size: 14),
                            Text(" ${((d['rating'] ?? 0.0) as num).toDouble().toStringAsFixed(1)}", style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      )).toList(),
                      onChanged: (val) {
                        setModalState(() {
                          selectedDocId = val!;
                          selectedDocName = doctors.firstWhere((element) => element['uid'] == val)['Name'];
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 15),
                TextField(
                  controller: controller,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "اكتبي سؤالك هنا بوضوح...",
                    filled: true,
                    fillColor: scaffoldBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                ),

                const SizedBox(height: 15),
                if (selectedImage != null)
                  Center(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.file(selectedImage!, height: 120, width: double.infinity, fit: BoxFit.cover),
                        ),
                        Positioned(
                          right: 10, top: 10,
                          child: GestureDetector(
                            onTap: () => setModalState(() => selectedImage = null),
                            child: const CircleAvatar(backgroundColor: Colors.white, radius: 15, child: Icon(Icons.close, size: 18, color: Colors.red)),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () async {
                    final img = await _pickImage();
                    if (img != null) setModalState(() => selectedImage = img);
                  },
                  icon: Icon(Icons.add_photo_alternate_outlined, color: primaryColor),
                  label: Text("إرفاق ملفات طبية (تحليل/أشعة)", style: TextStyle(color: primaryColor)),
                ),

                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () {
                      if (controller.text.trim().isEmpty && selectedImage == null) return;
                      FocusScope.of(context).unfocus();
                      final newCon = ConsultationModel(
                        prId: user.uid,
                        prName: actualName,
                        dId: selectedDocId,
                        dName: selectedDocName,
                        messages: [{'sender_role': 'patient', 'text': controller.text.trim(), 'timestamp': DateTime.now()}],
                        status: 'pending',
                        timestamp: DateTime.now(),
                      );
                      context.read<ConsultationBloc>().add(SendConsultation(newCon, imageFile: selectedImage));
                      Navigator.of(context).pop();
                    },
                    child: const Text("إرسال الطلب الآن", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}