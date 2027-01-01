import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/core/util/format.dart';
import 'package:checkly/core/widgets/help_tip.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/checklist_templates/presentation/bloc/templates_bloc.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/presentation/bloc/entries/entries_bloc.dart';
import 'package:checkly/features/entries/presentation/pages/fill_page.dart';

/// One document in the "À signer" or "Archive" list.
class EntryCard extends StatelessWidget {
  const EntryCard({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final template = context.select<TemplatesBloc, ChecklistTemplate?>(
      (b) => b.state.templateById(entry.templateId),
    );
    final bloc = context.read<EntriesBloc>();
    final signed = entry.status == EntryStatus.signed;
    final extra = entry.fields.values.where((v) => v.trim().isNotEmpty).join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: template == null ? null : () => _open(context, template),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: HelpTip(
                      message: Strings.helpOpen,
                      child: Text(
                        template?.title ?? entry.templateId,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: Strings.helpEntryMenu,
                    onSelected: (v) => _onMenu(context, bloc, v),
                    itemBuilder: (_) => [
                      if (signed)
                        const PopupMenuItem(value: 'unsign', child: Text(Strings.unsign)),
                      const PopupMenuItem(value: 'delete', child: Text(Strings.delete)),
                    ],
                  ),
                ],
              ),
              HelpTip(
                message: Strings.helpOpen,
                child: Text(
                  fmtDate(entry.inspectionDate) +
                      (extra.isEmpty ? '' : ' · $extra') +
                      (template == null
                          ? ''
                          : ' · ${entry.answers.length}/${template.totalItems}'),
                ),
              ),
              const SizedBox(height: 6),
              HelpTip(
                message: Strings.helpStatus,
                child: _StatusChip(entry.status),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: HelpTip(
                        message: Strings.helpPrint,
                        child: OutlinedButton.icon(
                          onPressed: template == null
                              ? null
                              : () => bloc.add(EntryPrintRequested(template, entry)),
                          icon: const Icon(Icons.print),
                          label: Text(signed ? Strings.reprint : Strings.print),
                        ),
                      ),
                    ),
                    if (!signed) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: HelpTip(
                          message: Strings.helpSign,
                          child: FilledButton.tonalIcon(
                            onPressed: () => bloc.add(EntrySigned(entry)),
                            icon: const Icon(Icons.draw),
                            label: const Text(Strings.markSigned),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, ChecklistTemplate template) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FillPage(template: template, entry: entry)),
    );
  }

  Future<void> _onMenu(BuildContext context, EntriesBloc bloc, String action) async {
    if (action == 'unsign') {
      bloc.add(EntryUnsigned(entry));
    } else if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: const Text(Strings.deleteConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(Strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(Strings.delete),
            ),
          ],
        ),
      );
      if (confirmed == true) bloc.add(EntryDeleted(entry));
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);

  final EntryStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      EntryStatus.draft => (Strings.statusDraft, Colors.orange.shade800),
      EntryStatus.printed => (Strings.statusPrinted, Colors.blue.shade700),
      EntryStatus.signed => (Strings.statusSigned, Colors.green.shade700),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
