part of 'tracking_cubit.dart';

@immutable
abstract class TrackingState {}

class TrackingInitial extends TrackingState {}

class TrackingLoading extends TrackingState {}

class TrackingSuccess extends TrackingState {
  final Map<String, dynamic> trackingData;
  TrackingSuccess(this.trackingData);
}

class TrackingError extends TrackingState {
  final String message;
  TrackingError(this.message);
}
