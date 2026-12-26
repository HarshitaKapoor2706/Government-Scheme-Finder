import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';
import '../utils/json_utils.dart';
import '../models/scheme.dart';
import '../widgets/common_widgets.dart';
import '../utils/links.dart';

class SchemeDetailScreen extends StatefulWidget {
  final int id;
  final Scheme? initial;
  final String? officialLink;
  const SchemeDetailScreen({super.key, required this.id, this.initial, this.officialLink});
  @override
  State<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends State<SchemeDetailScreen> {
  late Future<Scheme> data = ApiService.instance.scheme(widget.id);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scheme details')),
    body: FutureBuilder<Scheme>(future: data, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(20),
        child: ErrorPanel(message: snapshot.error.toString(),
          retry: () => setState(() => data = ApiService.instance.scheme(widget.id)))));
      final s = snapshot.data ?? widget.initial ?? const Scheme();
      final official = str(widget.officialLink);
      final location = s.state.map((s) => s.toLowerCase() == 'all' ? 'All India' : s).join(', ');
      return ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.account_balance_outlined, color: Colors.white),
            const SizedBox(height: 13),
            Text(s.schemeName, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 9),
            Text([s.level, location].where((e) => e.isNotEmpty).join(' • '),
              style: const TextStyle(color: Color(0xFFDBE8EF))),
          ])),
        const SizedBox(height: 12),
        InfoSection(title: 'About the scheme', icon: Icons.info_outline, value: s.details),
        InfoSection(title: 'Benefits', icon: Icons.volunteer_activism_outlined, value: s.benefits),
        InfoSection(title: 'Eligibility criteria', icon: Icons.fact_check_outlined, value: s.eligibilityCriteria),
        InfoSection(title: 'How to apply', icon: Icons.assignment_outlined, value: s.applicationProcess),
        if (s.nodalMinistry.isNotEmpty)
          InfoSection(title: 'Responsible ministry', icon: Icons.account_balance_outlined, value: s.nodalMinistry),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => openLink(context, official.isNotEmpty ? official : 'https://www.myscheme.gov.in/'),
          icon: const Icon(Icons.open_in_new),
          label: Text(official.isNotEmpty ? 'Open official scheme source' : 'Find scheme on myScheme'),
        ),
        const SizedBox(height: 12),
        const Text('Source: myScheme dataset. Requirements, availability and application dates may change. Confirm on the official government website.',
          style: TextStyle(color: Colors.black54, fontSize: 12)),
      ]);
    }),
  );
}
