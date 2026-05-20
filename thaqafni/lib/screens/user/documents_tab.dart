import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/user/health_bloc.dart';

class DocumentsTab extends StatefulWidget {
  final String uid;
  const DocumentsTab({required this.uid, super.key});

  @override
  State<DocumentsTab> createState() => _DocumentsTabState();
}

class _DocumentsTabState extends State<DocumentsTab> {
  File? _selectedFile;
  final noteCtrl = TextEditingController();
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

  Future<void> _pickFile(StateSetter setSt) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70, // لتقليل حجم الصورة وتسريع الرفع
    );
    if (picked != null) setSt(() => _selectedFile = File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HealthBloc, HealthState>(
      listener: (context, state) {
        if (state is HealthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("تم رفع المستند وتحديث الأرشيف")),
          );
        }
        if (state is HealthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        // إظهار مؤشر تحميل علوي عند الرفع
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: BlocBuilder<HealthBloc, HealthState>(
            builder: (context, state) {
              if (state is HealthLoading) {
                return const LinearProgressIndicator(backgroundColor: Colors.white);
              }
              return const SizedBox();
            },
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('PregnantWomen')
              .doc(widget.uid)
              .collection('HealthRecords')
              .where('type', isEqualTo: 'Medical_Document')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyState();
            }

            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // عرض صورتين في كل سطر بشكل احترافي
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.8,
              ),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                return _buildDocumentCard(data);
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: isGuest
              ? () => _showGuestRestrictionAlert(context)
              : () => _showUploadSheet(context),
          label: Text(
            isGuest ? "أرشيف مقيد" : "أرشفة فحص جديد",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          icon: Icon(isGuest ? Icons.lock_outline : Icons.add_photo_alternate),
          backgroundColor: isGuest ? Colors.grey : const Color(0xFF6A11CB),
        ),
      ),
    );
  }


  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                isGuest ? Icons.cloud_off_outlined : Icons.folder_open,
                size: 80,
                color: Colors.grey.shade300
            ),
            const SizedBox(height: 20),
            Text(
              isGuest
                  ? "ميزة الأرشفة السحابية متاحة فقط للمشتركات المسجلات لحفظ فحوصاتهن الطبية بأمان."
                  : "الأرشيف فارغ حالياً",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 15),
            ),
            if (isGuest) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () {
                  // توجيه لصفحة البروفايل أو التسجيل
                },
                child: const Text("إنشاء حساب لحفظ مستنداتك"),
              )
            ]
          ],
        ),
      ),
    );
  }


  Widget _buildDocumentCard(Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () => _viewDocument(data['fileUrl'], data['note']),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(
                data['fileUrl'],
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                data['note'] ?? "فحص طبي",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadSheet(BuildContext context) {
    _selectedFile = null;
    noteCtrl.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSt) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              const Text("إضافة مستند للأرشيف", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => _pickFile(setSt),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1.5,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: _selectedFile == null
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Icon(Icons.add_a_photo, size: 40, color: Colors.blue), Text("اضغط لاختيار صورة الفحص")],
                  )
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(_selectedFile!, fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: noteCtrl,
                decoration: InputDecoration(
                  labelText: "عنوان الفحص (مثلاً: سونار الشهر الثالث)",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A11CB),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _selectedFile == null
                      ? null
                      : () {
                    context.read<HealthBloc>().add(OnUploadOnlyDocument(file: _selectedFile!, note: noteCtrl.text));
                    Navigator.pop(context);
                  },
                  child: const Text("بدء الرفع والحفظ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewDocument(String url, String? note) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dismiss",
      pageBuilder: (context, animation, secondaryAnimation) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white), title: Text(note ?? "عرض المستند", style: const TextStyle(color: Colors.white))),
        body: Center(child: InteractiveViewer(child: Image.network(url))), // يسمح بعمل Zoom للصورة
      ),
    );
  }
  void _showGuestRestrictionAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.cloud_upload_outlined, color: Color(0xFF6A11CB)),
            const SizedBox(width: 10),
            const Text("أرشفة المستندات"),
          ],
        ),
        content: const Text(
          "لحماية بياناتك الطبية وتنظيم أرشيفك الخاص، يرجى إكمال تسجيل حسابك أولاً.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("فهمت"),
          ),
        ],
      ),
    );
  }
}