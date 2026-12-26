import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../models/scheme.dart';
import '../screens/scheme_detail_screen.dart';
import 'common_widgets.dart';

class SchemeCard extends StatelessWidget {
  final Scheme scheme;
  const SchemeCard({super.key, required this.scheme});
  @override
  Widget build(BuildContext context) {
    final title = scheme.schemeName;
    final subtitle = scheme.category.join(' • ');
    final coverage = scheme.state.map((s) => s.toLowerCase() == 'all' ? 'All India' : s).join(', ');
    return Card(
      color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8EF))),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: scheme.schemeId == null ? null : () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SchemeDetailScreen(id: scheme.schemeId!, initial: scheme))),
        child: Padding(padding: const EdgeInsets.all(16), child: Row(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFE8F1F4), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.description_outlined, color: navy)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title.isEmpty ? 'Government scheme' : title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: navy)),
              if (subtitle.isNotEmpty) ...[const SizedBox(height: 6),
                Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54))],
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                if (scheme.level.isNotEmpty) Tag(text: scheme.level),
                if (coverage.isNotEmpty) Tag(text: coverage, icon: Icons.location_on_outlined),
              ]),
            ])),
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        )),
      ),
    );
  }
}
