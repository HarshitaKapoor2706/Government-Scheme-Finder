import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';
import '../models/scheme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/scheme_card.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final search = TextEditingController();
  String? state, category, level, error;
  String activeKeyword = '';
  List<Scheme> items = [];
  int page = 0, total = 0, generation = 0;
  bool busy = true, loadingMore = false, last = true;

  @override
  void initState() { super.initState(); load(); }
  @override
  void dispose() { search.dispose(); super.dispose(); }

  Future<void> load({bool more = false}) async {
    if (more && (loadingMore || busy || last)) return;
    final current = ++generation;
    final nextPage = more ? page + 1 : 0;
    if (!more) activeKeyword = search.text.trim();
    setState(() {
      error = null;
      if (more) { loadingMore = true; } else {
        busy = true; loadingMore = false; items = []; total = 0;
      }
    });
    try {
      final data = await ApiService.instance.schemes(
        page: nextPage, keyword: activeKeyword, state: state, category: category, level: level,
      );
      if (!mounted || generation != current) return;
      final content = data.content;
      setState(() {
        items = more ? [...items, ...content] : content;
        page = nextPage;
        total = data.totalElements ?? items.length;
        final pages = data.totalPages;
        last = data.last == true || content.isEmpty ||
            (pages != null ? page + 1 >= pages : content.length < 15);
      });
    } catch (e) {
      if (mounted && generation == current) setState(() => error = e.toString());
    } finally {
      if (mounted && generation == current) setState(() { busy = false; loadingMore = false; });
    }
  }

  Future<void> filters() async {
    String? s = state, c = category, l = level;
    final apply = await showModalBottomSheet<bool>(context: context, isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(builder: (context, update) => SafeArea(child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Filter schemes', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 18),
            ChoiceField(label: 'State', value: s, values: states, onChanged: (v) => update(() => s = v)),
            const SizedBox(height: 12),
            ChoiceField(label: 'Category', value: c, values: categories, onChanged: (v) => update(() => c = v)),
            const SizedBox(height: 12),
            ChoiceField(label: 'Level', value: l, values: const ['Central', 'State'], onChanged: (v) => update(() => l = v)),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apply filters')),
            TextButton(onPressed: () => update(() { s = null; c = null; l = null; }), child: const Text('Clear filters')),
          ],
        )),
      ))),
    );
    if (apply == true && mounted) {
      setState(() { state = s; category = c; level = l; });
      load();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 12), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (MediaQuery.of(context).viewInsets.bottom == 0) ...[
          Container(width: double.infinity, padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(20)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.account_balance_outlined, color: Color(0xFF9FE4D6), size: 32),
              SizedBox(height: 12),
              Text('Find the right opportunity.', style: TextStyle(
                color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)),
              SizedBox(height: 7),
              Text('Browse central and state government schemes.', style: TextStyle(color: Color(0xFFD9E8F1))),
            ])),
          const SizedBox(height: 14),
          ],
          Row(children: [
            Expanded(child: TextField(controller: search, textInputAction: TextInputAction.search,
              onSubmitted: (_) => load(),
              decoration: InputDecoration(hintText: 'Search scheme name',
                prefixIcon: IconButton(icon: const Icon(Icons.search), tooltip: 'Search', onPressed: () => load()),
                suffixIcon: IconButton(tooltip: 'Clear search', icon: const Icon(Icons.close),
                  onPressed: () { search.clear(); load(); })))),
            const SizedBox(width: 8),
            IconButton.filledTonal(onPressed: filters, icon: const Icon(Icons.tune), tooltip: 'Filters'),
          ]),
          if (state != null || category != null || level != null) ...[
            const SizedBox(height: 5),
            Wrap(spacing: 6, children: [
              if (state != null) InputChip(label: Text(state!), onDeleted: () { setState(() => state = null); load(); }),
              if (category != null) InputChip(label: Text(category!), onDeleted: () { setState(() => category = null); load(); }),
              if (level != null) InputChip(label: Text(level!), onDeleted: () { setState(() => level = null); load(); }),
            ]),
          ],
          if (!busy && error == null) Padding(padding: const EdgeInsets.only(top: 10),
            child: Text('$total schemes found', style: const TextStyle(color: Colors.black54))),
        ],
      )),
      Expanded(child: busy
        ? const Center(child: CircularProgressIndicator())
        : items.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(20), child: error != null
              ? ErrorPanel(message: error!, retry: () => load())
              : const EmptyPanel(icon: Icons.search_off, title: 'No schemes found', detail: 'Try a different search or filter.')))
          : RefreshIndicator(onRefresh: () => load(), child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length + 1,
              itemBuilder: (context, i) {
                if (i < items.length) return SchemeCard(scheme: items[i]);
                return Column(children: [
                  if (error != null) ErrorPanel(message: error!, retry: () => load(more: true)),
                  if (loadingMore) const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())
                  else if (!last && error == null) OutlinedButton(onPressed: () => load(more: true), child: const Text('Load more')),
                ]);
              },
            )),
      ),
    ],
  );
}
