import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/features/entries/presentation/bloc/entries/entries_bloc.dart';
import 'package:checkly/features/entries/presentation/widgets/entry_card.dart';

/// Everything not signed yet: not printed first, then printed and waiting
/// for the signature.
class PendingPage extends StatelessWidget {
  const PendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.pendingTab)),
      body: BlocBuilder<EntriesBloc, EntriesState>(
        builder: (context, state) {
          final notPrinted = state.notPrinted;
          final printed = state.printedWaiting;
          if (notPrinted.isEmpty && printed.isEmpty) {
            return const Center(child: Text(Strings.nothingPending));
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (notPrinted.isNotEmpty) ...[
                _Header('${Strings.notPrinted} (${notPrinted.length})'),
                for (final e in notPrinted) EntryCard(key: ValueKey(e.id), entry: e),
              ],
              if (printed.isNotEmpty) ...[
                _Header('${Strings.printedNotSigned} (${printed.length})'),
                for (final e in printed) EntryCard(key: ValueKey(e.id), entry: e),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      );
}
