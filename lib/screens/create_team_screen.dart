import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../main.dart' show baseUrl;

class CreateTeamScreen extends StatefulWidget {
  final String token;
  const CreateTeamScreen({super.key, required this.token});
  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _name       = TextEditingController();
  final _desc       = TextEditingController();
  String _domain    = 'AI/ML';
  int _maxSize      = 4;
  bool _loading     = false;

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/teams'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${widget.token}'},
        body: jsonEncode({
          'name': _name.text.trim(),
          'description': _desc.text.trim(),
          'domain': _domain,
          'maxSize': _maxSize,
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        final body = jsonDecode(res.body);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(body['message'] ?? 'Failed to create team'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Could not reach server'),
        backgroundColor: AppColors.red,
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() { _name.dispose(); _desc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Text('Create a Team', style: GoogleFonts.outfit(
            fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2]))),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 8),

            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.greenMid),
              ),
              child: Row(children: [
                const Text('👥', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Start a Team', style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
                  Text('You will be the team leader', style: GoogleFonts.dmSans(
                      fontSize: 12, color: AppColors.muted)),
                ])),
              ]),
            ),
            const SizedBox(height: 24),

            _Label('Team Name'),
            _Field(ctrl: _name, hint: 'e.g. Code Crushers', required: true),

            _Label('Description'),
            _Field(ctrl: _desc, hint: 'What are you building?', maxLines: 3),

            _Label('Domain'),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DropdownButtonFormField<String>(
                value: _domain,
                onChanged: (v) => setState(() => _domain = v ?? 'AI/ML'),
                style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
                decoration: _dec(),
                items: ['AI/ML', 'Web Dev', 'Data Science', 'Mobile', 'Cybersecurity', 'Other']
                    .map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              ),
            ),

            _Label('Team Size Limit'),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Max members', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$_maxSize', style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white)),
                  ),
                ]),
                Slider(
                  value: _maxSize.toDouble(),
                  min: 2, max: 10,
                  divisions: 8,
                  activeColor: AppColors.green1,
                  onChanged: (v) => setState(() => _maxSize = v.round()),
                ),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('2', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                  Text('10', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                ]),
              ]),
            ),
            const SizedBox(height: 32),

            GestureDetector(
              onTap: _loading ? null : _create,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.3),
                      blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: Center(
                  child: _loading
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Create Team', style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _Label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.text)),
  );

  Widget _Field({required TextEditingController ctrl, required String hint,
      bool required = false, int maxLines = 1}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl, maxLines: maxLines,
        style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
        validator: required ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
        decoration: _dec().copyWith(hintText: hint,
            hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
      ),
    );

  InputDecoration _dec() => InputDecoration(
    filled: true, fillColor: AppColors.card,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}