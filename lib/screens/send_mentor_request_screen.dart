import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../main.dart' show baseUrl;

class SendMentorRequestScreen extends StatefulWidget {
  final Map<String, dynamic> team;
  const SendMentorRequestScreen({super.key, required this.team});
  @override
  State<SendMentorRequestScreen> createState() => _SendMentorRequestScreenState();
}

class _SendMentorRequestScreenState extends State<SendMentorRequestScreen> {
  final _formKey         = GlobalKey<FormState>();
  final _projectTitle    = TextEditingController();
  final _projectDesc     = TextEditingController();
  final _message         = TextEditingController();
  final _docUrl          = TextEditingController();

  List<dynamic> _mentors     = [];
  Set<String> _requestedMentorIds = {};
  Map<String, dynamic>? _selectedMentor;
  bool _loading              = false;
  bool _loadingMentors       = true;

  @override
  void initState() {
    super.initState();
    _projectTitle.text = widget.team['projectTitle'] ?? '';
    _projectDesc.text  = widget.team['projectDescription'] ?? '';
    final ids = widget.team['requestedMentorIds'];
    if (ids is List) {
      _requestedMentorIds = ids.map((e) => e.toString()).toSet();
    }
    _loadMentors();
  }

  @override
  void dispose() {
    _projectTitle.dispose();
    _projectDesc.dispose();
    _message.dispose();
    _docUrl.dispose();
    super.dispose();
  }

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'Authorization': 'Bearer ${prefs.getString('token') ?? ''}',
      'Content-Type': 'application/json',
    };
  }

  Future<void> _loadMentors() async {
    try {
      final h = await _headers();
      final res = await http.get(Uri.parse('$baseUrl/mentors'), headers: h);
      if (mounted && res.statusCode == 200) {
        setState(() { _mentors = jsonDecode(res.body); _loadingMentors = false; });
      } else {
        setState(() => _loadingMentors = false);
      }
    } catch (_) { if (mounted) setState(() => _loadingMentors = false); }
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMentor == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select a mentor'), backgroundColor: AppColors.red));
      return;
    }
    setState(() => _loading = true);
    try {
      final h = await _headers();
      final res = await http.post(
        Uri.parse('$baseUrl/teams/${widget.team['_id']}/mentor-request'),
        headers: h,
        body: jsonEncode({
          'mentorId':           _selectedMentor!['_id'],
          'projectTitle':       _projectTitle.text.trim(),
          'projectDescription': _projectDesc.text.trim(),
          'message':            _message.text.trim(),
          'projectDocUrl':      _docUrl.text.trim().isEmpty ? null : _docUrl.text.trim(),
          'projectDocName':     _docUrl.text.trim().isEmpty ? null : 'Project Document',
        }),
      );
      if (!mounted) return;
      final body = jsonDecode(res.body);
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Request sent to ${_selectedMentor!['firstName']}! 🎉',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
          backgroundColor: AppColors.green2,
        ));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(body['message'] ?? 'Failed to send request'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'), backgroundColor: AppColors.red));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card, elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Text('Send Mentor Request',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2])))),
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [

          // Team info banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.greenMid),
            ),
            child: Row(children: [
              const Text('👥', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.team['name'] ?? '',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                Text('${(widget.team['members'] as List).length} members · ${widget.team['domain'] ?? ''}',
                    style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
              ])),
            ]),
          ),
          const SizedBox(height: 24),

          // Select mentor
          _SectionLabel('Select Mentor'),
          _loadingMentors
              ? const Center(child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(color: AppColors.green1)))
              : _mentors.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
                      child: Text('No mentors available', style: GoogleFonts.dmSans(color: AppColors.muted)))
                  : Column(children: _mentors.map((m) {
                      final isSelected  = _selectedMentor?['_id'] == m['_id'];
                      final alreadySent = _requestedMentorIds.contains(m['_id']?.toString());
                      return GestureDetector(
                        onTap: alreadySent ? null : () => setState(() => _selectedMentor = m),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: alreadySent ? AppColors.bg : isSelected ? AppColors.greenBg : AppColors.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: alreadySent ? AppColors.border : isSelected ? AppColors.green1 : AppColors.border,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(children: [
                            AppAvatar(
                              initials: '${(m['firstName'] ?? 'M')[0]}${(m['lastName'] ?? 'T')[0]}',
                              color: alreadySent ? AppColors.muted : AppColors.blue2, size: 44,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${m['firstName'] ?? ''} ${m['lastName'] ?? ''}',
                                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14,
                                      color: alreadySent ? AppColors.muted : AppColors.text)),
                              if ((m['designation'] ?? '').isNotEmpty)
                                Text(m['designation'], style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                              if ((m['company'] ?? '').isNotEmpty)
                                Text(m['company'], style: GoogleFonts.dmSans(fontSize: 11,
                                    color: alreadySent ? AppColors.muted : AppColors.blue2, fontWeight: FontWeight.w600)),
                              if ((m['skills'] as List?)?.isNotEmpty == true) ...[
                                const SizedBox(height: 4),
                                Wrap(spacing: 4, children: (m['skills'] as List).take(3).map((s) =>
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.border)),
                                    child: Text(s.toString(), style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.muted)),
                                  )
                                ).toList()),
                              ],
                            ])),
                            if (alreadySent)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.border)),
                                child: Text('Sent', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.muted)),
                              )
                            else if (isSelected)
                              const Icon(Icons.check_circle_rounded, color: AppColors.green1, size: 22),
                          ]),
                        ),
                      );
                    }).toList()),
          const SizedBox(height: 20),

          // Project details
          _SectionLabel('Project Details'),
          _Field(ctrl: _projectTitle, label: 'Project Title', hint: 'e.g. LexAI – Legal Doc Summariser', required: true),
          _Field(ctrl: _projectDesc,  label: 'Project Description', hint: 'What are you building? What problem does it solve?', maxLines: 4, required: true),

          // Document link
          _SectionLabel('Project Document (optional)'),
          _Field(
            ctrl: _docUrl,
            label: 'Document Link',
            hint: 'Google Drive / Dropbox link to your Word doc',
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.blueBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.blueMid)),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.blue2),
              const SizedBox(width: 8),
              Expanded(child: Text(
                'Upload your Word doc to Google Drive, set sharing to "Anyone with the link", then paste the link above.',
                style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.blue2),
              )),
            ]),
          ),
          const SizedBox(height: 20),

          // Personal message
          _SectionLabel('Message to Mentor (optional)'),
          _Field(ctrl: _message, label: 'Message', hint: 'Why do you want this mentor? What specific help do you need?', maxLines: 3),

          // Team members preview
          const SizedBox(height: 20),
          _SectionLabel('Your Team (mentor will see this)'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: Column(children: (widget.team['members'] as List).map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                AppAvatar(
                  initials: '${(m['firstName'] ?? 'U')[0]}${(m['lastName'] ?? 'S')[0]}',
                  color: m['role'] == 'leader' ? AppColors.green1 : AppColors.blue2,
                  size: 34,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text('${m['firstName'] ?? ''} ${m['lastName'] ?? ''}',
                    style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text))),
                if (m['role'] == 'leader') Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.greenMid)),
                  child: Text('Leader', style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.green2)),
                ),
              ]),
            )).toList()),
          ),
          const SizedBox(height: 28),

          GestureDetector(
            onTap: _loading ? null : _send,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
              ),
              child: Center(child: _loading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('Send Request to ${_selectedMentor != null ? _selectedMentor!['firstName'] : 'Mentor'}',
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white))),
            ),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
  );
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String? hint;
  final bool required;
  final int maxLines;
  const _Field({required this.ctrl, required this.label, this.hint, this.required = false, this.maxLines = 1});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
      validator: required ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        hintStyle: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted.withOpacity(0.7)),
        filled: true, fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.red)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    ),
  );
}