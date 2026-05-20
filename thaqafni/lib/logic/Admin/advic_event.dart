part of 'advic_bloc.dart';

@immutable
abstract class AdviceEvent {}

class FetchAdvices extends AdviceEvent {}

class AddAdvice extends AdviceEvent {
  final AdviceModel advice;
  AddAdvice(this.advice);
}

class UpdateAdvice extends AdviceEvent {
  final AdviceModel advice;
  UpdateAdvice(this.advice);
}

class DeleteAdvice extends AdviceEvent {
  final String id;
  DeleteAdvice(this.id);
}