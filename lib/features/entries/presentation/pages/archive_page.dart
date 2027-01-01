import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/core/util/format.dart';
import 'package:checkly/core/widgets/help_tip.dart';
import 'package:checkly/features/checklist_templates/presentation/bloc/templates_bloc.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/presentation/bloc/entries/entries_bloc.dart';
import 'package:checkly/features/entries/presentation/widgets/entry_card.dart';

/// Signed documents (the signed paper is in the physical archive).
class ArchivePage extends StatefulWidget {
  const ArchivePage({super.key});

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {
  String _query = '';

  bool _matches(Entry e, String title) {
    if (_query.isEmpty) return true;
    final haystack =
        [title, fmtDate(e.inspectionDate), e.inspector, ...e.fields.values].join(' ').toLowerCase();
    return haystack.contains(_query.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final templates = context.watch<TemplatesBloc>().state;

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.archiveTab)),
      body: BlocBuilder<EntriesBloc, EntriesState>(
        builder: (context, state) {
          final all = state.archived;
          if (all.isEmpty) return const Center(child: Text(Strings.nothingArchived));
          final list = all
              .where((e) => _matches(e, templates.templateById(e.templateId)?.title ?? ''))
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: HelpTip(
                  message: Strings.helpSearch,
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: Strings.search,
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final e in list) EntryCard(key: ValueKey(e.id), entry: e),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
