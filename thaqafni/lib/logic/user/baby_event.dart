part of 'baby_bloc.dart';

@immutable
abstract class BabyEvent {}

class WatchBabiesEvent extends BabyEvent {}

class AddBabyEvent extends BabyEvent {
  final BabyModel baby;

  AddBabyEvent(this.baby);
}