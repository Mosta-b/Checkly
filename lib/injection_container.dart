import 'package:get_it/get_it.dart';
import 'package:checkly/features/checklist_templates/data/datasources/template_local_data_source.dart';
import 'package:checkly/features/checklist_templates/data/repositories/template_repository_impl.dart';
import 'package:checkly/features/checklist_templates/domain/repositories/template_repository.dart';
import 'package:checkly/features/checklist_templates/domain/usecases/get_templates.dart';
import 'package:checkly/features/checklist_templates/presentation/bloc/templates_bloc.dart';
import 'package:checkly/features/entries/data/datasources/entry_local_data_source.dart';
import 'package:checkly/features/entries/data/repositories/entry_repository_impl.dart';
import 'package:checkly/features/entries/domain/repositories/entry_repository.dart';
import 'package:checkly/features/entries/domain/usecases/create_entry.dart';
import 'package:checkly/features/entries/domain/usecases/delete_entry.dart';
import 'package:checkly/features/entries/domain/usecases/save_entry.dart';
import 'package:checkly/features/entries/domain/usecases/sign_entry.dart';
import 'package:checkly/features/entries/domain/usecases/unsign_entry.dart';
import 'package:checkly/features/entries/domain/usecases/watch_entries.dart';
import 'package:checkly/features/entries/presentation/bloc/entries/entries_bloc.dart';
import 'package:checkly/features/entries/presentation/bloc/fill/fill_bloc.dart';
import 'package:checkly/features/pdf_export/data/datasources/pdf_document_builder.dart';
import 'package:checkly/features/pdf_export/data/datasources/printing_data_source.dart';
import 'package:checkly/features/pdf_export/data/repositories/pdf_repository_impl.dart';
import 'package:checkly/features/pdf_export/domain/repositories/pdf_repository.dart';
import 'package:checkly/features/pdf_export/domain/usecases/print_entry.dart';
import 'package:checkly/features/pdf_export/domain/usecases/share_entry_pdf.dart';
import 'package:checkly/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:checkly/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:checkly/features/settings/domain/repositories/settings_repository.dart';
import 'package:checkly/features/settings/domain/usecases/get_inspector_name.dart';
import 'package:checkly/features/settings/domain/usecases/set_inspector_name.dart';
import 'package:checkly/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:checkly/features/grammar_check/data/datasources/language_tool_data_source.dart';
import 'package:checkly/features/grammar_check/data/repositories/grammar_repository_impl.dart';
import 'package:checkly/features/grammar_check/domain/repositories/grammar_repository.dart';
import 'package:checkly/features/grammar_check/domain/usecases/check_french.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ---------------------------------------------------------------- external
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  // --------------------------------------------------- feature: templates
  sl
    ..registerFactory(() => TemplatesBloc(getTemplates: sl()))
    ..registerLazySingleton(() => GetTemplates(sl()))
    ..registerLazySingleton<TemplateRepository>(() => TemplateRepositoryImpl(sl()))
    ..registerLazySingleton<TemplateLocalDataSource>(() => TemplateLocalDataSourceImpl());

  // ------------------------------------------------------ feature: entries
  sl
    ..registerFactory(
      () => EntriesBloc(
        watchEntries: sl(),
        deleteEntry: sl(),
        signEntry: sl(),
        unsignEntry: sl(),
        printEntry: sl(),
      ),
    )
    ..registerFactory(
      () => FillBloc(
        createEntry: sl(),
        saveEntry: sl(),
        printEntry: sl(),
        shareEntryPdf: sl(),
        getInspectorName: sl(),
        setInspectorName: sl(),
      ),
    )
    ..registerLazySingleton(() => const CreateEntry())
    ..registerLazySingleton(() => WatchEntries(sl()))
    ..registerLazySingleton(() => SaveEntry(sl()))
    ..registerLazySingleton(() => DeleteEntry(sl()))
    ..registerLazySingleton(() => SignEntry(sl()))
    ..registerLazySingleton(() => UnsignEntry(sl()))
    ..registerLazySingleton<EntryRepository>(() => EntryRepositoryImpl(sl()))
    ..registerLazySingleton<EntryLocalDataSource>(() => EntryLocalDataSourceImpl());

  // --------------------------------------------------- feature: pdf_export
  sl
    ..registerLazySingleton(() => PrintEntry(sl(), sl()))
    ..registerLazySingleton(() => ShareEntryPdf(sl()))
    ..registerLazySingleton<PdfRepository>(() => PdfRepositoryImpl(sl(), sl()))
    ..registerLazySingleton(() => PdfDocumentBuilder())
    ..registerLazySingleton(() => PrintingDataSource());

  // ----------------------------------------------- feature: grammar_check
  sl
    ..registerLazySingleton(() => CheckFrench(sl()))
    ..registerLazySingleton<GrammarRepository>(() => GrammarRepositoryImpl(sl()))
    ..registerLazySingleton(() => LanguageToolDataSource());

  // ---------------------------------------------------- feature: settings
  sl
    ..registerFactory(
      () => SettingsBloc(getInspectorName: sl(), setInspectorName: sl()),
    )
    ..registerLazySingleton(() => GetInspectorName(sl()))
    ..registerLazySingleton(() => SetInspectorName(sl()))
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(sl()))
    ..registerLazySingleton<SettingsLocalDataSource>(() => SettingsLocalDataSourceImpl(sl()));
}
