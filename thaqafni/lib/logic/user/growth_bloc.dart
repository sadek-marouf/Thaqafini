import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/BabyModel.dart';
import '../../repositories/BabyRepository.dart';
import '../../controller/NotificationService.dart';

part 'growth_event.dart';
part 'growth_state.dart';

class GrowthBloc extends Bloc<GrowthEvent, GrowthState> {

  final BabyRepository repository;

  GrowthBloc(this.repository) : super(GrowthInitial()) {

    on<WatchGrowthHistoryEvent>((event, emit) async {

      emit(GrowthLoading());

      try {

        final baby = await repository.getBabyById(event.babyId);

        await emit.forEach<List<GrowthRecord>>(

          repository.getGrowthHistory(event.babyId),

          onData: (records) =>
              GrowthLoaded(baby, records),

          onError: (error, _) =>
              GrowthError(error.toString()),
        );

      } catch (e) {
        emit(GrowthError(e.toString()));
      }
    });

    on<AddGrowthRecordEvent>((event, emit) async {

      try {

        await repository.addGrowthRecord(
          event.babyId,
          event.record,
        );

        await NotificationService.showLocalNotification(
          title: "تم تحديث سجل النمو",
          body: "تم تسجيل الوزن ${event.record.weight} كغ",
        );

      } catch (e) {
        emit(GrowthError(e.toString()));
      }
    });
  }
}