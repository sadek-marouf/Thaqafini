import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../../models/user_models.dart';
import '../../repositories/admin_repo.dart';

part 'admin_event.dart';
part 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final AdminRepository adminRepository;

  AdminBloc({required this.adminRepository}) : super(AdminInitial()) {

    on<FetchDoctorsEvent>((event, emit) async {
      emit(AdminLoading());
      final doctors = await adminRepository.fetchDoctors();
      emit(UsersLoaded(doctors: doctors));
    });

    on<FetchPregnantWomenEvent>((event, emit) async {
      emit(AdminLoading());
      final pregnant = await adminRepository.fetchPregnantWomen();
      emit(UsersLoaded(pregnantWomen: pregnant));
    });

    on<DeleteUserEvent>((event, emit) async {
      await adminRepository.deleteUserAccount(event.uid, event.role);
      add(event.role == 'Doctor'
          ? FetchDoctorsEvent()
          : FetchPregnantWomenEvent());
    });

    on<ToggleUserStatusEvent>((event, emit) async {
      await adminRepository.toggleUserStatus(
        uid: event.uid,
        role: event.role,
        isActive: event.isActive,
      );

      add(event.role == 'Doctor'
          ? FetchDoctorsEvent()
          : FetchPregnantWomenEvent());
    });
  }
}