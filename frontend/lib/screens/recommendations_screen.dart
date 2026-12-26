import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../models/recommendation.dart';
import '../widgets/common_widgets.dart';
import '../widgets/match_card.dart';

class RecommendationsScreen extends StatefulWidget {
  final VoidCallback onProfile;
  const RecommendationsScreen({super.key, required this.onProfile});
  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}
class _RecommendationsScreenState extends State<RecommendationsScreen> {
  late Future<List<Recommendation>> matches = ApiService.instance.recommendations();
  Future<void> refresh() async {
    setState(() => matches = ApiService.instance.recommendations());
    try { await matches; } catch (_) {}
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Recommendation>>(
    future: matches, builder: (context, snapshot) {
      return RefreshIndicator(onRefresh: refresh, child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Container(padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: const Color(0xFFE2F1ED), borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.fact_check_outlined, color: teal),
                SizedBox(width: 8), Expanded(child: Text('Personalized recommendations',
                  style: TextStyle(color: navy, fontSize: 17, fontWeight: FontWeight.bold)))]),
              const SizedBox(height: 8),
              const Text('These are potential matches based on your profile and our limited set of rules. They are not confirmed eligibility or a complete list of schemes.'),
              TextButton(onPressed: widget.onProfile, child: const Text('Update my profile')),
            ])),
          const SizedBox(height: 16),
          if (snapshot.connectionState != ConnectionState.done)
            const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator()))
          else if (snapshot.hasError)
            ErrorPanel(message: snapshot.error.toString(), retry: refresh)
          else if ((snapshot.data ?? []).isEmpty)
            const EmptyPanel(icon: Icons.fact_check_outlined, title: 'No potential matches',
              detail: 'Complete your profile or explore the full scheme catalogue. Other schemes may still be available.')
          else ...[
            Text('${snapshot.data!.length} potential matches', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: navy)),
            const SizedBox(height: 10),
            ...snapshot.data!.map((m) => MatchCard(match: m)),
          ],
        ],
      ));
    },
  );
}
