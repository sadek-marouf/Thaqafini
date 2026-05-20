import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/PregnancyLevelModel.dart';
import '../../repositories/Pregnancydata_repo.dart';

part 'pregnancy_event.dart';
part 'pregnancy_state.dart';

class PregnancyBloc
    extends Bloc<PregnancyEvent, PregnancyState> {

  final PregnancyRepository repository;

  PregnancyBloc(this.repository)
      : super(PregnancyInitial()) {

    on<FetchPregnancyLevels>((event, emit) async {
      emit(PregnancyLoading());
      final data = await repository.fetchLevels();
      emit(PregnancyLoaded(data));
    });

    on<AddPregnancyLevel>((event, emit) async {
      await repository.addLevel(event.level);
      add(FetchPregnancyLevels());
    });

    on<UpdatePregnancyLevel>((event, emit) async {
      await repository.updateLevel(
          event.docId, event.level);
      add(FetchPregnancyLevels());
    });

    on<DeletePregnancyLevel>((event, emit) async {
      await repository.deleteLevel(event.docId);
      add(FetchPregnancyLevels());
    });
  }
}
