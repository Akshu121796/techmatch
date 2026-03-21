import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

const String _editBaseUrl = 'http://desktop-g7r83ta:5000'; // update to your IP

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  // Shared
  late final TextEditingController _fname;
  late final TextEditingController _lname;
  late final TextEditingController _bio;
  late final TextEditingController _phone;
  late final TextEditingController _github;
  late final TextEditingController _linkedin;
  late Set<String> _skills;

  // Mentor only
  late final TextEditingController _designation;
  late final TextEditingController _company;
  late final TextEditingController _experienceYears;
  late final TextEditingController _availabilityHours;
  late final TextEditingController _portfolio;
  late String _menteeLevel;
  late String _meetingMode;
  late Set<String> _mentorshipType;

  // Participant only
  late final TextEditingController _branch;
  late final TextEditingController _year;
  late final TextEditingController _achievement;
  late final TextEditingController _leetcode;

  bool get _isMentor => widget.user['role'] == 'mentor';

  static const _skillOptions = [
    'Python', 'C', 'C++', 'Java', 'JavaScript', 'TypeScript',
    'Machine Learning', 'Deep Learning', 'NLP', 'Computer Vision',
    'Web Development', 'Node.js', 'React', 'Flutter', 'Docker',
    'Kubernetes', 'AWS', 'System Design', 'Data Science', 'SQL',
  ];

  static const _mentorshipTypeOptions = [
    'Career Guidance', 'Technical Mentorship', 'Project Review',
    'Interview Prep', 'Research Guidance', 'Code Review',
  ];

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _fname           = TextEditingController(text: u['firstName'] ?? '');
    _lname           = TextEditingController(text: u['lastName']  ?? '');
    _bio             = TextEditingController(text: u['bio']       ?? '');
    _phone           = TextEditingController(text: u['phone']     ?? '');
    _github          = TextEditingController(text: u['github']    ?? '');
    _linkedin        = TextEditingController(text: u['linkedin']  ?? '');
    _skills          = Set<String>.from((u['skills'] as List?)?.map((e) => e.toString()) ?? []);

    _designation       = TextEditingController(text: u['designation']     ?? '');
    _company           = TextEditingController(text: u['company']          ?? '');
    _experienceYears   = TextEditingController(text: u['experienceYears']?.toString()   ?? '');
    _availabilityHours = TextEditingController(text: u['availabilityHours']?.toString() ?? '');
    _portfolio         = TextEditingController(text: u['portfolio']        ?? '');
    _menteeLevel       = u['menteeLevel']  ?? 'beginner';
    _meetingMode       = u['meetingMode']  ?? 'online';
    _mentorshipType    = Set<String>.from((u['mentorshipType'] as List?)?.map((e) => e.toString()) ?? []);

    _branch      = TextEditingController(text: u['branch']      ?? '');
    _year        = TextEditingController(text: u['year']        ?? '');
    _achievement = TextEditingController(text: u['achievement'] ?? '');
    _leetcode    = TextEditingController(text: u['leetcode']    ?? '');
  }

  @override
  void dispose() {
    for (final c in [_fname, _lname, _bio, _phone, _github, _linkedin,
        _designation, _company, _experienceYears, _availabilityHours,
        _portfolio, _branch, _year, _achievement, _leetcode]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final Map<String, dynamic> body = {
        'firstName': _fname.text.trim(),
        'lastName':  _lname.text.trim(),
        'bio':       _bio.text.trim(),
        'phone':     _phone.text.trim(),
        'github':    _github.text.trim(),
        'linkedin':  _linkedin.text.trim(),
        'skills':    _skills.toList(),
      };

      if (_isMentor) {
        body['designation']       = _designation.text.trim();
        body['company']           = _company.text.trim();
        body['experienceYears']   = int.tryParse(_experienceYears.text) ?? 0;
        body['availabilityHours'] = int.tryParse(_availabilityHours.text) ?? 0;
        body['portfolio']         = _portfolio.text.trim();
        body['menteeLevel']       = _menteeLevel;
        body['meetingMode']       = _meetingMode;
        body['mentorshipType']    = _mentorshipType.toList();
      } else {
        body['branch']      = _branch.text.trim();
        body['year']        = _year.text.trim();
        body['achievement'] = _achievement.text.trim();
        body['leetcode']    = _leetcode.text.trim();
      }

      final res = await http.put(
        Uri.parse('$_editBaseUrl/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (!mounted) return;
      if (res.statusCode == 200) {
        final updated = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Profile updated successfully ✓',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
          backgroundColor: AppColors.green2,
        ));
        Navigator.pop(context, updated);
      } else {
        final resBody = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(resBody['message'] ?? 'Update failed'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: ${e.toString()}'),
        backgroundColor: AppColors.red,
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Text('Edit Profile',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _loading ? null : _save,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _loading
                    ? const SizedBox(width: 16, height: 16,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('Save', style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white)),
              ),
            ),
          ),
        ],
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

            _SectionLabel('Basic Info'),
            _EditRow(children: [
              _Field(ctrl: _fname, label: 'First Name', required: true),
              _Field(ctrl: _lname, label: 'Last Name',  required: true),
            ]),
            _Field(ctrl: _phone, label: 'Phone', keyboard: TextInputType.phone),
            _Field(ctrl: _bio,   label: 'Bio', maxLines: 3),

            _SectionLabel('Skills'),
            _SkillsField(
              selected: _skills,
              options: _skillOptions,
              onChanged: (s) => setState(() => _skills = s),
            ),

            _SectionLabel('Links'),
            _Field(ctrl: _github,   label: 'GitHub',   prefix: 'github.com/'),
            _Field(ctrl: _linkedin, label: 'LinkedIn', prefix: 'linkedin.com/in/'),

            // ── Mentor fields ──
            if (_isMentor) ...[
              _SectionLabel('Professional Details'),
              _Field(ctrl: _designation,     label: 'Designation'),
              _Field(ctrl: _company,         label: 'Company'),
              _EditRow(children: [
                _Field(ctrl: _experienceYears,   label: 'Experience (yrs)', keyboard: TextInputType.number),
                _Field(ctrl: _availabilityHours, label: 'Availability (hrs/wk)', keyboard: TextInputType.number),
              ]),
              _Field(ctrl: _portfolio, label: 'Portfolio URL', prefix: 'https://'),

              _SectionLabel('Mentorship Preferences'),
              _DropField(
                label: 'Mentee Level',
                value: _menteeLevel,
                items: const [('beginner','Beginner'),('intermediate','Intermediate'),('advanced','Advanced')],
                onChanged: (v) => setState(() => _menteeLevel = v ?? 'beginner'),
              ),
              _DropField(
                label: 'Meeting Mode',
                value: _meetingMode,
                items: const [('online','Online'),('offline','Offline'),('hybrid','Hybrid')],
                onChanged: (v) => setState(() => _meetingMode = v ?? 'online'),
              ),
              _MultiSelect(
                label: 'Mentorship Type',
                options: _mentorshipTypeOptions,
                selected: _mentorshipType,
                onChanged: (s) => setState(() => _mentorshipType = s),
              ),
            ],

            // ── Participant fields ──
            if (!_isMentor) ...[
              _SectionLabel('Academic Details'),
              _EditRow(children: [
                _Field(ctrl: _branch, label: 'Branch'),
                _Field(ctrl: _year,   label: 'Year', keyboard: TextInputType.number),
              ]),
              _Field(ctrl: _achievement, label: 'Achievements', maxLines: 3),
              _Field(ctrl: _leetcode,    label: 'LeetCode', prefix: 'leetcode.com/'),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ──

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
  );
}

class _EditRow extends StatelessWidget {
  final List<Widget> children;
  const _EditRow({required this.children});
  @override
  Widget build(BuildContext context) => Row(
    children: children.map((c) => Expanded(child: Padding(
      padding: EdgeInsets.only(right: children.last == c ? 0 : 8), child: c,
    ))).toList(),
  );
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final bool required;
  final int maxLines;
  final TextInputType keyboard;
  final String? prefix;
  const _Field({required this.ctrl, required this.label, this.required = false,
      this.maxLines = 1, this.keyboard = TextInputType.text, this.prefix});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboard,
      style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
      validator: required ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        labelStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        prefixStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        filled: true, fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    ),
  );
}

class _DropField extends StatelessWidget {
  final String label, value;
  final List<(String, String)> items;
  final ValueChanged<String?> onChanged;
  const _DropField({required this.label, required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        filled: true, fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      items: items.map((i) => DropdownMenuItem(value: i.$1, child: Text(i.$2))).toList(),
    ),
  );
}

class _MultiSelect extends StatelessWidget {
  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  const _MultiSelect({required this.label, required this.options, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: options.map((opt) {
        final isSel = selected.contains(opt);
        return GestureDetector(
          onTap: () {
            final s = Set<String>.from(selected);
            isSel ? s.remove(opt) : s.add(opt);
            onChanged(s);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              gradient: isSel ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
              color: isSel ? null : AppColors.card,
              border: Border.all(color: isSel ? Colors.transparent : AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(opt, style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w600,
              color: isSel ? Colors.white : AppColors.muted,
            )),
          ),
        );
      }).toList()),
    ]),
  );
}

class _SkillsField extends StatefulWidget {
  final Set<String> selected;
  final List<String> options;
  final ValueChanged<Set<String>> onChanged;
  const _SkillsField({required this.selected, required this.options, required this.onChanged});
  @override
  State<_SkillsField> createState() => _SkillsFieldState();
}

class _SkillsFieldState extends State<_SkillsField> {
  final _ctrl  = TextEditingController();
  final _focus = FocusNode();
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _focus.addListener(() { if (!_focus.hasFocus) setState(() => _suggestions = []); });
  }

  @override
  void dispose() { _ctrl.dispose(); _focus.dispose(); super.dispose(); }

  void _onChanged(String q) {
    final lower = q.trim().toLowerCase();
    setState(() {
      _suggestions = lower.isEmpty ? [] : widget.options
          .where((s) => s.toLowerCase().contains(lower) && !widget.selected.contains(s))
          .toList();
    });
  }

  void _add(String skill) {
    if (widget.selected.length >= 10) return;
    widget.onChanged(Set.from(widget.selected)..add(skill));
    _ctrl.clear();
    setState(() => _suggestions = []);
    _focus.requestFocus();
  }

  void _remove(String skill) => widget.onChanged(Set.from(widget.selected)..remove(skill));

  @override
  Widget build(BuildContext context) {
    final maxed = widget.selected.length >= 10;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.selected.isNotEmpty) ...[
          Wrap(spacing: 6, runSpacing: 6, children: widget.selected.map((s) =>
            Container(
              padding: const EdgeInsets.only(left: 10, right: 6, top: 5, bottom: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(s, style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _remove(s),
                  child: Container(
                    width: 16, height: 16,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 10, color: Colors.white),
                  ),
                ),
              ]),
            )
          ).toList()),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: _ctrl, focusNode: _focus, enabled: !maxed,
          onChanged: _onChanged,
          style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
          decoration: InputDecoration(
            hintText: maxed ? 'Max 10 skills' : 'Type to add a skill…',
            hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
            filled: true, fillColor: maxed ? AppColors.bg : AppColors.card,
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 18),
            suffixText: '${widget.selected.length}/10',
            suffixStyle: GoogleFonts.dmSans(fontSize: 11,
                color: maxed ? AppColors.green2 : AppColors.muted, fontWeight: FontWeight.w600),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
            disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        if (_suggestions.isNotEmpty) Container(
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: AppColors.green1, width: 1.5),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Column(children: _suggestions.asMap().entries.map((e) {
              final i = e.key; final skill = e.value;
              final q = _ctrl.text.trim().toLowerCase();
              final lo = skill.toLowerCase();
              final start = lo.indexOf(q);
              final end = start + q.length;
              return GestureDetector(
                onTap: () => _add(skill),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: i != 0 ? const Border(top: BorderSide(color: AppColors.border)) : null,
                  ),
                  child: Row(children: [
                    const Icon(Icons.add_circle_outline_rounded, size: 16, color: AppColors.green1),
                    const SizedBox(width: 10),
                    if (start >= 0) Text.rich(TextSpan(children: [
                      if (start > 0) TextSpan(text: skill.substring(0, start),
                          style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text)),
                      TextSpan(text: skill.substring(start, end),
                          style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.green2, fontWeight: FontWeight.w700)),
                      if (end < skill.length) TextSpan(text: skill.substring(end),
                          style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text)),
                    ])) else Text(skill, style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text)),
                  ]),
                ),
              );
            }).toList()),
          ),
        ),
      ]),
    );
  }
}