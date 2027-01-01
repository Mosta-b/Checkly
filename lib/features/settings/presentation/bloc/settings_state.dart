part of 'settings_bloc.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.loaded = false,
    this.inspectorName = '',
    this.message,
  });

  final bool loaded;
  final String inspectorName;
  final String? message;

  SettingsState copyWith({bool? loaded, String? inspectorName, String? message}) {
    return SettingsState(
      loaded: loaded ?? this.loaded,
      inspectorName: inspectorName ?? this.inspectorName,
      message: message,
    );
  }

  @override
  List<Object?> get props => [loaded, inspectorName, message];
}
