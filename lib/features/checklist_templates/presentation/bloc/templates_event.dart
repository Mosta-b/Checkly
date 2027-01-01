part of 'templates_bloc.dart';

sealed class TemplatesEvent extends Equatable {
  const TemplatesEvent();

  @override
  List<Object?> get props => [];
}

final class TemplatesRequested extends TemplatesEvent {
  const TemplatesRequested();
}
