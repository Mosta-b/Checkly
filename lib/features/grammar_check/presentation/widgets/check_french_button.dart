import 'package:flutter/material.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/features/grammar_check/domain/entities/grammar_issue.dart';
import 'package:checkly/features/grammar_check/domain/usecases/check_french.dart';
import 'package:checkly/injection_container.dart';

/// Checks the text of [controller] and lets the user apply corrections.
class CheckFrenchButton extends StatefulWidget {
  const CheckFrenchButton({super.key, required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<CheckFrenchButton> createState() => _CheckFrenchButtonState();
}

class _CheckFrenchButtonState extends State<CheckFrenchButton> {
  bool _busy = false;

  Future<void> _check() async {
    final text = widget.controller.text;
    if (text.trim().isEmpty) return;
    setState(() => _busy = true);
    final result = await sl<CheckFrench>()(text);
    if (!mounted) return;
    setState(() => _busy = false);
    // The text changed while waiting: positions would be wrong.
    if (widget.controller.text != text) return;

    result.fold(
      (failure) => _say(failure.message),
      (issues) {
        if (issues.isEmpty) {
          _say(Strings.noMistakes);
          return;
        }
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _IssuesSheet(
            text: text,
            issues: issues,
            onChanged: (value) {
              widget.controller.text = value;
              widget.onChanged(value);
            },
          ),
        );
      },
    );
  }

  void _say(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _busy ? null : _check,
      icon: _busy
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.spellcheck),
      label: const Text(Strings.checkFrench),
    );
  }
}

class _IssuesSheet extends StatefulWidget {
  const _IssuesSheet({required this.text, required this.issues, required this.onChanged});

  final String text;
  final List<GrammarIssue> issues;
  final ValueChanged<String> onChanged;

  @override
  State<_IssuesSheet> createState() => _IssuesSheetState();
}

class _IssuesSheetState extends State<_IssuesSheet> {
  late String _text = widget.text;
  late List<GrammarIssue> _issues = widget.issues;

  void _apply(GrammarIssue issue, String replacement) {
    final end = issue.offset + issue.length;
    final delta = replacement.length - issue.length;
    setState(() {
      _text = _text.replaceRange(issue.offset, end, replacement);
      // Keep the other issues aligned; drop those overlapping this one.
      _issues = [
        for (final other in _issues)
          if (other.offset + other.length <= issue.offset)
            other
          else if (other.offset >= end)
            other.shifted(delta),
      ];
    });
    widget.onChanged(_text);
    if (_issues.isEmpty) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            for (final issue in _issues)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _text.substring(issue.offset, issue.offset + issue.length),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(issue.message),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final r in issue.replacements)
                            ActionChip(label: Text(r), onPressed: () => _apply(issue, r)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(Strings.grammarCredit, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
