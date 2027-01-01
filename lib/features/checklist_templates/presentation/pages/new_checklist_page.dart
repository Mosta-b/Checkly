import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/core/widgets/help_tip.dart';
import 'package:checkly/features/checklist_templates/presentation/bloc/templates_bloc.dart';
import 'package:checkly/features/entries/presentation/pages/fill_page.dart';

class NewChecklistPage extends StatelessWidget {
  const NewChecklistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.chooseChecklist)),
      body: BlocBuilder<TemplatesBloc, TemplatesState>(
        builder: (context, state) {
          switch (state.status) {
            case TemplatesStatus.initial:
            case TemplatesStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case TemplatesStatus.failure:
              return Center(child: Text(state.message ?? Strings.noTemplates));
            case TemplatesStatus.loaded:
              if (state.templates.isEmpty) {
                return const Center(child: Text(Strings.noTemplates));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: state.templates.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                      child: Row(
                        children: [
                          Icon(Icons.touch_app_outlined,
                              size: 18, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              Strings.helpHint,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  final t = state.templates[i - 1];
                  return HelpTip(
                    message: Strings.helpTemplate,
                    child: Card(
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        leading: const Icon(Icons.fact_check, size: 32),
                        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${t.code}  ·  ${t.totalItems} points'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => FillPage(template: t)),
                        ),
                      ),
                    ),
                  );
                },
              );
          }
        },
      ),
    );
  }
}
