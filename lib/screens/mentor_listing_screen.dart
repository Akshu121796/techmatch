<<<<<<< HEAD
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../main.dart' show baseUrl;
=======
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

class MentorListingScreen extends StatefulWidget {
  const MentorListingScreen({super.key});

  @override
  State<MentorListingScreen> createState() => _MentorListingScreenState();
}

class _MentorListingScreenState extends State<MentorListingScreen> {
  String _filter = 'All';
<<<<<<< HEAD
  bool _loading = true;
  List<Mentor> _mentors = [];
  // mentorId → status for every request ever sent by this student
  Map<String, String> _requestStatus = {};
  // pending request (for the banner and cancel flow)
  MentorRequest? _activeRequest;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    await Future.wait([_fetchMentors(), _fetchActiveRequest()]);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _fetchMentors() async {
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/mentors'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        _mentors = list.map((m) => Mentor.fromApi(m as Map<String, dynamic>)).toList();
        return;
      }
    } catch (_) {}
    // Fall back to static data if API is unavailable
    _mentors = AppData.mentors;
  }

  Future<void> _fetchActiveRequest() async {
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/mentor-requests/mine'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        // Build status map: mentorId → status
        _requestStatus = {
          for (final r in list)
            if (r['mentorId'] != null)
              r['mentorId'].toString(): r['status'] as String? ?? '',
        };
        // Find the one pending request for the banner
        final pending = list.cast<Map<String, dynamic>>()
            .where((r) => r['status'] == 'pending')
            .toList();
        _activeRequest = pending.isNotEmpty
            ? MentorRequest.fromJson(pending.first)
            : null;
      }
    } catch (_) {}
  }

  Future<void> _sendRequest(String mentorDbId, String mentorName, Map<String, dynamic> formData) async {
    try {
      final token = await _getToken();
      final res = await http.post(
        Uri.parse('$baseUrl/mentor-requests'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'mentorId': mentorDbId, ...formData}),
      );
      if (res.statusCode == 201) {
        await _fetchActiveRequest();
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Request sent to $mentorName!'),
            backgroundColor: AppColors.green1,
          ));
        }
      } else {
        String msg = 'Failed to send request';
        try {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          msg = data['message'] as String? ?? msg;
        } catch (_) {}
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.red,
          ));
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Network error. Please try again.'),
          backgroundColor: AppColors.red,
        ));
      }
    }
  }

  Future<void> _cancelRequest() async {
    if (_activeRequest == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Cancel Request',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: Text(
          'Cancel your pending request to ${_activeRequest!.mentorName}?',
          style: GoogleFonts.dmSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No', style: GoogleFonts.dmSans(color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Cancel Request',
                style: GoogleFonts.dmSans(
                    color: AppColors.red, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      final token = await _getToken();
      final res = await http.delete(
        Uri.parse('$baseUrl/mentor-requests/${_activeRequest!.id}'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        setState(() => _activeRequest = null);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Request cancelled'),
            backgroundColor: AppColors.green1,
          ));
        }
      }
    } catch (_) {}
  }

  List<Mentor> get _filteredMentors =>
      _filter == 'All' ? _mentors : _mentors.where((m) => m.domain == _filter).toList();
=======
  final Set<int> _requested = {};

  List<Mentor> get _list =>
      _filter == 'All' ? AppData.mentors : AppData.mentors.where((m) => m.domain == _filter).toList();
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
<<<<<<< HEAD
        // Pending request banner
        if (_activeRequest != null)
          _PendingRequestBanner(
            request: _activeRequest!,
            onCancel: _cancelRequest,
          ),
=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: FilterBar(active: _filter, onChanged: (f) => setState(() => _filter = f)),
        ),
        Expanded(
<<<<<<< HEAD
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.green1))
              : _filteredMentors.isEmpty
                  ? Center(
                      child: Text('No mentors found',
                          style: GoogleFonts.dmSans(color: AppColors.muted)))
                  : RefreshIndicator(
                      color: AppColors.green1,
                      onRefresh: _loadData,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: _filteredMentors.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, i) {
                          final m = _filteredMentors[i];
                          final status = m.dbId != null ? _requestStatus[m.dbId] : null;
                          final isPendingThis  = status == 'pending';
                          final alreadySent    = status != null; // any status = already requested
                          return _MentorCard(
                            mentor: m,
                            isPendingThis: isPendingThis,
                            isLocked: alreadySent && !isPendingThis,
                            requestStatus: status,
                            onRequest: (m.dbId != null && !alreadySent)
                                ? (data) => _sendRequest(m.dbId!, m.name, data)
                                : null,
                            onCancel: isPendingThis ? _cancelRequest : null,
                          );
                        },
                      ),
                    ),
=======
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, i) => _MentorCard(
              mentor: _list[i],
              isRequested: _requested.contains(_list[i].id),
              onRequest: () => setState(() {
                if (_requested.contains(_list[i].id)) _requested.remove(_list[i].id);
                else _requested.add(_list[i].id);
              }),
            ),
          ),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
        ),
      ],
    );
  }
}

<<<<<<< HEAD
// ── Pending request banner ──
class _PendingRequestBanner extends StatelessWidget {
  final MentorRequest request;
  final VoidCallback onCancel;

  const _PendingRequestBanner({required this.request, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amberBorder),
      ),
      child: Row(children: [
        const Text('📬', style: TextStyle(fontSize: 20)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Request Pending',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.amber)),
            Text(
              'Sent to ${request.mentorName} · ${request.expiryLabel}',
              style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.amber),
            ),
          ]),
        ),
        TextButton(
          onPressed: onCancel,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text('Cancel',
              style: GoogleFonts.dmSans(
                  color: AppColors.red, fontWeight: FontWeight.w600, fontSize: 12)),
        ),
      ]),
    );
  }
}

// ── Mentor card ──
class _MentorCard extends StatelessWidget {
  final Mentor mentor;
  final bool isPendingThis;
  final bool isLocked;
  final String? requestStatus;
  final Function(Map<String, dynamic>)? onRequest;
  final VoidCallback? onCancel;

  const _MentorCard({
    required this.mentor,
    required this.isPendingThis,
    required this.isLocked,
    this.requestStatus,
    this.onRequest,
    this.onCancel,
  });
=======
class _MentorCard extends StatelessWidget {
  final Mentor mentor;
  final bool isRequested;
  final VoidCallback onRequest;

  const _MentorCard({required this.mentor, required this.isRequested, required this.onRequest});
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

  @override
  Widget build(BuildContext context) {
    final dc = AppColors.domainColor(mentor.domain);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
<<<<<<< HEAD
        border: Border.all(
            color: isPendingThis ? AppColors.amberBorder : AppColors.border),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 16,
              offset: const Offset(0, 2))
        ],
=======
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 2))],
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
<<<<<<< HEAD
          // Domain accent bar
          Container(
            height: 5,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [dc, dc.withOpacity(0.47)]),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Header row
              Row(children: [
                AppAvatar(initials: mentor.initials, color: dc, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mentor.name,
                            style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: AppColors.text)),
                        const SizedBox(height: 2),
                        Text(mentor.role,
                            style: GoogleFonts.dmSans(
                                fontSize: 12, color: AppColors.muted)),
                        const SizedBox(height: 5),
                        DomainPill(label: mentor.domain, color: dc),
                      ]),
                ),
              ]),
              const SizedBox(height: 12),
              Text(mentor.bio,
                  style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: const Color(0xFF334155),
                      height: 1.65)),
              const SizedBox(height: 12),
              // Mentoring areas box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.bg,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MENTORS IN',
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                              color: AppColors.muted,
                              letterSpacing: 2)),
                      const SizedBox(height: 3),
                      Text(mentor.mentoring,
                          style: GoogleFonts.dmSans(
                              fontSize: 12.5, color: AppColors.text)),
                    ]),
              ),
              const SizedBox(height: 12),
              Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children:
                      mentor.skills.map((s) => SkillChip(label: s)).toList()),
              const SizedBox(height: 13),
              // Action button
              _buildButton(context),
=======
          Container(height: 5, decoration: BoxDecoration(
            gradient: LinearGradient(colors: [dc, dc.withOpacity(0.47)]),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          )),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                AppAvatar(initials: mentor.initials, color: dc, size: 52),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(mentor.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
                  const SizedBox(height: 2),
                  Text(mentor.role, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 5),
                  DomainPill(label: mentor.domain, color: dc),
                ])),
              ]),
              const SizedBox(height: 12),
              Text(mentor.bio, style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFF334155), height: 1.65)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.bg, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('MENTORS IN', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 10, color: AppColors.muted, letterSpacing: 2)),
                  const SizedBox(height: 3),
                  Text(mentor.mentoring, style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.text)),
                ]),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 5, runSpacing: 5, children: mentor.skills.map((s) => SkillChip(label: s)).toList()),
              const SizedBox(height: 13),
              GestureDetector(
                onTap: onRequest,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isRequested ? null : const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                    color: isRequested ? AppColors.greenBg : null,
                    border: isRequested ? Border.all(color: AppColors.greenMid) : null,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isRequested ? null : [BoxShadow(color: AppColors.green1.withOpacity(0.27), blurRadius: 14, offset: const Offset(0, 3))],
                  ),
                  child: Center(child: Text(
                    isRequested ? '✓ Request Sent' : 'Send Mentorship Request',
                    style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13,
                        color: isRequested ? AppColors.green2 : Colors.white),
                  )),
                ),
              ),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
            ]),
          ),
        ],
      ),
    );
  }
<<<<<<< HEAD

  Widget _buildButton(BuildContext context) {
    if (isPendingThis) {
      return Row(children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.amberBg,
              border: Border.all(color: AppColors.amberBorder),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Text('✓ Request Sent',
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.amber))),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onCancel,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.redBg,
              border: Border.all(color: AppColors.redBorder),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('Cancel',
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.red)),
          ),
        ),
      ]);
    }

    if (isLocked) {
      final label = requestStatus == 'accepted'
          ? '✓ Accepted'
          : requestStatus == 'declined'
              ? '✕ Request Declined'
              : '✓ Request Sent';
      final color = requestStatus == 'accepted' ? AppColors.green1 : AppColors.muted;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bg,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(child: Text(label,
            style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600, fontSize: 13, color: color))),
      );
    }

    final canSend = onRequest != null;
    return GestureDetector(
      onTap: canSend
          ? () async {
              final formData = await showModalBottomSheet<Map<String, dynamic>>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _RequestFormSheet(mentorName: mentor.name),
              );
              if (formData != null) onRequest!(formData);
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: canSend
              ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2])
              : null,
          color: canSend ? null : AppColors.bg,
          border: canSend ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
          boxShadow: canSend
              ? [BoxShadow(
                  color: AppColors.green1.withValues(alpha: 0.27),
                  blurRadius: 14, offset: const Offset(0, 3))]
              : null,
        ),
        child: Center(child: Text(
          canSend ? 'Send Mentorship Request' : 'Not available',
          style: GoogleFonts.dmSans(
              fontWeight: FontWeight.w700, fontSize: 13,
              color: canSend ? Colors.white : AppColors.muted),
        )),
      ),
    );
  }
}

// ── Request form sheet ─────────────────────────────────────────────

class _RequestFormSheet extends StatefulWidget {
  final String mentorName;
  const _RequestFormSheet({required this.mentorName});

  @override
  State<_RequestFormSheet> createState() => _RequestFormSheetState();
}

class _RequestFormSheetState extends State<_RequestFormSheet> {
  static const _purposes = [
    (icon: '📚', label: 'Learning a skill'),
    (icon: '💡', label: 'Getting an idea validated'),
    (icon: '🗂️', label: 'Guided project / portfolio building'),
  ];

  String? _purpose;
  final _aboutCtrl = TextEditingController();
  final _helpCtrl  = TextEditingController();
  final _skillCtrl = TextEditingController();
  List<String> _skills = [];
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _aboutCtrl.dispose();
    _helpCtrl.dispose();
    _skillCtrl.dispose();
    super.dispose();
  }

  void _addSkill() {
    final s = _skillCtrl.text.trim().replaceAll(',', '');
    if (s.isNotEmpty && !_skills.contains(s)) {
      setState(() { _skills.add(s); _skillCtrl.clear(); });
    }
  }

  void _submit() {
    if (_purpose == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a purpose'),
          backgroundColor: AppColors.red));
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, {
      'purpose': _purpose,
      'aboutMe': _aboutCtrl.text.trim(),
      'skills':  _skills,
      'helpWith': _helpCtrl.text.trim(),
    });
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted.withValues(alpha: 0.7)),
    filled: true, fillColor: AppColors.bg,
    border:        OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
    errorBorder:   OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.red)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Form(
          key: _formKey,
          child: Column(children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Request Mentorship',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.text)),
                Text('from ${widget.mentorName}',
                    style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(height: 10),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: ListView(
                controller: ctrl,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),
                children: [

                  // ── Purpose ──────────────────────────────────
                  _FormLabel('Purpose'),
                  const SizedBox(height: 10),
                  ..._purposes.map((p) {
                    final isSelected = _purpose == p.label;
                    return GestureDetector(
                      onTap: () => setState(() => _purpose = p.label),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.greenBg : AppColors.bg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.green1 : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(children: [
                          Text(p.icon, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(p.label,
                              style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600, fontSize: 13.5,
                                  color: isSelected ? AppColors.green2 : AppColors.text))),
                          if (isSelected)
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.green1, size: 20),
                        ]),
                      ),
                    );
                  }),

                  // ── About me ──────────────────────────────────
                  const SizedBox(height: 20),
                  _FormLabel('About Me'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _aboutCtrl,
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
                    decoration: _inputDeco('Tell the mentor about yourself — background, year, goals...'),
                  ),

                  // ── Skills ────────────────────────────────────
                  const SizedBox(height: 20),
                  _FormLabel('Your Skills'),
                  const SizedBox(height: 8),
                  if (_skills.isNotEmpty) ...[
                    Wrap(
                      spacing: 6, runSpacing: 6,
                      children: _skills.map((s) => GestureDetector(
                        onTap: () => setState(() => _skills.remove(s)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.greenBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.greenMid),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(s, style: GoogleFonts.dmSans(
                                fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.green2)),
                            const SizedBox(width: 4),
                            const Icon(Icons.close_rounded, size: 13, color: AppColors.green2),
                          ]),
                        ),
                      )).toList(),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(children: [
                    Expanded(
                      child: TextFormField(
                        controller: _skillCtrl,
                        style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
                        decoration: _inputDeco('e.g. Flutter, Python, UI/UX...'),
                        onFieldSubmitted: (_) => _addSkill(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _addSkill,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.greenBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.greenMid),
                        ),
                        child: Text('Add',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.green2)),
                      ),
                    ),
                  ]),

                  // ── What I need help with ─────────────────────
                  const SizedBox(height: 20),
                  _FormLabel('What I Need Help With'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _helpCtrl,
                    maxLines: 4,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
                    decoration: _inputDeco('Describe what you\'re looking for from a mentor...'),
                  ),

                  // ── Submit ────────────────────────────────────
                  const SizedBox(height: 28),
                  GestureDetector(
                    onTap: _submit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [AppColors.green1, AppColors.blue2]),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(
                            color: AppColors.green1.withValues(alpha: 0.3),
                            blurRadius: 16, offset: const Offset(0, 4))],
                      ),
                      child: Center(child: Text(
                        'Send Request →',
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white),
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String text;
  const _FormLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.outfit(
          fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text));
=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
}
