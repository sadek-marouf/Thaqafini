import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/AdviceModel.dart';
import '../../repositories/advic_repo.dart';

part 'advic_event.dart';
part 'advic_state.dart';

class AdvicBloc extends Bloc<AdviceEvent, AdviceState> {
  final AdvicRepository repository;

  AdvicBloc(this.repository) : super(AdviceInitial()) {

    on<FetchAdvices>((event, emit) async {
      emit(AdviceLoading());
      final data = await repository.fetchAdvices();
      emit(AdvicesLoaded(data));
    });

    on<AddAdvice>((event, emit) async {
      await repository.addAdvice(event.advice);
      add(FetchAdvices());
    });

    on<UpdateAdvice>((event, emit) async {
      await repository.updateAdvice(event.advice);
      add(FetchAdvices());
    });

    on<DeleteAdvice>((event, emit) async {
      await repository.deleteAdvice(event.id);
      add(FetchAdvices());
    });
  }
}