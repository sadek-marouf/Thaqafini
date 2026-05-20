import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../logic/user/consultation_bloc.dart';
import '../../models/ConsultationModel.dart';
import '../../repositories/consultation_repo.dart';

// شاشة الطبيب الرئيسية
class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  late final String doctorId;

  // الألوان الرسمية المعتمدة
  final Color doctorPrimary = const Color(0xFF2C3E50);
  final Color doctorSecondary = const Color(0xFF5D6D7E);
  final Color doctorBg = const Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    doctorId = FirebaseAuth.instance.currentUser?.uid ?? "";
    context.read<ConsultationBloc>().add(WatchConsultations(doctorId, isDoctor: true));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConsultationBloc, ConsultationState>(
      listener: (context, state) {
        if (state is ConsultationError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error)));
        }
      },
      child: Scaffold(
        backgroundColor: doctorBg,
        appBar: AppBar(
          title: const Text("لوحة الاستشارات",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
          centerTitle: true,
          backgroundColor: doctorPrimary,
          elevation: 0,
        ),
        body: BlocBuilder<ConsultationBloc, ConsultationState>(
          buildWhen: (previous, current) =>
          current is ConsultationLoaded || current is ConsultationLoading,
          builder: (context, state) {
            if (state is ConsultationLoading) {
              return Center(child: CircularProgressIndicator(color: doctorPrimary));
            }

            if (state is ConsultationLoaded) {
              if (state.consultations.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                itemCount: state.consultations.length,
                itemBuilder: (context, index) =>
                    _buildConsultationCard(state.consultations[index]),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline_rounded, size: 80, color: doctorSecondary.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text("لا توجد استشارات واردة", style: TextStyle(color: doctorSecondary, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildConsultationCard(ConsultationModel item) {
    // تحديد ما إذا كانت الاستشارة جديدة (لم يرد عليها الطبيب بعد)
    bool hasNew = item.status == 'pending';
    // التحقق من حالة التقييم
    bool isRated = item.isRated;
    double ratingValue = item.rating ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: Stack(
          alignment: Alignment.topRight,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: doctorPrimary.withOpacity(0.1),
              child: Icon(Icons.person_outline_rounded, color: doctorPrimary, size: 28),
            ),
            if (hasNew)
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
              ),
          ],
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                item.prName,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: doctorPrimary,
                    fontSize: 16
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // عرض النجوم إذا تم التقييم
            if (isRated) _buildRatingStars(ratingValue),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 14, color: doctorSecondary),
                  const SizedBox(width: 4),
                  Text(
                    "آخر تحديث: ${DateFormat('jm').format(item.timestamp)}",
                    style: TextStyle(color: doctorSecondary, fontSize: 12),
                  ),
                ],
              ),
              if (isRated)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 14, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        "تم تقييمك بـ $ratingValue من 5",
                        style: const TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w600
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: doctorSecondary.withOpacity(0.5)
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DoctorChatScreen(
                conId: item.conId!,
                patientId: item.prId
            ),
          ),
        ),
      ),
    );
  }

// دالة مساعدة لرسم النجوم (Rating Stars)
  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating.floor()
              ? Icons.star_rounded
              : (rating - index >= 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
          color: Colors.amber,
          size: 18,
        );
      }),
    );
  }
}
///////////////////////////////////////////////////////////
/// شاشة الدردشة
///////////////////////////////////////////////////////////



class DoctorChatScreen extends StatefulWidget {
  final String conId;
  final String patientId;

  const DoctorChatScreen({super.key, required this.conId, required this.patientId});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final TextEditingController _controller = TextEditingController();

  // الألوان المهنية المعتمدة
  final Color doctorPrimary = const Color(0xFF2C3E50);
  final Color doctorSecondary = const Color(0xFF5D6D7E);
  final Color chatBg = const Color(0xFFF4F7F9);

  ConsultationModel? currentConsultation;

  // حالة نشاط الطبيب
  bool _isActive = true;
  bool _isLoadingStatus = true;

  @override
  void initState() {
    super.initState();
    _checkDoctorStatus();
  }

  // التحقق من حالة الطبيب عند دخول الشاشة
  Future<void> _checkDoctorStatus() async {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final active = await context.read<ConsultationRepository>().isDoctorActive(uid);
      if (mounted) {
        setState(() {
          _isActive = active;
          _isLoadingStatus = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConsultationBloc, ConsultationState>(
      listener: (context, state) {
        if (state is PatientSummaryLoading) {
          showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => Center(child: CircularProgressIndicator(color: doctorPrimary)));
        }

        if (state is PatientSummaryLoaded) {
          Navigator.pop(context);
          _showPatientDetailsSheet(context, state.summary);
        }

        if (state is ConsultationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: chatBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: doctorPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            "المحادثة الطبية",
            style: TextStyle(color: doctorPrimary, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.badge_outlined, color: doctorPrimary),
              onPressed: () {
                context.read<ConsultationBloc>().add(FetchPatientSummary(widget.patientId));
              },
            )
          ],
        ),
        body: Column(
          children: [
            // 1. عرض التقييم إذا وجد
            _buildRatingBanner(),

            // 2. قائمة الرسائل
            Expanded(
              child: BlocBuilder<ConsultationBloc, ConsultationState>(
                builder: (context, state) {
                  if (state is ConsultationLoaded) {
                    currentConsultation = state.consultations
                        .firstWhere((e) => e.conId == widget.conId);
                  }

                  if (currentConsultation == null) {
                    return Center(child: CircularProgressIndicator(color: doctorPrimary));
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                    itemCount: currentConsultation!.messages.length,
                    itemBuilder: (context, index) {
                      final msg = currentConsultation!.messages.reversed.toList()[index];
                      return _buildBubble(msg);
                    },
                  );
                },
              ),
            ),

            // 3. منطقة الإدخال (تعتمد على حالة isActive)
            if (_isLoadingStatus)
              const LinearProgressIndicator()
            else
              _isActive ? _buildInput() : _buildDisabledInput(),
          ],
        ),
      ),
    );
  }

  // ويدجت عرض التقييم العلوي
  Widget _buildRatingBanner() {
    if (currentConsultation == null || !currentConsultation!.isRated) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      color: Colors.amber.withOpacity(0.1),
      child: Row(
        children: [
          const Icon(Icons.stars_rounded, color: Colors.amber, size: 20),
          const SizedBox(width: 10),
          const Text(
            "تم تقييمك بـ:",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          _buildRatingStars(currentConsultation!.rating ?? 0),
          const SizedBox(width: 5),
          Text("${currentConsultation!.rating}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
        ],
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          color: Colors.amber,
          size: 16,
        );
      }),
    );
  }

  Widget _buildBubble(Map<String, dynamic> msg) {
    bool isMe = msg['sender_role'] == 'doctor';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(14),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              color: isMe ? doctorPrimary : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 0),
                bottomRight: Radius.circular(isMe ? 0 : 16),
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (msg['image_url'] != null)
                  GestureDetector(
                    onTap: () => _showFullImage(context, msg['image_url']),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          msg['image_url'],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                Text(
                  msg['text'] ?? "",
                  style: TextStyle(
                    color: isMe ? Colors.white : Colors.black87,
                    fontSize: 14.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              DateFormat('jm').format((msg['timestamp'] as Timestamp).toDate()),
              style: TextStyle(fontSize: 10, color: doctorSecondary.withOpacity(0.6)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: EdgeInsets.only(
          left: 15, right: 15, top: 10,
          bottom: MediaQuery.of(context).padding.bottom + 10
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: chatBg,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: "اكتب ردك الطبي هنا...",
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            backgroundColor: doctorPrimary,
            radius: 22,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: () {
                if (_controller.text.isEmpty) return;
                context.read<ConsultationBloc>().add(
                  SendChatMessageEvent(
                      conId: widget.conId,
                      senderRole: 'doctor',
                      text: _controller.text,
                      receiverId: widget.patientId
                  ),
                );
                _controller.clear();
              },
            ),
          )
        ],
      ),
    );
  }

  // واجهة الإدخال المعطلة للطبيب غير النشط
  Widget _buildDisabledInput() {
    return Container(
      padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(context).padding.bottom + 20
      ),
      color: Colors.red.shade50,
      child: Row(
        children: [
          Icon(Icons.lock_clock_outlined, color: Colors.red.shade700),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "حسابك غير نشط حالياً، لا يمكنك إرسال ردود طبية. يرجى التواصل مع الإدارة.",
              style: TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showFullImage(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white)),
        body: Center(
          child: InteractiveViewer(child: Image.network(url)),
        ),
      ),
    );
  }

  // --- بقية الدوال (DetailsSheet, MealItem, etc.) تبقى كما هي في كودك الأصلي ---
  void _showPatientDetailsSheet(BuildContext context, Map<String, dynamic> data) {
    final List healthRecords = (data['records'] ?? []) as List;
    final List mealLogs = (data['meals'] ?? []) as List;
    final Map profile = (data['profile'] ?? {}) as Map;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, controller) {
            return ListView(
              controller: controller,
              padding: const EdgeInsets.all(25),
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 25),
                Text("ملف بيانات الحامل", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: doctorPrimary)),
                const Divider(height: 30),

                _buildDataRow("الوزن الحالي", "${profile['weight'] ?? '--'} كجم"),
                _buildDataRow("عدد الأطفال", "${profile['numberOfChildren'] ?? '0'}"),

                const SizedBox(height: 25),
                Text("آخر الفحوصات الطبية", style: TextStyle(fontWeight: FontWeight.bold, color: doctorSecondary)),
                const SizedBox(height: 10),

                if (healthRecords.isEmpty)
                  const Text("لا توجد سجلات", style: TextStyle(color: Colors.grey))
                else
                  ...healthRecords.map((r) {
                    Timestamp? ts = r['createdAt'];
                    String date = ts != null ? DateFormat('yyyy-MM-dd').format(ts.toDate()) : "--";
                    return _buildExpandableRecord(r, date);
                  }),

                const SizedBox(height: 25),
                Text("آخر الوجبات المسجلة", style: TextStyle(fontWeight: FontWeight.bold, color: doctorSecondary)),
                const SizedBox(height: 10),

                if (mealLogs.isEmpty)
                  const Text("لا توجد وجبات", style: TextStyle(color: Colors.grey))
                else
                  ...mealLogs.map((m) => _buildMealItem(m)),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildExpandableRecord(Map r, String date) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        title: Text("${r['type'] ?? 'فحص'}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        subtitle: Text("التاريخ: $date", style: const TextStyle(fontSize: 12)),
        childrenPadding: const EdgeInsets.all(15),
        children: [
          if (r['type'] == 'Maternal_Health') ...[
            _buildDataRow("الوزن", "${r['weight'] ?? '--'} كجم"),
            _buildDataRow("BMI", "${r['bmi'] ?? '--'}"),
            _buildDataRow("الضغط", "${r['systolic_bp'] ?? '--'}/${r['diastolic_bp'] ?? '--'}"),
          ] else if (r['type'] == 'Genetic_Analysis') ...[
            _buildDataRow("التشخيص", "${r['diagnosis_ar'] ?? '--'}"),
            _buildDataRow("الثقة", "${r['confidence'] ?? '--'}"),
          ]
        ],
      ),
    );
  }

  Widget _buildMealItem(Map m) {
    Timestamp? ts = m['createdAt'];
    String date = ts != null ? DateFormat('jm').format(ts.toDate()) : "--";
    bool safe = m['isSafe'] ?? true;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.circle, size: 10, color: safe ? Colors.green : Colors.red),
      title: Text(m['mealName'] ?? 'وجبة', style: const TextStyle(fontSize: 14)),
      subtitle: Text(date, style: const TextStyle(fontSize: 11)),
      trailing: Text("${m['calories'] ?? '--'} سعرة", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: doctorSecondary, fontSize: 13)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: doctorPrimary, fontSize: 13)),
        ],
      ),
    );
  }
}