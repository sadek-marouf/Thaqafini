import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/Admin/advic_bloc.dart';
import '../../models/AdviceModel.dart';

class AdviceAdminPage extends StatelessWidget {
  const AdviceAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<AdvicBloc>().add(FetchAdvices());

    return Scaffold(
      appBar: AppBar(
        title: const Text("النصائح التحفيزية"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAdviceForm(context),
          )
        ],
      ),
      body: BlocBuilder<AdvicBloc, AdviceState>(
        builder: (_, state) {

          if (state is AdviceLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AdvicesLoaded) {
            return ListView.builder(
              itemCount: state.advices.length,
              itemBuilder: (_, i) {
                final advice = state.advices[i];

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(advice.text),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () =>
                              _showAdviceForm(context, advice),
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => context
                              .read<AdvicBloc>()
                              .add(DeleteAdvice(advice.id)),
                        ),
                      ],
                    ),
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
void _showAdviceForm(BuildContext context,
    [AdviceModel? advice]) {

  final controller =
  TextEditingController(text: advice?.text ?? '');

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(
          advice == null ? "إضافة نصيحة" : "تعديل النصيحة"),

      content: TextField(
        controller: controller,
        maxLines: 5,
        decoration: const InputDecoration(
          hintText: "اكتب النصيحة هنا...",
          border: OutlineInputBorder(),
        ),
      ),

      actions: [
        TextButton(
          child: const Text("إلغاء"),
          onPressed: () => Navigator.pop(context),
        ),

        TextButton(
          child: const Text("حفظ"),
          onPressed: () {
            if (controller.text.trim().isEmpty) return;

            final newAdvice = AdviceModel(
              id: advice?.id ?? '',
              text: controller.text.trim(),
            );

            if (advice == null) {
              context.read<AdvicBloc>().add(AddAdvice(newAdvice));
            } else {
              context.read<AdvicBloc>().add(UpdateAdvice(newAdvice));
            }

            Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}