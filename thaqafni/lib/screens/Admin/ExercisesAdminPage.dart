import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../../logic/Admin/exercise_bloc.dart';
import '../../models/ExerciseModel.dart';

class ExercisesAdminPage extends StatelessWidget {
  const ExercisesAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<ExerciseBloc>().add(FetchExercises());

    return Scaffold(
      appBar: AppBar(
        title: const Text("إدارة التمارين"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showExerciseForm(context),
          )
        ],
      ),
      body: BlocBuilder<ExerciseBloc, ExerciseState>(
        builder: (_, state) {

          if (state is ExerciseLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ExercisesLoaded) {
            return ListView.builder(
              itemCount: state.exercises.length,
              itemBuilder: (_, i) {
                final ex = state.exercises[i];

                return Card(
                  child: ExpansionTile(
                    title: Text(ex.nameAr),
                    subtitle: Text("المدة: ${ex.duration} دقيقة"),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text("الفئة: ${ex.category}"),
                            Text("الشدة: ${ex.intensityAr}"),
                            Text("مناسب للثلث: ${ex.suitableTrimester.join(', ')}"),
                            Text("الفوائد: ${ex.benefitsAr}"),
                            Text("التحذيرات: ${ex.warningAr}"),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.orange),
                                  onPressed: () =>
                                      _showExerciseForm(context, ex),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => context
                                      .read<ExerciseBloc>()
                                      .add(DeleteExercise(ex.id)),
                                ),
                              ],
                            )
                          ],
                        ),
                      )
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

  void _showExerciseForm(BuildContext context,
      [ExerciseModel? exercise]) {
    final _formKey = GlobalKey<FormState>();

    final nameController =
    TextEditingController(text: exercise?.nameAr ?? '');

    final categoryController =
    TextEditingController(text: exercise?.category ?? '');

    final intensityController =
    TextEditingController(text: exercise?.intensity ?? 'Low');

    final intensityArController =
    TextEditingController(text: exercise?.intensityAr ?? '');

    final durationController =
    TextEditingController(
        text: exercise?.duration.toString() ?? '');

    final benefitsController =
    TextEditingController(text: exercise?.benefitsAr ?? '');

    final warningController =
    TextEditingController(text: exercise?.warningAr ?? '');

    final imageController =
    TextEditingController(text: exercise?.imageUrl ?? '');

    final videoController =
    TextEditingController(text: exercise?.videoUrl ?? '');

    // 👇 الثلث المناسب
    List<int> selectedTrimester =
    List<int>.from(exercise?.suitableTrimester ?? []);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(
                exercise == null ? "إضافة تمرين" : "تعديل التمرين"),

            content: SizedBox(
              width: double.maxFinite,
              height: MediaQuery.of(context).size.height * 0.75,
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [

                      _textField(nameController, "اسم التمرين"),
                      _textField(categoryController, "الفئة"),
                      _textField(intensityController, "Intensity"),
                      _textField(intensityArController, "الشدة بالعربي"),
                      _textField(durationController, "المدة بالدقائق",
                          keyboard: TextInputType.number),

                      const SizedBox(height: 10),

                      /// ⭐️ اختيار الثلث المناسب
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text("مناسب للثلث:",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceAround,
                        children: [1, 2, 3].map((t) {
                          return FilterChip(
                            label: Text("T$t"),
                            selected:
                            selectedTrimester.contains(t),
                            onSelected: (val) {
                              setState(() {
                                val
                                    ? selectedTrimester.add(t)
                                    : selectedTrimester.remove(t);
                              });
                            },
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 10),

                      _textField(benefitsController, "الفوائد",
                          maxLines: 3),

                      _textField(warningController, "التحذيرات",
                          maxLines: 3),

                      _textField(imageController, "رابط الصورة"),
                      _textField(videoController, "رابط الفيديو"),
                    ],
                  ),
                ),
              ),
            ),

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("إلغاء"),
              ),

              TextButton(
                child: const Text("حفظ"),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {

                    final newExercise = ExerciseModel(
                      id: exercise?.id ?? '',
                      nameAr: nameController.text.trim(),
                      category: categoryController.text.trim(),
                      intensity: intensityController.text.trim(),
                      intensityAr:
                      intensityArController.text.trim(),
                      duration:
                      int.tryParse(durationController.text) ??
                          0,
                      suitableTrimester: selectedTrimester,
                      benefitsAr: benefitsController.text.trim(),
                      warningAr: warningController.text.trim(),
                      imageUrl: imageController.text.trim(),
                      videoUrl: videoController.text.trim(),
                    );

                    if (exercise == null) {
                      context
                          .read<ExerciseBloc>()
                          .add(AddExercise(newExercise));
                    } else {
                      context
                          .read<ExerciseBloc>()
                          .add(UpdateExercise(newExercise));
                    }

                    Navigator.pop(context);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
  Widget _textField(
      TextEditingController controller,
      String label, {
        TextInputType keyboard = TextInputType.text,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (v) =>
        v == null || v.isEmpty ? "أدخل $label" : null,
      ),
    );
  }}