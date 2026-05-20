import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../controller/NotificationService.dart';
import '../../models/VaccineModel.dart';
import '../../repositories/BabyRepository.dart';

part 'vaccine_event.dart';
part 'vaccine_state.dart';

class VaccineBloc extends Bloc<VaccineEvent, VaccineState> {
  final BabyRepository repository;

  VaccineBloc(this.repository) : super(VaccineInitial()) {


    on<WatchVaccinesEvent>((event, emit) async {
      emit(VaccineLoading());
      // emit.forEach سيبقى يستمع للتغييرات في قاعدة البيانات للأبد
      // أي إضافة أو حذف في المستودع سيؤدي لإرسال قائمة جديدة تلقائياً هنا
      await emit.forEach<List<VaccineModel>>(
        repository.getVaccines(event.babyId),
        onData: (vaccines) => VaccinesLoaded(vaccines),
        onError: (error, _) => VaccineError(error.toString()),
      );
    });


    on<AddVaccineEvent>((event, emit) async {
      // لا ترسل VaccineLoading هنا إذا كنت لا تريد اختفاء القائمة أثناء الإضافة
      try {
        await repository.addVaccine(event.babyId, event.vaccine);

        final baby = await repository.getBabyById(event.babyId);
        await NotificationService.scheduleVaccineReminders(
          babyName: baby.name,
          vaccineName: event.vaccine.name,
          nextDoseDate: event.reminderDateTime,
        );

        // ملاحظة: لا حاجة لإرسال VaccinesLoaded هنا لأن emit.forEach في
        // WatchVaccinesEvent سيلتقط التغيير من المستودع ويحدث الواجهة تلقائياً.
      } catch (e) {
        emit(VaccineError(e.toString()));
      }
    });


    on<DeleteVaccineEvent>((event, emit) async {
      try {
        await repository.deleteVaccine(event.babyId, event.vaccineId);
        // التحديث سيحدث تلقائياً عبر الـ Stream
      } catch (e) {
        emit(VaccineError("فشل حذف اللقاح: ${e.toString()}"));
      }
    });
  }
}