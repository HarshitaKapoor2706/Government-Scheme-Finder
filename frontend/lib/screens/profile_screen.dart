import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';
import '../utils/json_utils.dart';
import '../models/user_profile.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onSaved;
  const ProfileScreen({super.key, required this.onSaved});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  final form = GlobalKey<FormState>();
  final age = TextEditingController(), income = TextEditingController(), family = TextEditingController();
  String? gender, state, occupation, social, error;
  String name = '', email = '';
  bool loading = true, saving = false, loaded = false;
  @override
  void initState() { super.initState(); load(); }
  @override
  void dispose() { age.dispose(); income.dispose(); family.dispose(); super.dispose(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final p = await ApiService.instance.profile();
      if (!mounted) return;
      setState(() {
        name = p.name; email = p.email;
        age.text = str(p.age); income.text = str(p.annualIncome); family.text = str(p.familyIncome);
        gender = p.gender; state = p.state;
        occupation = p.occupation; social = p.socialCategory;
        loaded = true;
      });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
  Future<void> save() async {
    if (!(form.currentState?.validate() ?? false)) return;
    setState(() { saving = true; error = null; });
    try {
      await ApiService.instance.saveProfile(UserProfile(
        age: int.tryParse(age.text.trim()), gender: gender, state: state,
        annualIncome: num.tryParse(income.text.trim()),
        familyIncome: num.tryParse(family.text.trim()),
        occupation: occupation, socialCategory: social,
      ));
      if (!mounted) return;
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved. Open Matches to refresh recommendations.')));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String? incomeValidator(String? v) {
    if (str(v).isEmpty) return null;
    final n = num.tryParse(str(v));
    return n == null || !n.isFinite || n < 0 ? 'Enter a valid non-negative amount' : null;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (!loaded) return Center(child: Padding(padding: const EdgeInsets.all(20),
      child: ErrorPanel(message: error ?? 'Could not load profile', retry: load)));
    return Form(key: form, child: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
        color: navy, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          const CircleAvatar(radius: 27, backgroundColor: Color(0xFFE2F1ED), child: Icon(Icons.person_outline, color: navy, size: 30)),
          const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name.isEmpty ? 'Your account' : name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 21)),
            Text(email, style: const TextStyle(color: Color(0xFFDBE8EF))),
          ])),
        ])),
      const SizedBox(height: 20),
      const Text('Eligibility profile', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: navy)),
      const SizedBox(height: 5),
      const Text('Add the information you are comfortable sharing. Missing fields may make matches less accurate.',
        style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 16),
      TextFormField(controller: age, enabled: !saving, keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(labelText: 'Age (years)'),
        validator: (v) {
          if (str(v).isEmpty) return null;
          final n = int.tryParse(str(v));
          return n == null || n < 0 || n > 120 ? 'Enter an age from 0 to 120' : null;
        }),
      const SizedBox(height: 12),
      ChoiceField(label: 'Gender', value: gender, values: const ['Female', 'Male', 'Other'],
        onChanged: saving ? null : (v) => setState(() => gender = v)),
      const SizedBox(height: 12),
      ChoiceField(label: 'State / union territory', value: state, values: states,
        onChanged: saving ? null : (v) => setState(() => state = v)),
      const SizedBox(height: 12),
      TextFormField(controller: income, enabled: !saving,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Personal annual income (₹)'), validator: incomeValidator),
      const SizedBox(height: 12),
      TextFormField(controller: family, enabled: !saving,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Family annual income (₹)'), validator: incomeValidator),
      const SizedBox(height: 12),
      ChoiceField(label: 'Occupation', value: occupation,
        values: const ['Student', 'Farmer', 'Street Vendor', 'Unemployed', 'Employed', 'Self Employed', 'Business Owner', 'Retired', 'Other'],
        onChanged: saving ? null : (v) => setState(() => occupation = v)),
      const SizedBox(height: 12),
      ChoiceField(label: 'Social category', value: social,
        values: const ['General', 'SC', 'ST', 'OBC', 'EBC', 'EWS', 'Other'],
        onChanged: saving ? null : (v) => setState(() => social = v)),
      const SizedBox(height: 18),
      if (error != null) ErrorPanel(message: error!),
      FilledButton.icon(onPressed: saving ? null : save,
        icon: saving ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.save_outlined), label: Text(saving ? 'Saving…' : 'Save profile')),
      const SizedBox(height: 8),
    ]));
  }
}
