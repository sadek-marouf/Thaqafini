part of 'register_bloc.dart';

@immutable
sealed class RegisterEvent {}
class OnRegister extends RegisterEvent{
  final  UserRegistrationModel  user ;
  final String password ;
  OnRegister({ required this.user, required this.password}) ;
}
// أضف هذا الـ class في ملف register_event.dart
class OnGuestRegister extends RegisterEvent {
  final UserRegistrationModel user;
  final String password;
  OnGuestRegister({required this.user, required this.password});
}