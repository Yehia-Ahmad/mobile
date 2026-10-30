import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import '../../shared/widgets/common_widgets.dart';

class SeoFieldsForm extends StatefulWidget {
  const SeoFieldsForm({required this.entityName, this.initial, this.entityId, super.key});
  final String entityName;
  final Json? initial;
  final String? entityId;
  @override
  SeoFieldsFormState createState() => SeoFieldsFormState();
}

class SeoFieldsFormState extends State<SeoFieldsForm> {
  late final Map<String, TextEditingController> fields = Map.fromEntries([
    for (final key in const [
      'arName', 'arDescription', 'arShortDescription', 'arSlug', 'arImageAlt',
      'enName', 'enDescription', 'enShortDescription', 'enSlug', 'enImageAlt',
      'arMetaTitle', 'arMetaDescription', 'arKeywords', 'enMetaTitle', 'enMetaDescription', 'enKeywords',
      'sitemapPriority', 'sitemapChangeFrequency',
    ]) MapEntry(key, TextEditingController(text: _initialValue(key))),
  ]);
  bool robotsIndex = true;
  bool robotsFollow = true;
  bool includeInSitemap = true;

  String _initialValue(String key) {
    final source = widget.initial ?? {};
    final translations = source['translations'] is Map ? source['translations'] as Map : const {};
    final seo = source['seo'] is Map ? source['seo'] as Map : const {};
    final parts = key.split(RegExp(r'(?=[A-Z])'));
    final language = parts.first;
    final field = parts.skip(1).join().replaceFirstMapped(RegExp(r'^[A-Z]'), (m) => m.group(0)!.toLowerCase());
    final group = key.contains('Meta') || key.contains('Keywords') ? seo[language] : translations[language];
    final value = group is Map ? group[field] : null;
    if (value is List) return value.join(', ');
    if (key == 'sitemapPriority') return '${seo['sitemapPriority'] ?? 0.7}';
    if (key == 'sitemapChangeFrequency') return '${seo['sitemapChangeFrequency'] ?? 'weekly'}';
    if (key == 'arName' && value == null) return '${source['name'] ?? ''}';
    if (key == 'enName' && value == null) return '${source['name'] ?? ''}';
    return '${value ?? ''}';
  }

  @override
  void initState() {
    super.initState();
    final seo = widget.initial?['seo'];
    if (seo is Map) {
      robotsIndex = seo['robotsIndex'] != false;
      robotsFollow = seo['robotsFollow'] != false;
      includeInSitemap = seo['includeInSitemap'] != false;
    }
  }

  @override
  void dispose() { for (final controller in fields.values) controller.dispose(); super.dispose(); }

  String _slug(String value, String language) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    if (language == 'ar') return trimmed.replaceAll(RegExp(r'\s+'), '-');
    return trimmed.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s-]'), '').replaceAll(RegExp(r'\s+'), '-').replaceAll(RegExp(r'-+'), '-');
  }

  List<String> _keywords(String value) => value.split(',').map((item) => item.trim()).where((item) => item.isNotEmpty).toSet().toList();

  bool validate(BuildContext context) {
    final arSlug = fields['arSlug']!.text.trim();
    final enSlug = fields['enSlug']!.text.trim();
    if (fields['arName']!.text.trim().isEmpty || fields['enName']!.text.trim().isEmpty) { showMessage(context, context.l10n.requiredField, error: true); return false; }
    if (arSlug.isNotEmpty && enSlug.isNotEmpty && (arSlug.length > 180 || enSlug.length > 180)) { showMessage(context, 'Slug must be 180 characters or less', error: true); return false; }
    final priority = double.tryParse(fields['sitemapPriority']!.text);
    if (priority == null || priority < 0 || priority > 1) { showMessage(context, 'Sitemap priority must be between 0 and 1', error: true); return false; }
    return true;
  }

  Json toPayload() {
    final arName = fields['arName']!.text.trim();
    final enName = fields['enName']!.text.trim();
    final arSlug = fields['arSlug']!.text.trim().isEmpty ? _slug(arName, 'ar') : fields['arSlug']!.text.trim();
    final enSlug = fields['enSlug']!.text.trim().isEmpty ? _slug(enName, 'en') : fields['enSlug']!.text.trim();
    Json translation(String lang, String name, String slug) => {'name': name, 'description': fields['${lang}Description']!.text.trim(), 'shortDescription': fields['${lang}ShortDescription']!.text.trim(), 'slug': slug, 'imageAlt': fields['${lang}ImageAlt']!.text.trim()};
    return {'translations': {'ar': translation('ar', arName, arSlug), 'en': translation('en', enName, enSlug)}, 'seo': SeoPayload(ar: {'metaTitle': fields['arMetaTitle']!.text.trim(), 'metaDescription': fields['arMetaDescription']!.text.trim(), 'keywords': _keywords(fields['arKeywords']!.text)}, en: {'metaTitle': fields['enMetaTitle']!.text.trim(), 'metaDescription': fields['enMetaDescription']!.text.trim(), 'keywords': _keywords(fields['enKeywords']!.text)}, robotsIndex: robotsIndex, robotsFollow: robotsFollow, includeInSitemap: includeInSitemap, sitemapPriority: double.parse(fields['sitemapPriority']!.text), sitemapChangeFrequency: fields['sitemapChangeFrequency']!.text.trim().isEmpty ? 'weekly' : fields['sitemapChangeFrequency']!.text.trim()).toJson()};
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(title: Text('${widget.entityName} SEO & translations'), initiallyExpanded: true, childrenPadding: const EdgeInsets.all(12), children: [
    _section(context, 'Arabic', ['arName', 'arDescription', 'arShortDescription', 'arSlug', 'arImageAlt', 'arMetaTitle', 'arMetaDescription', 'arKeywords']),
    _section(context, 'English', ['enName', 'enDescription', 'enShortDescription', 'enSlug', 'enImageAlt', 'enMetaTitle', 'enMetaDescription', 'enKeywords']),
    SwitchListTile(title: const Text('Robots index'), value: robotsIndex, onChanged: (v) => setState(() => robotsIndex = v)),
    SwitchListTile(title: const Text('Robots follow'), value: robotsFollow, onChanged: (v) => setState(() => robotsFollow = v)),
    SwitchListTile(title: const Text('Include in sitemap'), value: includeInSitemap, onChanged: (v) => setState(() => includeInSitemap = v)),
    _input('sitemapPriority', 'Sitemap priority', number: true),
    _input('sitemapChangeFrequency', 'Sitemap change frequency'),
  ]);

  Widget _section(BuildContext context, String title, List<String> keys) => ExpansionTile(title: Text(title), children: [for (final key in keys) _input(key, _label(key), multiline: key.contains('Description') || key.contains('Keywords'))]);
  Widget _input(String key, String label, {bool multiline = false, bool number = false}) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: fields[key], maxLines: multiline ? 3 : 1, keyboardType: number ? TextInputType.number : TextInputType.text, decoration: InputDecoration(labelText: label)));
  String _label(String key) {
    final spaced = key.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(1)}');
    return spaced.isEmpty ? spaced : '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }
}
