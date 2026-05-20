import 'dart:async';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../models/ExerciseModel.dart';

class ExerciseTab extends StatelessWidget {
  final List<ExerciseModel> items;
  final String status; // حالة الخطر (مستقرة، متوسطة، خطرة)
  final bool isGuest;  // 👈 إضافة متغير حالة الضيف

  const ExerciseTab({
    required this.items,
    required this.status,
    this.isGuest = false, // 👈 القيمة الافتراضية
    super.key
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. الجزء العلوي: ملخص حالة نظام دعم القرار (يتغير حسب نوع المستخدم)
        _buildHealthStatusHeader(context),

        // 2. قائمة التمارين المفلترة
        Expanded(
          child: items.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildExerciseCard(context, item);
            },
          ),
        ),
      ],
    );
  }

  // رأس الصفحة يوضح ذكاء النظام في اختيار التمارين
  Widget _buildHealthStatusHeader(BuildContext context) {
    // الألوان الافتراضية للضيف أو حسب الحالة
    Color statusColor = isGuest
        ? const Color(0xFF8A9A5B) // الأخضر المريمي للضيف
        : (status.contains("خطرة") ? Colors.red : (status.contains("متوسطة") ? Colors.orange : Colors.teal));

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(isGuest ? Icons.auto_awesome : Icons.info_outline, color: statusColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isGuest
                  ? "عزيزتي الضيفة، هذه تمارين عامة وآمنة. للحصول على خطة رياضية مخصصة لحالتك الصحية، يرجى إكمال تسجيلك."
                  : "بناءً على حالتك الصحية ($status)، تم اختيار تمارين آمنة ومناسبة لكِ ولجنينكِ بعناية.",
              style: TextStyle(color: statusColor.withOpacity(0.9), fontSize: 13, fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(BuildContext context, ExerciseModel item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: (item.imageUrl.isNotEmpty)
              ? Image.network(
            item.imageUrl,
            width: 65, height: 65, fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
          )
              : _buildPlaceholderImage(),
        ),
        title: Text(item.nameAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text("${item.category} • ${item.duration} دقائق", style: TextStyle(color: Colors.grey[600], fontSize: 13)),

        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    item.imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50),
                  ),
                ),
                const SizedBox(height: 15),

                _buildInfoRow(Icons.check_circle_outline, "الفوائد:", item.benefitsAr, Colors.green),
                const SizedBox(height: 10),
                _buildInfoRow(Icons.warning_amber_rounded, "تحذير:", item.warningAr, Colors.orange),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isGuest ? Colors.grey : Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: isGuest
                            ? () => _showGuestRestrictedDialog(context)
                            : () => _startWorkoutTimer(context, item),
                        icon: Icon(isGuest ? Icons.lock_outline : Icons.play_arrow),
                        label: Text(isGuest ? "ميزة مقيدة" : "ابدأ الآن"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.teal.shade200),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        String? videoId = YoutubePlayer.convertUrlToId(item.videoUrl);
                        if (videoId != null) {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              contentPadding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              content: YoutubePlayerWidget(videoId: videoId),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("رابط الفيديو غير صالح")),
                          );
                        }
                      },
                      child: const Icon(Icons.videocam, color: Colors.teal),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  void _showGuestRestrictedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("مدربك الذكي الشخصي"),
        content: const Text("ميزة 'المؤقت الذكي' وتتبع أداء التمارين متاحة فقط بعد إكمال ملفك الصحي لضمان سلامتكِ وسلامة جنينكِ."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("لاحقاً")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            onPressed: () => Navigator.pop(context),
            child: const Text("إكمال الملف الآن", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 65, height: 65,
      decoration: BoxDecoration(color: Colors.teal.withOpacity(0.05)),
      child: Icon(Icons.fitness_center_rounded, color: Colors.teal.withOpacity(0.3), size: 30),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String content, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.5),
              children: [
                TextSpan(text: "$title ", style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: content),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bed_rounded, size: 80, color: Colors.grey[200]),
          const SizedBox(height: 16),
          const Text("لا توجد تمارين مخصصة حالياً.\nيرجى استشارة الطبيب.",
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  void _startWorkoutTimer(BuildContext context, ExerciseModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _TimerSheet(item: item),
    );
  }
}

// الكلاسات الفرعية ( _TimerSheet و YoutubePlayerWidget) تظل كما هي مع تحسينات بسيطة في التصميم
class _TimerSheet extends StatefulWidget {
  final ExerciseModel item;
  const _TimerSheet({required this.item});

  @override
  State<_TimerSheet> createState() => _TimerSheetState();
}

class _TimerSheetState extends State<_TimerSheet> {
  late Timer _timer;
  late int _remainingSeconds;
  bool _isRunning = true;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.item.duration * 60;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        if (mounted) setState(() => _remainingSeconds--);
      } else {
        _timer.cancel();
        _showCompletionDialog();
      }
    });
  }

  void _toggleTimer() {
    if (_isRunning) _timer.cancel(); else _startTimer();
    setState(() => _isRunning = !_isRunning);
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("عمل رائع! 🎉", textAlign: TextAlign.center),
        content: Text("لقد أتممتِ تمرين ${widget.item.nameAr} بنجاح."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("موافق"),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double progress = _remainingSeconds / (widget.item.duration * 60);

    return Container(
      padding: const EdgeInsets.all(24),
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 25),
          Text(widget.item.nameAr, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Spacer(),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160, height: 160,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  backgroundColor: Colors.teal.withOpacity(0.05),
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade300),
                ),
              ),
              Text(_formatTime(_remainingSeconds), style: const TextStyle(fontSize: 45, fontWeight: FontWeight.w300, letterSpacing: 1)),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(_isRunning ? Icons.pause_circle_filled : Icons.play_circle_filled, size: 70, color: Colors.teal),
                onPressed: _toggleTimer,
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("إنهاء", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class YoutubePlayerWidget extends StatefulWidget {
  final String videoId;
  const YoutubePlayerWidget({required this.videoId, super.key});

  @override
  State<YoutubePlayerWidget> createState() => _YoutubePlayerWidgetState();
}

class _YoutubePlayerWidgetState extends State<YoutubePlayerWidget> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(autoPlay: true, mute: false),
    );
  }

  @override
  Widget build(BuildContext context) => YoutubePlayer(controller: _controller, showVideoProgressIndicator: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}