part of 'agencias_cubit.dart';

@immutable
abstract class AgenciasState {}

class AgenciasInitial extends AgenciasState {}

class AgenciasLoading extends AgenciasState {}

class AgenciasSuccess extends AgenciasState {
  final dynamic agencias;

  AgenciasSuccess(this.agencias);
}

class AgenciasError extends AgenciasState {
  final String message;

  AgenciasError(this.message);
}
