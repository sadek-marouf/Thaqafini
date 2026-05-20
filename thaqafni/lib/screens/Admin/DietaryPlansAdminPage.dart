import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/Admin/dietary_plan_bloc.dart';
import '../../models/DietaryPlanModel.dart';

class DietaryPlansAdminPage extends StatelessWidget {
  const DietaryPlansAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DietaryPlanBloc>();
    bloc.add(FetchPlansEvent());

    return Scaffold(
      appBar: AppBar(
        title: const Text("إدارة الخطط الغذائية"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _showPlanForm(context);
            },
          )
        ],
      ),
      body: BlocBuilder<DietaryPlanBloc, DietaryPlanState>(
        builder: (context, state) {
          if (state is PlanLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PlansLoaded) {
            final plans = state.plans;
            if (plans.isEmpty) {
              return const Center(child: Text("لا توجد خطط حالياً"));
            }

            return ListView.builder(
              itemCount: plans.length,
              itemBuilder: (_, i) {
                final plan = plans[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ExpansionTile(
                    title: Text(plan.titleAr),
                    subtitle: Text("${plan.planId} - أسابيع ${plan.minWeek}-${plan.maxWeek}"),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("السعرات اليومية: ${plan.dailyCalories}"),
                            Text("المغذيات المهمة: ${plan.focusNutrient}"),
                            Text("الأهمية الطبية: ${plan.medicalImportance}"),
                            Text("الأطعمة الموصى بها: ${plan.recommendedFoods.join(', ')}"),
                            Text("الأطعمة الممنوعة: ${plan.prohibitedFoods.join(', ')}"),
                            Text("نصائح يومية: ${plan.dailyTips.join(', ')}"),
                            Text("ملاحظات خاصة: ${plan.specialNotes.entries.map((e) => "${e.key}: ${e.value}").join(' | ')}"),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.orange),
                                  onPressed: () {
                                    _showPlanForm(context, plan: plan);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    context.read<DietaryPlanBloc>().add(DeletePlanEvent(plan.id));
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (state is PlanError) {
            return Center(child: Text("حدث خطأ: ${state.message}"));
          }
          return const SizedBox();
        },
      ),
    );
  }

  void _showPlanForm(BuildContext context, {DietaryPlanModel? plan}) {
    final _formKey = GlobalKey<FormState>();
    final planIdController = TextEditingController(text: plan?.planId ?? '');
    final titleController = TextEditingController(text: plan?.titleAr ?? '');
    final minWeekController = TextEditingController(text: plan?.minWeek.toString() ?? '');
    final maxWeekController = TextEditingController(text: plan?.maxWeek.toString() ?? '');
    final dailyCaloriesController = TextEditingController(text: plan?.dailyCalories.toString() ?? '');
    final focusNutrientController = TextEditingController(text: plan?.focusNutrient ?? '');
    final medicalImportanceController = TextEditingController(text: plan?.medicalImportance ?? '');
    final recommendedController = TextEditingController(text: plan?.recommendedFoods.join(',') ?? '');
    final prohibitedController = TextEditingController(text: plan?.prohibitedFoods.join(',') ?? '');
    final dailyTipsController = TextEditingController(text: plan?.dailyTips.join(',') ?? '');
    final specialNotesController = TextEditingController(text: plan?.specialNotes.entries.map((e) => "${e.key}:${e.value}").join(',') ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(plan == null ? "إضافة خطة جديدة" : "تعديل الخطة"),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * 0.7,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(titleController, "العنوان"),
                  _buildTextField(planIdController, "Plan ID"),
                  _buildTextField(minWeekController, "أدنى أسبوع", keyboard: TextInputType.number),
                  _buildTextField(maxWeekController, "أقصى أسبوع", keyboard: TextInputType.number),
                  _buildTextField(dailyCaloriesController, "السعرات اليومية", keyboard: TextInputType.number),
                  _buildTextField(focusNutrientController, "المغذيات المهمة", maxLines: 2),
                  _buildTextField(medicalImportanceController, "الأهمية الطبية", maxLines: 4),
                  _buildTextField(recommendedController, "الأطعمة الموصى بها (افصل بفاصلة)", maxLines: 2),
                  _buildTextField(prohibitedController, "الأطعمة الممنوعة (افصل بفاصلة)", maxLines: 2),
                  _buildTextField(dailyTipsController, "النصائح اليومية (افصل بفاصلة)", maxLines: 4),
                  _buildTextField(specialNotesController, "ملاحظات خاصة (key:value, افصل بفاصلة)", maxLines: 4),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("إلغاء")),
          TextButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final newPlan = DietaryPlanModel(
                  id: plan?.id ?? '', // سيتم توليد ID جديد عند الإضافة
                  planId: planIdController.text.trim(),
                  titleAr: titleController.text.trim(),
                  minWeek: int.tryParse(minWeekController.text) ?? 0,
                  maxWeek: int.tryParse(maxWeekController.text) ?? 0,
                  dailyCalories: int.tryParse(dailyCaloriesController.text) ?? 0,
                  focusNutrient: focusNutrientController.text.trim(),
                  medicalImportance: medicalImportanceController.text.trim(),
                  recommendedFoods: recommendedController.text.split(',').map((e) => e.trim()).toList(),
                  prohibitedFoods: prohibitedController.text.split(',').map((e) => e.trim()).toList(),
                  dailyTips: dailyTipsController.text.split(',').map((e) => e.trim()).toList(),
                  specialNotes: Map.fromEntries(
                    specialNotesController.text.split(',').map((e) {
                      final parts = e.split(':');
                      return MapEntry(parts[0].trim(), parts.length > 1 ? parts[1].trim() : '');
                    }),
                  ),
                );

                if (plan == null) {
                  context.read<DietaryPlanBloc>().add(AddPlanEvent(newPlan));
                } else {
                  context.read<DietaryPlanBloc>().add(UpdatePlanEvent(newPlan));
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label, {
        TextInputType keyboard = TextInputType.text,
        int maxLines = 1, // default line 1
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines, // هنا نصنع الحقول الطويلة
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        validator: (value) => (value == null || value.isEmpty) ? "يرجى إدخال $label" : null,
      ),
    );
  }
}