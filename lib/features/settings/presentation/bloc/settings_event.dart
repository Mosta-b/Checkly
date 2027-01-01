part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

final class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

final class SettingsInspectorChanged extends SettingsEvent {
  const SettingsInspectorChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}
