import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/core/widgets/help_tip.dart';
import 'package:checkly/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:checkly/injection_container.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsBloc>()..add(const SettingsStarted()),
      child: Scaffold(
        appBar: AppBar(title: const Text(Strings.settingsTab)),
        body: BlocConsumer<SettingsBloc, SettingsState>(
          listenWhen: (p, c) => c.message != null && p.message != c.message,
          listener: (context, state) => ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message!))),
          builder: (context, state) {
            if (!state.loaded) return const Center(child: CircularProgressIndicator());
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  Strings.authorSection,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _NameField(initial: state.inspectorName),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NameField extends StatefulWidget {
  const _NameField({required this.initial});

  final String initial;

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final TextEditingController _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HelpTip(
      message: Strings.helpAuthor,
      child: TextField(
        controller: _ctrl,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: Strings.authorLabel,
          helperText: Strings.authorHelp,
          helperMaxLines: 2,
          border: OutlineInputBorder(),
        ),
        onChanged: (v) => context.read<SettingsBloc>().add(SettingsInspectorChanged(v)),
      ),
    );
  }
}
