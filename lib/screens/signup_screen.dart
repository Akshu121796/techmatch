import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
<<<<<<< HEAD
import '../main.dart' show baseUrl;

class SignupScreen extends StatefulWidget {
  final bool isMentor;
  final bool isAdmin;
  const SignupScreen({super.key, this.isMentor = false, this.isAdmin = false});
=======

const String _baseUrl = 'http://desktop-g7r83ta:5000';

class SignupScreen extends StatefulWidget {
  final bool isMentor;
  const SignupScreen({super.key, this.isMentor = false});
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

<<<<<<< HEAD
  // â”€â”€ Shared fields â”€â”€
=======
  // ── Shared fields ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  final _fname    = TextEditingController();
  final _lname    = TextEditingController();
  final _email    = TextEditingController();
  final _password = TextEditingController();
  final _confirm  = TextEditingController();
  final _bio      = TextEditingController();
  final _phone    = TextEditingController();
  final _github   = TextEditingController();
  final _linkedin = TextEditingController();
  Set<String> _skills = {};

<<<<<<< HEAD
  // â”€â”€ Mentor-only fields â”€â”€
=======
  // ── Mentor-only fields ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  final _designation       = TextEditingController();
  final _company           = TextEditingController();
  final _experienceYears   = TextEditingController();
  final _availabilityHours = TextEditingController();
  final _portfolio         = TextEditingController();
  String _menteeLevel      = 'beginner';
  String _meetingMode      = 'online';
  Set<String> _mentorshipType = {};

<<<<<<< HEAD
  // â”€â”€ Admin-only fields â”€â”€
  final _adminPhone = TextEditingController();

  // â”€â”€ Participant-only fields â”€â”€
=======
  // ── Participant-only fields ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  final _branch      = TextEditingController();
  final _year        = TextEditingController();
  final _achievement = TextEditingController();
  final _leetcode    = TextEditingController();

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
  void dispose() {
    for (final c in [_fname, _lname, _email, _password, _confirm, _bio, _phone,
        _github, _linkedin, _designation, _company, _experienceYears,
<<<<<<< HEAD
        _availabilityHours, _portfolio, _branch, _year, _achievement, _leetcode,
        _adminPhone]) {
=======
        _availabilityHours, _portfolio, _branch, _year, _achievement, _leetcode]) {
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
      c.dispose();
    }
    super.dispose();
  }

<<<<<<< HEAD
  Future<void> _showCreatedCard() async {
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => UserProfileCard(
        firstName: _fname.text.trim(),
        lastName: _lname.text.trim(),
        email: _email.text.trim(),
        role: widget.isAdmin ? 'admin' : widget.isMentor ? 'mentor' : 'participant',
        skills: widget.isAdmin ? [] : _skills.toList(),
        bio: widget.isAdmin ? '' : _bio.text.trim(),
        designation: widget.isMentor ? _designation.text.trim() : '',
        company: widget.isMentor ? _company.text.trim() : '',
        branch: (!widget.isMentor && !widget.isAdmin) ? _branch.text.trim() : '',
        year: (!widget.isMentor && !widget.isAdmin) ? _year.text.trim() : '',
        github: widget.isAdmin ? '' : _github.text.trim(),
        linkedin: widget.isAdmin ? '' : _linkedin.text.trim(),
        showSuccessBadge: true,
        dismissLabel: 'Go to Sign In 🚀',
      ),
    );
    if (mounted) Navigator.pop(context);
  }

=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final Map<String, dynamic> body = {
        'firstName': _fname.text.trim(),
        'lastName':  _lname.text.trim(),
        'email':     _email.text.trim(),
        'password':  _password.text,
        'bio':       _bio.text.trim(),
        'phone':     _phone.text.trim(),
        'github':    _github.text.trim(),
        'linkedin':  _linkedin.text.trim(),
        'skills':    _skills.toList(),
        'role':      widget.isMentor ? 'mentor' : 'participant',
      };

<<<<<<< HEAD
      if (widget.isAdmin) {
        body['role']  = 'admin';
        body['phone'] = _adminPhone.text.trim();
        // remove unnecessary fields for admin
        body.remove('bio');
        body.remove('github');
        body.remove('linkedin');
        body.remove('skills');
      } else if (widget.isMentor) {
=======
      if (widget.isMentor) {
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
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

<<<<<<< HEAD
      print('>>> URL: $baseUrl/signup');
      print('>>> Body: ${jsonEncode(body)}');

      final res = await http.post(
        Uri.parse('$baseUrl/signup'),
=======
      print('>>> URL: $_baseUrl/signup');
      print('>>> Body: ${jsonEncode(body)}');

      final res = await http.post(
        Uri.parse('$_baseUrl/signup'),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print('>>> Status: ${res.statusCode}');
      print('>>> Response: ${res.body}');

      final resBody = jsonDecode(res.body);
      if (!mounted) return;
      if (res.statusCode == 200) {
<<<<<<< HEAD
        await _showCreatedCard();
=======
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Account created! You can now sign in 🎉',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
          backgroundColor: AppColors.green2,
        ));
        Navigator.pop(context);
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(resBody['message'] ?? 'Signup failed — status ${res.statusCode}'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (e) {
      print('>>> Exception: $e');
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
    final isMentor = widget.isMentor;
<<<<<<< HEAD
    final isAdmin  = widget.isAdmin;
=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Text(
<<<<<<< HEAD
          widget.isAdmin ? 'Create Admin Account' : widget.isMentor ? 'Create Mentor Account' : 'Create Participant Account',
=======
          isMentor ? 'Create Mentor Account' : 'Create Participant Account',
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text),
        ),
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
<<<<<<< HEAD
            // â”€â”€ Header card â”€â”€
=======
            // ── Header card ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.greenMid),
              ),
              child: Row(children: [
                Text(isMentor ? '🌟' : '🤝', style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
<<<<<<< HEAD
                  Text(isAdmin ? 'Admin Registration' : isMentor ? 'Mentor Registration' : 'Participant Registration',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                  Text(isAdmin ? 'Manage platform, users & settings' : isMentor ? 'Share your expertise and guide students'
=======
                  Text(isMentor ? 'Mentor Registration' : 'Participant Registration',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                  Text(isMentor ? 'Share your expertise and guide students'
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
                      : 'Find teammates and grow your skills',
                      style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                ])),
              ]),
            ),
            const SizedBox(height: 24),

<<<<<<< HEAD

            // â”€â”€ Non-admin fields â”€â”€
            if (!isAdmin) ...[
              _SectionLabel('Basic Info'),
              _FieldRow(children: [
                _AppField(ctrl: _fname, label: 'First Name', required: true),
                _AppField(ctrl: _lname, label: 'Last Name',  required: true),
              ]),
              _AppField(ctrl: _email, label: 'Email', required: true, keyboard: TextInputType.emailAddress,
                  validator: (v) => (v != null && !v.contains('@')) ? 'Enter a valid email' : null),
              _AppField(ctrl: _phone, label: 'Phone', keyboard: TextInputType.phone),
              _AppField(ctrl: _bio,   label: 'Bio', maxLines: 3),

              _SectionLabel('Password'),
              _AppField(ctrl: _password, label: 'Password', required: true, obscure: true,
                  validator: (v) => (v != null && v.length < 6) ? 'At least 6 characters' : null),
              _AppField(ctrl: _confirm, label: 'Confirm Password', required: true, obscure: true,
                  validator: (v) => v != _password.text ? 'Passwords do not match' : null),

              _SectionLabel('Skills'),
              _SkillsAutocomplete(
                selected: _skills,
                options: _skillOptions,
                onChanged: (s) => setState(() => _skills = s),
              ),

              _SectionLabel('Links'),
              _AppField(ctrl: _github,   label: 'GitHub',   prefix: 'github.com/'),
              _AppField(ctrl: _linkedin, label: 'LinkedIn', prefix: 'linkedin.com/in/'),
            ],

            // â”€â”€ Admin fields only â”€â”€
            if (isAdmin) ...[
              _SectionLabel('Admin Info'),
              _FieldRow(children: [
                _AppField(ctrl: _fname, label: 'First Name', required: true),
                _AppField(ctrl: _lname, label: 'Last Name',  required: true),
              ]),
              _AppField(ctrl: _email, label: 'Email', required: true, keyboard: TextInputType.emailAddress,
                  validator: (v) => (v != null && !v.contains('@')) ? 'Enter a valid email' : null),
              _AppField(ctrl: _adminPhone, label: 'Phone', keyboard: TextInputType.phone),

              _SectionLabel('Password'),
              _AppField(ctrl: _password, label: 'Password', required: true, obscure: true,
                  validator: (v) => (v != null && v.length < 6) ? 'At least 6 characters' : null),
              _AppField(ctrl: _confirm, label: 'Confirm Password', required: true, obscure: true,
                  validator: (v) => v != _password.text ? 'Passwords do not match' : null),
            ],
            // â•â• MENTOR FIELDS â•â•
=======
            // ── Basic Info ──
            _SectionLabel('Basic Info'),
            _FieldRow(children: [
              _AppField(ctrl: _fname, label: 'First Name', required: true),
              _AppField(ctrl: _lname, label: 'Last Name',  required: true),
            ]),
            _AppField(ctrl: _email, label: 'Email', required: true, keyboard: TextInputType.emailAddress,
                validator: (v) => (v != null && !v.contains('@')) ? 'Enter a valid email' : null),
            _AppField(ctrl: _phone, label: 'Phone', keyboard: TextInputType.phone),
            _AppField(ctrl: _bio, label: 'Bio', maxLines: 3),

            // ── Password ──
            _SectionLabel('Password'),
            _AppField(ctrl: _password, label: 'Password', required: true, obscure: true,
                validator: (v) => (v != null && v.length < 6) ? 'At least 6 characters' : null),
            _AppField(ctrl: _confirm, label: 'Confirm Password', required: true, obscure: true,
                validator: (v) => v != _password.text ? 'Passwords do not match' : null),

            // ── Skills (shared) ──
            _SectionLabel('Skills'),
            _SkillsAutocomplete(
              selected: _skills,
              options: _skillOptions,
              onChanged: (s) => setState(() => _skills = s),
            ),

            // ── Links (shared) ──
            _SectionLabel('Links'),
            _AppField(ctrl: _github,   label: 'GitHub',   prefix: 'github.com/'),
            _AppField(ctrl: _linkedin, label: 'LinkedIn', prefix: 'linkedin.com/in/'),

            // ══ MENTOR FIELDS ══
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
            if (isMentor) ...[
              _SectionLabel('Professional Details'),
              _AppField(ctrl: _designation, label: 'Designation', required: true,
                  hint: 'e.g. Software Engineer'),
              _AppField(ctrl: _company, label: 'Company', required: true, hint: 'e.g. Google'),
              _FieldRow(children: [
                _AppField(ctrl: _experienceYears, label: 'Experience (years)',
                    keyboard: TextInputType.number, required: true),
                _AppField(ctrl: _availabilityHours, label: 'Availability (hrs/wk)',
                    keyboard: TextInputType.number, required: true),
              ]),
              _AppField(ctrl: _portfolio, label: 'Portfolio URL', prefix: 'https://'),

              _SectionLabel('Mentorship Preferences'),
              _DropdownField(
                label: 'Mentee Level',
                value: _menteeLevel,
                items: const [
                  ('beginner',     'Beginner'),
                  ('intermediate', 'Intermediate'),
                  ('advanced',     'Advanced'),
                ],
                onChanged: (v) => setState(() => _menteeLevel = v ?? 'beginner'),
              ),
              _DropdownField(
                label: 'Meeting Mode',
                value: _meetingMode,
                items: const [
                  ('online',  'Online'),
                  ('offline', 'Offline'),
                  ('hybrid',  'Hybrid'),
                ],
                onChanged: (v) => setState(() => _meetingMode = v ?? 'online'),
              ),

              // Mentorship type multi-select
              _MultiSelectField(
                label: 'Mentorship Type',
                options: _mentorshipTypeOptions,
                selected: _mentorshipType,
                onChanged: (s) => setState(() => _mentorshipType = s),
              ),
            ],

<<<<<<< HEAD
            // â•â• PARTICIPANT FIELDS â•â•
=======
            // ══ PARTICIPANT FIELDS ══
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
            if (!isMentor) ...[
              _SectionLabel('Academic Details'),
              _FieldRow(children: [
                _AppField(ctrl: _branch, label: 'Branch'),
                _AppField(ctrl: _year, label: 'Year', keyboard: TextInputType.number),
              ]),
              _AppField(ctrl: _achievement, label: 'Achievements', maxLines: 3),
              _AppField(ctrl: _leetcode, label: 'LeetCode', prefix: 'leetcode.com/'),
            ],

            const SizedBox(height: 28),
            GestureDetector(
              onTap: _loading ? null : _submit,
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
<<<<<<< HEAD
                      : Text(isAdmin ? 'Create Admin Account' : isMentor ? 'Create Mentor Account' : 'Create Participant Account',
=======
                      : Text('Create ${isMentor ? 'Mentor' : 'Participant'} Account',
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
                          style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

<<<<<<< HEAD
// â”€â”€ Section label â”€â”€
=======
// ── Section label ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
  );
}

<<<<<<< HEAD
// â”€â”€ Two-column row â”€â”€
=======
// ── Two-column row ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
class _FieldRow extends StatelessWidget {
  final List<Widget> children;
  const _FieldRow({required this.children});
  @override
  Widget build(BuildContext context) => Row(
    children: children.map((c) => Expanded(child: Padding(
      padding: EdgeInsets.only(right: children.last == c ? 0 : 8),
      child: c,
    ))).toList(),
  );
}

<<<<<<< HEAD
// â”€â”€ Text field â”€â”€
=======
// ── Text field ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
class _AppField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final bool required;
  final int maxLines;
  final TextInputType keyboard;
  final String? prefix;
  final String? hint;
  final bool obscure;
  final String? Function(String?)? validator;

  const _AppField({
    required this.ctrl,
    required this.label,
    this.required = false,
    this.maxLines = 1,
    this.keyboard = TextInputType.text,
    this.prefix,
    this.hint,
    this.obscure = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: ctrl,
      maxLines: obscure ? 1 : maxLines,
      keyboardType: keyboard,
      obscureText: obscure,
      style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
      validator: validator ?? (required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
          : null),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        labelStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        prefixStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.red, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    ),
  );
}

<<<<<<< HEAD
// â”€â”€ Single dropdown â”€â”€
=======
// ── Single dropdown ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<(String, String)> items;
  final ValueChanged<String?> onChanged;
  const _DropdownField({required this.label, required this.value, required this.items, required this.onChanged});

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

<<<<<<< HEAD
// â”€â”€ Multi-select chips â”€â”€
=======
// ── Multi-select chips ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
class _MultiSelectField extends StatelessWidget {
  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  const _MultiSelectField({required this.label, required this.options, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: options.map((opt) {
        final isSelected = selected.contains(opt);
        return GestureDetector(
          onTap: () {
            final newSet = Set<String>.from(selected);
            isSelected ? newSet.remove(opt) : newSet.add(opt);
            onChanged(newSet);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              gradient: isSelected ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
              color: isSelected ? null : AppColors.card,
              border: Border.all(color: isSelected ? Colors.transparent : AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(opt, style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.muted,
            )),
          ),
        );
      }).toList()),
    ]),
  );
}

<<<<<<< HEAD
// â”€â”€ Skills autocomplete â”€â”€
=======
// ── Skills autocomplete ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
class _SkillsAutocomplete extends StatefulWidget {
  final Set<String> selected;
  final List<String> options;
  final ValueChanged<Set<String>> onChanged;
  const _SkillsAutocomplete({required this.selected, required this.options, required this.onChanged});
  @override
  State<_SkillsAutocomplete> createState() => _SkillsAutocompleteState();
}

class _SkillsAutocompleteState extends State<_SkillsAutocomplete> {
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
          controller: _ctrl,
          focusNode: _focus,
          enabled: !maxed,
          onChanged: _onChanged,
          style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
          decoration: InputDecoration(
            hintText: maxed ? 'Max 10 skills selected' : 'Type a skill…',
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
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.09), blurRadius: 14, offset: const Offset(0, 4))],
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
<<<<<<< HEAD
}
=======
}
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
