import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../utils/json_utils.dart';
import '../models/recommendation.dart';
import '../screens/scheme_detail_screen.dart';
import 'common_widgets.dart';
import '../utils/links.dart';

class MatchCard extends StatelessWidget {
  final Recommendation match;
  const MatchCard({super.key, required this.match});
  @override
  Widget build(BuildContext context) {
    final conditions = match.matchedConditions;
    final pending = match.pendingConditions;
    final unmatched = match.unmatchedConditions;
    final link = match.officialLink;
    final status = match.status;
    return Card(
      color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8EF))),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tag(text: status == 'NOT_MATCH' || status == 'NOT_ELIGIBLE'
              ? 'Not matched' : 'Potential match', icon: Icons.info_outline),
          const SizedBox(height: 9),
          Text(match.schemeName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: navy)),
          const SizedBox(height: 10),
          if (!match.verified)
            const Text('Rules not officially verified', style: TextStyle(color: Color(0xFF965A13), fontWeight: FontWeight.w600)),
          for (final c in conditions) ConditionLine(icon: Icons.check_circle_outline, color: teal, text: c),
          for (final c in unmatched) ConditionLine(icon: Icons.cancel_outlined, color: Colors.red.shade700, text: c),
          for (final c in pending) ConditionLine(icon: Icons.info_outline, color: const Color(0xFF965A13), text: c),
          if (match.additionalConditions.isNotEmpty) ...[
            const Divider(),
            const Text('Other requirements to check', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(clean(match.additionalConditions), style: const TextStyle(height: 1.45)),
          ],
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, children: [
            if (match.schemeId != null) OutlinedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) =>
                SchemeDetailScreen(id: match.schemeId!, officialLink: link))),
              child: const Text('View scheme')),
            if (link.isNotEmpty) TextButton.icon(onPressed: () => openLink(context, link),
              icon: const Icon(Icons.open_in_new, size: 17), label: const Text('Official source')),
          ]),
        ],
      )),
    );
  }
}
