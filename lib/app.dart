import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/features/checklist_templates/presentation/bloc/templates_bloc.dart';
import 'package:checkly/features/entries/presentation/bloc/entries/entries_bloc.dart';
import 'package:checkly/features/home/presentation/pages/home_page.dart';
import 'package:checkly/injection_container.dart';

class ChecklistApp extends StatelessWidget {
  const ChecklistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TemplatesBloc>()..add(const TemplatesRequested())),
        BlocProvider(
          create: (_) => sl<EntriesBloc>()..add(const EntriesSubscriptionRequested()),
        ),
      ],
      child: MaterialApp(
        title: Strings.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E9E4F)),
        ),
        // French locale: date picker + spell check dictionary follow it.
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr'), Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomePage(),
      ),
    );
  }
}
