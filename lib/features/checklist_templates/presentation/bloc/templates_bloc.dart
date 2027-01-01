import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/checklist_templates/domain/usecases/get_templates.dart';

part 'templates_event.dart';
part 'templates_state.dart';

class TemplatesBloc extends Bloc<TemplatesEvent, TemplatesState> {
  TemplatesBloc({required GetTemplates getTemplates})
      : _getTemplates = getTemplates,
        super(const TemplatesState()) {
    on<TemplatesRequested>(_onRequested);
  }

  final GetTemplates _getTemplates;

  Future<void> _onRequested(TemplatesRequested event, Emitter<TemplatesState> emit) async {
    emit(state.copyWith(status: TemplatesStatus.loading));
    final result = await _getTemplates(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: TemplatesStatus.failure, message: failure.message)),
      (templates) => emit(state.copyWith(status: TemplatesStatus.loaded, templates: templates)),
    );
  }
}
