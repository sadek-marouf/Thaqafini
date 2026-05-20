import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/Admin/pregnancy_bloc.dart';
import '../../models/PregnancyLevelModel.dart';

class PregnancyAdminPage extends StatelessWidget {
  const PregnancyAdminPage({super.key});

  @override
  Widget build(BuildContext context) {

    context.read<PregnancyBloc>()
        .add(FetchPregnancyLevels());

    return Scaffold(
      appBar: AppBar(
        title: const Text("معلومات الحمل"),
        backgroundColor: Colors.pink,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () =>
                _showPregnancyForm(context),
          )
        ],
      ),
      body: BlocBuilder<PregnancyBloc, PregnancyState>(
        builder: (_, state) {

          if (state is PregnancyLoading) {
            return const Center(
                child: CircularProgressIndicator());
          }

          if (state is PregnancyLoaded) {
            return ListView.builder(
              itemCount: state.levels.length,
              itemBuilder: (_, i) {

                final level = state.levels[i];

                return Card(
                  child: ExpansionTile(
                    title: Text(
                      "الأسبوع ${level.week} — ${level.title}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Text("حجم الجنين: ${level.babySize}"),

                    children: [

                      _infoRow("وصف الجنين", level.description),
                      _infoRow("تغيرات الأم", level.motherChanges),
                      _infoRow("نصائح", level.tips),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [

                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () =>
                                _showPregnancyForm(context, level),
                          ),

                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                context.read<PregnancyBloc>()
                                    .add(DeletePregnancyLevel(level.id)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
void _showPregnancyForm(
    BuildContext context,
    [PregnancyLevelModel? level]) {

  final weekCtrl =
  TextEditingController(text: level?.week.toString() ?? '');

  final titleCtrl =
  TextEditingController(text: level?.title ?? '');

  final sizeCtrl =
  TextEditingController(text: level?.babySize ?? '');

  final descCtrl =
  TextEditingController(text: level?.description ?? '');

  final motherCtrl =
  TextEditingController(text: level?.motherChanges ?? '');

  final tipsCtrl =
  TextEditingController(text: level?.tips ?? '');

  showDialog(
    context: context,
    builder: (_) => AlertDialog(

      title: Text(
        level == null
            ? "إضافة أسبوع"
            : "تعديل الأسبوع ${level.week}",
      ),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// الأسبوع
            TextField(
              controller: weekCtrl,
              keyboardType: TextInputType.number,
              decoration:
              const InputDecoration(labelText: "الأسبوع"),
            ),

            /// العنوان
            TextField(
              controller: titleCtrl,
              decoration:
              const InputDecoration(labelText: "العنوان"),
            ),

            /// حجم الجنين
            TextField(
              controller: sizeCtrl,
              decoration:
              const InputDecoration(labelText: "حجم الجنين"),
            ),

            /// وصف الجنين
            TextField(
              controller: descCtrl,
              maxLines: 4,
              decoration:
              const InputDecoration(labelText: "وصف الجنين"),
            ),

            /// تغيرات الأم
            TextField(
              controller: motherCtrl,
              maxLines: 4,
              decoration:
              const InputDecoration(labelText: "تغيرات الأم"),
            ),

            /// نصائح
            TextField(
              controller: tipsCtrl,
              maxLines: 4,
              decoration:
              const InputDecoration(labelText: "نصائح"),
            ),
          ],
        ),
      ),

      actions: [

        TextButton(
          child: const Text("إلغاء"),
          onPressed: () => Navigator.pop(context),
        ),

        ElevatedButton(
          child: const Text("حفظ"),

          onPressed: () {

            /// 🧠 تحقق من البيانات
            if (weekCtrl.text.isEmpty ||
                titleCtrl.text.isEmpty) {
              return;
            }

            final week = int.tryParse(weekCtrl.text);

            if (week == null) return;

            final newLevel = PregnancyLevelModel(
              id: level?.id ?? '',   // 👈 مهم
              week: week,
              title: titleCtrl.text.trim(),
              babySize: sizeCtrl.text.trim(),
              description: descCtrl.text.trim(),
              motherChanges: motherCtrl.text.trim(),
              tips: tipsCtrl.text.trim(),
            );

            /// إضافة
            if (level == null) {

              context
                  .read<PregnancyBloc>()
                  .add(AddPregnancyLevel(newLevel));

            } else {

              /// تعديل باستخدام ID الصحيح
              context.read<PregnancyBloc>().add(
                UpdatePregnancyLevel(
                    level.id,
                    newLevel),
              );
            }

            Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}
Widget _infoRow(String title, String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(
        horizontal: 16, vertical: 6),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 4),

        Text(text),
      ],
    ),
  );
}