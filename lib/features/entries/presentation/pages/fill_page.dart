import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/core/util/format.dart';
import 'package:checkly/core/widgets/help_tip.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/presentation/bloc/fill/fill_bloc.dart';
import 'package:checkly/features/entries/presentation/widgets/answer_button.dart';
import 'package:checkly/injection_container.dart';

/// Entry point: provides the FillBloc, then shows the form.
class FillPage extends StatelessWidget {
  const FillPage({super.key, required this.template, this.entry});

  final ChecklistTemplate template;
  final Entry? entry; // null = new document

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FillBloc>()..add(FillStarted(template, entry: entry)),
      child: const _FillView(),
    );
  }
}

class _FillView extends StatefulWidget {
  const _FillView();

  @override
  State<_FillView> createState() => _FillViewState();
}

class _FillViewState extends State<_FillView> {
  static const _green = Color(0xFF2E7D32);
  static const _red = Color(0xFFC62828);

  // Text controllers live here (not in the bloc) so typing never fights the
  // cursor; the bloc only receives the text.
  final _commentCtrl = TextEditingController();
  final Map<String, TextEditingController> _fieldCtrls = {};
  final Map<String, TextEditingController> _noteCtrls = {};
  final Map<String, GlobalKey> _rowKeys = {};
  final Set<String> _noteOpen = {};
  bool _controllersReady = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    for (final c in [..._fieldCtrls.values, ..._noteCtrls.values]) {
      c.dispose();
    }
    super.dispose();
  }

  void _initControllers(FillState s) {
    if (_controllersReady) return;
    _controllersReady = true;
    final e = s.entry!;
    _commentCtrl.text = e.comment;
    for (final f in s.template!.fields) {
      _fieldCtrls[f.key] = TextEditingController(text: e.fields[f.key] ?? '');
    }
  }

  // --------------------------------------------------------------- actions
  Future<void> _pickDate(BuildContext context, Entry e) async {
    final bloc = context.read<FillBloc>();
    final d = await showDatePicker(
      context: context,
      initialDate: e.inspectionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) bloc.add(FillDateChanged(d));
  }

  Future<String?> _askInspector(BuildContext context, String current) async {
    final ctrl = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(Strings.authorLabel),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(Strings.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text(Strings.ok),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return (name == null || name.isEmpty) ? null : name;
  }

  Future<void> _editInspector(BuildContext context, Entry e) async {
    final bloc = context.read<FillBloc>();
    final name = await _askInspector(context, e.inspector);
    if (name != null) bloc.add(FillInspectorChanged(name));
  }

  void _scrollTo(String key) {
    final ctx = _rowKeys[key]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 300), alignment: 0.2);
    }
  }

  Future<void> _onPrint(BuildContext context, FillState s) async {
    final bloc = context.read<FillBloc>();
    if (!s.isReadOnly) {
      final missing = s.missingKeys;
      if (missing.isNotEmpty) {
        final printAnyway = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('${missing.length} point(s) non renseigné(s)'),
            content: const Text(Strings.completeBeforePrint),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(Strings.printAnyway),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(Strings.done),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (printAnyway != true) {
          bloc.add(const FillMissingHighlighted());
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(missing.first));
          return;
        }
      }
      if (s.entry!.inspector.trim().isEmpty) {
        final name = await _askInspector(context, '');
        if (!mounted || name == null) return;
        bloc.add(FillInspectorChanged(name));
      }
    }
    bloc.add(const FillPrintRequested());
  }

  // ----------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    return BlocListener<FillBloc, FillState>(
      listenWhen: (p, c) =>
          (c.outcome != null && p.outcome != c.outcome) ||
          (c.message != null && p.message != c.message),
      listener: (context, s) {
        final messenger = ScaffoldMessenger.of(context);
        if (s.outcome == FillOutcome.printedPending) {
          messenger.showSnackBar(const SnackBar(content: Text(Strings.printedNowPending)));
          Navigator.of(context).pop();
        } else if (s.message != null) {
          messenger.showSnackBar(SnackBar(content: Text(s.message!)));
        }
      },
      child: BlocBuilder<FillBloc, FillState>(
        builder: (context, s) {
          if (s.status != FillStatus.ready) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          _initControllers(s);
          return _buildForm(context, s);
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context, FillState s) {
    final t = s.template!;
    final total = t.totalItems;
    final done = s.answeredCount;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.title, style: const TextStyle(fontSize: 16)),
        actions: [
          PopupMenuButton<String>(
            tooltip: Strings.helpMenu,
            onSelected: (v) {
              if (v == 'share') context.read<FillBloc>().add(const FillShareRequested());
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'share', child: Text(Strings.sharePdf)),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (s.isReadOnly)
              Card(
                color: cs.secondaryContainer,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(Strings.readOnlyBanner),
                ),
              ),
            _headerCard(context, s),
            for (var si = 0; si < t.sections.length; si++) _section(context, s, si),
            const SizedBox(height: 16),
            _photosCard(context),
            const SizedBox(height: 12),
            _commentCard(context, s),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: HelpTip(
                  message: Strings.helpProgress,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$done / $total', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(value: total == 0 ? 0 : done / total),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              HelpTip(
                message: Strings.helpPrint,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: () => _onPrint(context, s),
                  icon: const Icon(Icons.print),
                  label: Text(s.isReadOnly ? Strings.reprint : Strings.print),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ header card
  Widget _headerCard(BuildContext context, FillState s) {
    final t = s.template!;
    final e = s.entry!;
    final bloc = context.read<FillBloc>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                HelpTip(
                  message: Strings.helpDate,
                  child: ActionChip(
                    avatar: const Icon(Icons.event, size: 18),
                    label: Text('${t.dateLabel} : ${fmtDate(e.inspectionDate)}'),
                    onPressed: s.isReadOnly ? null : () => _pickDate(context, e),
                  ),
                ),
                HelpTip(
                  message: Strings.helpInspector,
                  child: ActionChip(
                    avatar: const Icon(Icons.person, size: 18),
                    label: Text(
                      '${Strings.inspector} : '
                      '${e.inspector.isEmpty ? Strings.inspectorMissing : e.inspector}',
                    ),
                    onPressed: s.isReadOnly ? null : () => _editInspector(context, e),
                  ),
                ),
              ],
            ),
            for (final f in t.fields) ...[
              const SizedBox(height: 10),
              HelpTip(
                message: Strings.helpField,
                child: TextField(
                  controller: _fieldCtrls[f.key],
                  readOnly: s.isReadOnly,
                  decoration: InputDecoration(
                    labelText: f.label,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) => bloc.add(FillFieldChanged(f.key, v)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- section
  Widget _section(BuildContext context, FillState s, int si) {
    final section = s.template!.sections[si];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 0, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  section.title.replaceAll(RegExp(r'\s+'), ' '),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              if (!s.isReadOnly)
                HelpTip(
                  message: Strings.helpAllOk,
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      context.read<FillBloc>().add(FillSectionMarkedAllC(si));
                    },
                    icon: const Icon(Icons.done_all),
                    label: const Text(Strings.allOk),
                  ),
                ),
            ],
          ),
        ),
        for (var ii = 0; ii < section.items.length; ii++)
          _itemRow(context, s, si, ii, section.items[ii]),
      ],
    );
  }

  Widget _itemRow(BuildContext context, FillState s, int si, int ii, String label) {
    final bloc = context.read<FillBloc>();
    final cs = Theme.of(context).colorScheme;
    final k = Entry.key(si, ii);
    final e = s.entry!;
    final a = e.answers[k];
    final missing = s.highlightMissing && a == null;
    final hasNote = (e.notes[k] ?? '').isNotEmpty;
    final noteVisible = _noteOpen.contains(k) || a == Answer.nc || hasNote;

    void answer(Answer value) {
      HapticFeedback.selectionClick();
      bloc.add(FillAnswerSet(k, value));
    }

    return Card(
      key: _rowKeys.putIfAbsent(k, () => GlobalKey()),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: missing ? Colors.amber.shade700 : cs.outlineVariant,
          width: missing ? 2.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HelpTip(
              message: Strings.helpItem,
              child: Text(label,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: HelpTip(
                    message: Strings.helpC,
                    child: AnswerButton(
                      label: 'C',
                      color: _green,
                      selected: a == Answer.c,
                      onTap: s.isReadOnly ? null : () => answer(Answer.c),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HelpTip(
                    message: Strings.helpNc,
                    child: AnswerButton(
                      label: 'NC',
                      color: _red,
                      selected: a == Answer.nc,
                      onTap: s.isReadOnly ? null : () => answer(Answer.nc),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: Strings.helpObservation,
                  onPressed: s.isReadOnly
                      ? null
                      : () => setState(() {
                            _noteOpen.contains(k) ? _noteOpen.remove(k) : _noteOpen.add(k);
                          }),
                  icon: Icon(
                    hasNote ? Icons.edit_note : Icons.add_comment_outlined,
                    color: hasNote || noteVisible ? cs.primary : null,
                  ),
                ),
              ],
            ),
            if (noteVisible) _noteField(context, s, k),
          ],
        ),
      ),
    );
  }

  Widget _noteField(BuildContext context, FillState s, String k) {
    final bloc = context.read<FillBloc>();
    final ctrl = _noteCtrls.putIfAbsent(
      k,
      () => TextEditingController(text: s.entry!.notes[k] ?? ''),
    );

    void applyQuick(String phrase) {
      final cur = ctrl.text.trim();
      final next = cur.isEmpty ? phrase : '$cur, $phrase';
      ctrl.text = next;
      ctrl.selection = TextSelection.collapsed(offset: next.length);
      bloc.add(FillNoteChanged(k, next));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: ctrl,
            readOnly: s.isReadOnly,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            // Android: uses the phone's spell checker (red underline + suggestions).
            spellCheckConfiguration: SpellCheckConfiguration(),
            decoration: const InputDecoration(
              labelText: Strings.observation,
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => bloc.add(FillNoteChanged(k, v)),
          ),
          if (!s.isReadOnly && s.template!.quickNotes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final q in s.template!.quickNotes)
                  HelpTip(
                    message: Strings.helpQuickNote,
                    child: ActionChip(label: Text(q), onPressed: () => applyQuick(q)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- photos
  Widget _photosCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return HelpTip(
      message: Strings.photosHelp,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.photo_camera_outlined, size: 20, color: cs.primary),
                  const SizedBox(width: 8),
                  Text(
                    Strings.photosSection,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                Strings.photosEmptyNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 520 ? 4 : (c.maxWidth >= 340 ? 3 : 2);
                  return GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1,
                    children: [
                      for (var i = 1; i <= 6; i++) _photoSlot(context, i),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoSlot(BuildContext context, int n) {
    final cs = Theme.of(context).colorScheme;
    return HelpTip(
      message: Strings.photoSlotHelp,
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant, width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: cs.outline, size: 26),
            const SizedBox(height: 6),
            Text(
              '${Strings.photoLabel} $n',
              style: TextStyle(fontSize: 12, color: cs.outline, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- comment
  Widget _commentCard(BuildContext context, FillState s) {
    return HelpTip(
      message: Strings.helpComment,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _commentCtrl,
            readOnly: s.isReadOnly,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            spellCheckConfiguration: SpellCheckConfiguration(),
            decoration: InputDecoration(
              labelText: s.template!.commentLabel.replaceAll(':', '').trim(),
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) => context.read<FillBloc>().add(FillCommentChanged(v)),
          ),
        ),
      ),
    );
  }
}
