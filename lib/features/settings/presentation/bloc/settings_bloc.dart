import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/settings/domain/usecases/get_inspector_name.dart';
import 'package:checkly/features/settings/domain/usecases/set_inspector_name.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({
    required GetInspectorName getInspectorName,
    required SetInspectorName setInspectorName,
  })  : _getInspectorName = getInspectorName,
        _setInspectorName = setInspectorName,
        super(const SettingsState()) {
    on<SettingsStarted>(_onStarted);
    on<SettingsInspectorChanged>(_onInspectorChanged);
  }

  final GetInspectorName _getInspectorName;
  final SetInspectorName _setInspectorName;

  Future<void> _onStarted(SettingsStarted event, Emitter<SettingsState> emit) async {
    final result = await _getInspectorName(const NoParams());
    emit(state.copyWith(
      loaded: true,
      inspectorName: result.getOrElse(() => ''),
    ));
  }

  Future<void> _onInspectorChanged(
    SettingsInspectorChanged event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(inspectorName: event.name));
    final result = await _setInspectorName(event.name);
    result.fold((f) => emit(state.copyWith(message: f.message)), (_) {});
  }
}
