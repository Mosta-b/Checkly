import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:checkly/core/error/exceptions.dart';
import 'package:checkly/features/checklist_templates/data/models/template_model.dart';

abstract class TemplateLocalDataSource {
  /// Reads every assets/templates/*.json.
  /// To add a checklist: drop its JSON file in that folder, nothing else.
  Future<List<TemplateModel>> getTemplates();
}

class TemplateLocalDataSourceImpl implements TemplateLocalDataSource {
  @override
  Future<List<TemplateModel>> getTemplates() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final paths = manifest
          .listAssets()
          .where((a) => a.startsWith('assets/templates/') && a.endsWith('.json'))
          .toList()
        ..sort();
      final result = <TemplateModel>[];
      for (final path in paths) {
        final raw = await rootBundle.loadString(path);
        result.add(TemplateModel.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      }
      return result;
    } catch (e) {
      throw TemplateException('Modèles illisibles : $e');
    }
  }
}
