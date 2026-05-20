import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

import '../../models/BabyModel.dart';
import '../../repositories/BabyRepository.dart';

part 'baby_event.dart';
part 'baby_state.dart';

class BabyBloc extends Bloc<BabyEvent, BabyState> {
  final BabyRepository repository;

  BabyBloc(this.repository) : super(BabyInitial()) {

    on<WatchBabiesEvent>((event, emit) async {

      emit(BabyLoading());

      try {

        final uid = FirebaseAuth.instance.currentUser?.uid;

        if (uid == null) {
          emit(BabyError("المستخدم غير مسجل"));
          return;
        }

        await emit.forEach<List<BabyModel>>(
          repository.getBabies(uid),
          onData: (babies) => BabiesLoaded(babies),
          onError: (error, _) => BabyError(error.toString()),
        );

      } catch (e) {
        emit(BabyError(e.toString()));
      }
    });

    on<AddBabyEvent>((event, emit) async {

      try {

        final uid = FirebaseAuth.instance.currentUser?.uid;

        if (uid == null) {
          emit(BabyError("المستخدم غير مسجل"));
          return;
        }

        final baby = event.baby.copyWith(parentId: uid);

        await repository.addBaby(baby);

        emit(BabyOperationSuccess("تمت إضافة الطفل بنجاح"));

      } catch (e) {
        emit(BabyError(e.toString()));
      }
    });
  }
}