part of 'admin_bloc.dart';

@immutable
abstract class AdminEvent {}

class FetchDoctorsEvent extends AdminEvent {}

class FetchPregnantWomenEvent extends AdminEvent {}

class DeleteUserEvent extends AdminEvent {
  final String uid;
  final String role;

  DeleteUserEvent({required this.uid, required this.role});
}

class ToggleUserStatusEvent extends AdminEvent {
  final String uid;
  final String role;
  final bool isActive;

  ToggleUserStatusEvent({
    required this.uid,
    required this.role,
    required this.isActive,
  });
}