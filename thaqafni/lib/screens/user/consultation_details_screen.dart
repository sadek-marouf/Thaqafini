import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../logic/user/consultation_bloc.dart';
import '../../models/ConsultationModel.dart';
import '../../repositories/consultation_repo.dart';

class ConsultationDetailsScreen extends StatefulWidget {
  final ConsultationModel consultation;

  const ConsultationDetailsScreen({
    super.key,
    required this.consultation,
  });

  @override
  State<ConsultationDetailsScreen> createState() =>
      _ConsultationDetailsScreenState();
}

class _ConsultationDetailsScreenState extends State<ConsultationDetailsScreen> {
  final TextEditingController _controller = TextEditingController();
  final Color primaryColor = const Color(0xFFC08261); // الوردي المترب
  final Color doctorBubbleColor = const Color(0xFFF0F4F8); // أزرق باهت للطبيب
  final Color patientBubbleColor = const Color(0xFFF9EBE6); // وردي باهت للأم

  File? _chatImage;
  ConsultationModel? currentConsultation;

  // متغيرات حالة الطبيب
  bool _isDoctorActive = true;
  bool _isLoadingStatus = true;

  @override
  void initState() {
    super.initState();
    _checkDoctorStatus();
  }

  // التحقق من حالة الطبيب عند الدخول للشاشة
  Future<void> _checkDoctorStatus() async {
    try {
      final active = await context
          .read<ConsultationRepository>()
          .isDoctorActive(widget.consultation.dId);
      if (mounted) {
        setState(() {
          _isDoctorActive = active;
          _isLoadingStatus = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingStatus = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF7),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("د. ${widget.consultation.dName}",
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            Text(
              _isLoadingStatus
                  ? "جاري التحقق..."
                  : (_isDoctorActive ? "" : "غير متاح حالياً"),
              style: TextStyle(
                fontSize: 11,
                color: _isDoctorActive ? Colors.green : Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          BlocBuilder<ConsultationBloc, ConsultationState>(
            builder: (context, state) {
              if (state is ConsultationLoaded) {
                final current = state.consultations.firstWhere(
                      (e) => e.conId == widget.consultation.conId,
                  orElse: () => widget.consultation,
                );

                if (current.status == 'answered' && !current.isRated) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: TextButton.icon(
                      onPressed: () => _showRatingDialog(context, current),
                      icon: const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 24),
                      label: const Text(
                        "تقييم",
                        style: TextStyle(
                            color: Colors.amber, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ConsultationBloc, ConsultationState>(
              builder: (context, state) {
                if (state is ConsultationLoaded) {
                  currentConsultation = state.consultations.firstWhere(
                        (e) => e.conId == widget.consultation.conId,
                    orElse: () => widget.consultation,
                  );
                }

                if (currentConsultation == null) {
                  return Center(
                      child: CircularProgressIndicator(color: primaryColor));
                }

                final messages = currentConsultation!.messages;
                final reversedMessages = messages.reversed.toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = reversedMessages[index];
                    bool isPatient = msg['sender_role'] == 'patient';
                    return _buildChatBubble(msg, isPatient);
                  },
                );
              },
            ),
          ),
          if (_chatImage != null) _buildImagePreview(),

          // منطق عرض منطقة الإدخال بناءً على حالة الطبيب
          _isLoadingStatus
              ? const LinearProgressIndicator(minHeight: 2)
              : (_isDoctorActive ? _buildInputArea() : _buildBlockedInputArea()),
        ],
      ),
    );
  }

  // واجهة الإدخال المعطلة (عندما يكون الطبيب غير نشط)
  Widget _buildBlockedInputArea() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 15,
          bottom: MediaQuery.of(context).padding.bottom + 15),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border(top: BorderSide(color: Colors.orange.shade100)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Colors.orange.shade800),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "نعتذر، الطبيب غير متاح حالياً لاستقبال الرسائل. يمكنكِ العودة لاحقاً.",
              style: TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(_chatImage!,
                height: 60, width: 60, fit: BoxFit.cover),
          ),
          const SizedBox(width: 15),
          const Text("صورة مرفقة...",
              style: TextStyle(fontSize: 13, color: Colors.grey)),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.cancel_rounded, color: Colors.redAccent),
            onPressed: () => setState(() => _chatImage = null),
          )
        ],
      ),
    );
  }

  Widget _buildChatBubble(Map<String, dynamic> msg, bool isPatient) {
    return Align(
      alignment: isPatient ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        constraints:
        BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isPatient ? patientBubbleColor : doctorBubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isPatient ? 18 : 0),
            bottomRight: Radius.circular(isPatient ? 0 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg['image_url'] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(msg['image_url'], fit: BoxFit.cover),
                ),
              ),
            Text(
              msg['text'] ?? "",
              style: TextStyle(
                  color: Colors.black.withOpacity(0.8),
                  fontSize: 14.5,
                  height: 1.4),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (msg['timestamp'] != null)
                  Text(
                    DateFormat('jm').format((msg['timestamp'] as Timestamp).toDate()),
                    style: TextStyle(
                        fontSize: 9, color: Colors.grey.withOpacity(0.8)),
                  ),
                if (isPatient) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.done_all_rounded,
                      size: 12, color: primaryColor.withOpacity(0.5)),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
          left: 10,
          right: 10,
          top: 10,
          bottom: MediaQuery.of(context).padding.bottom + 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2))
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.add_photo_alternate_rounded,
                color: primaryColor, size: 28),
            onPressed: () async {
              final img = await _pickImage();
              if (img != null) setState(() => _chatImage = img);
            },
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: "اكتبي رسالتكِ هنا...",
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: primaryColor,
            radius: 22,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: () {
                if (_controller.text.isEmpty && _chatImage == null) return;
                context.read<ConsultationBloc>().add(
                  SendChatMessageEvent(
                      conId: widget.consultation.conId!,
                      senderRole: 'patient',
                      text: _controller.text,
                      imageFile: _chatImage,
                      receiverId: widget.consultation.dId),
                );
                _controller.clear();
                setState(() => _chatImage = null);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(BuildContext context, ConsultationModel item) {
    double selectedRating = 3.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Icon(Icons.rate_review_outlined, size: 40, color: primaryColor),
            const SizedBox(height: 10),
            const Text(
              "كيف كانت تجربتكِ؟",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "تقييمك للطبيب د. ${item.dName} يساعد الأمهات الأخريات ويطور جودة الخدمة.",
              textAlign: TextAlign.center,
              style:
              const TextStyle(fontSize: 13, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 25),
            RatingBar.builder(
              initialRating: 3,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemPadding: const EdgeInsets.symmetric(horizontal: 3.0),
              itemBuilder: (context, _) => const Icon(
                Icons.star_rounded,
                color: Colors.amber,
              ),
              onRatingUpdate: (rating) {
                selectedRating = rating;
              },
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: Colors.grey),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("ليس الآن",
                      style: TextStyle(color: Colors.grey)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    context.read<ConsultationBloc>().add(
                        RateDoctorEvent(item.conId!, item.dId, selectedRating));
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("شكراً لتقييمكِ!"),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text("إرسال",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<File?> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 70);
    return pickedFile != null ? File(pickedFile.path) : null;
  }
}