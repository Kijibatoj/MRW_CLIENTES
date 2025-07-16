part of 'envios_cubit.dart';

@immutable
abstract class EnviosState {}

class EnviosInitial extends EnviosState {}

class EnviosLoading extends EnviosState {}

class EnviosSuccess extends EnviosState {
  final List<dynamic> envios;
  EnviosSuccess(this.envios);
}

class EnviosEmpty extends EnviosState {
  final String message;
  EnviosEmpty(this.message);
}

class EnviosError extends EnviosState {
  final String message;
  EnviosError(this.message);
}
