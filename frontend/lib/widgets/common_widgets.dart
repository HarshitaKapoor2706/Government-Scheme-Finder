import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../utils/json_utils.dart';

class ChoiceField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> values;
  final ValueChanged<String?>? onChanged;
  const ChoiceField({super.key, required this.label, this.value, required this.values, this.onChanged});
  @override
  Widget build(BuildContext context) {
    final options = <String>{...values, if (value != null && value!.isNotEmpty) value!}.toList();
    return InputDecorator(
      decoration: InputDecoration(labelText: label, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6)),
      child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        isExpanded: true, value: value, hint: const Text('Not specified'),
        items: options.map((x) => DropdownMenuItem<String>(value: x,
          child: Text(x, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: onChanged,
        selectedItemBuilder: (context) => options.map((x) => Align(
          alignment: Alignment.centerLeft, child: Text(x, overflow: TextOverflow.ellipsis))).toList(),
        icon: Row(mainAxisSize: MainAxisSize.min, children: [
          if (value != null && onChanged != null) IconButton(tooltip: 'Clear $label',
            onPressed: () => onChanged!(null), icon: const Icon(Icons.close, size: 18)),
          const Icon(Icons.keyboard_arrow_down),
        ]),
      )),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final IconData? icon;
  const Tag({super.key, required this.text, this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: const Color(0xFFE3F0ED), borderRadius: BorderRadius.circular(8)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 14, color: teal), const SizedBox(width: 4)],
      Flexible(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: navy, fontWeight: FontWeight.w600))),
    ]),
  );
}

class ConditionLine extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const ConditionLine({super.key, required this.icon, required this.color, required this.text});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 7),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 19), const SizedBox(width: 8), Expanded(child: Text(text)),
    ]));
}

class InfoSection extends StatelessWidget {
  final String title, value;
  final IconData icon;
  const InfoSection({super.key, required this.title, required this.icon, required this.value});
  @override
  Widget build(BuildContext context) {
    final content = clean(value);
    return Card(color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 10),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, color: teal, size: 21), const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: navy)))]),
          const SizedBox(height: 10),
          SelectableText(content.isEmpty || content == '-' ? 'Not available in the dataset.' : content,
            style: const TextStyle(height: 1.55)),
        ],
      )));
  }
}

class EmptyPanel extends StatelessWidget {
  final IconData icon;
  final String title, detail;
  const EmptyPanel({super.key, required this.icon, required this.title, required this.detail});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(20),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 48, color: Colors.black38), const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
      const SizedBox(height: 5), Text(detail, textAlign: TextAlign.center),
    ]));
}

class ErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback? retry;
  const ErrorPanel({super.key, required this.message, this.retry});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: const Color(0xFFFFEAE7), borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.error_outline, color: Color(0xFF9C3128)), const SizedBox(width: 8),
        Expanded(child: Text(message, style: const TextStyle(color: Color(0xFF9C3128)))),
      ]),
      if (retry != null) TextButton(onPressed: retry, child: const Text('Try again')),
    ]),
  );
}
