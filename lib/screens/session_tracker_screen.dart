import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../main.dart' show baseUrl;

// ── Mentor session tracker ──────────────────────────────────────────────────

class SessionTrackerScreen extends StatefulWidget {
  const SessionTrackerScreen({super.key});

  @override
  State<SessionTrackerScreen> createState() => _SessionTrackerScreenState();
}

class _SessionTrackerScreenState extends State<SessionTrackerScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _sessions = [];
  Map<String, dynamic> _stats = {'totalSessions': 0, 'totalMinutes': 0, 'uniqueStudents': 0};

  @override
  void initState() {
    super.initState();
    _fetchSessions();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _fetchSessions() async {
    setState(() => _loading = true);
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/sessions/mentor'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200 && mounted) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _sessions = List<Map<String, dynamic>>.from(body['sessions'] as List);
          _stats    = body['stats'] as Map<String, dynamic>;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _deleteSession(String id) async {
    try {
      final token = await _getToken();
      final res = await http.delete(
        Uri.parse('$baseUrl/sessions/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200 && mounted) {
        setState(() => _sessions.removeWhere((s) => s['_id'] == id));
        _recomputeStats();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Session deleted'),
          backgroundColor: AppColors.muted,
        ));
      }
    } catch (_) {}
  }

  void _recomputeStats() {
    final total = _sessions.length;
    final mins  = _sessions.fold<int>(0, (s, x) => s + (x['duration'] as int? ?? 0));
    final students = <String>{};
    for (final s in _sessions) {
      final st = s['studentId'];
      if (st is Map) students.add(st['_id']?.toString() ?? '');
    }
    setState(() => _stats = {
      'totalSessions': total,
      'totalMinutes': mins,
      'uniqueStudents': students.length,
    });
  }

  void _openLogSheet() async {
    final token = await _getToken();
    if (!mounted) return;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LogSessionSheet(token: token ?? ''),
    );
    if (result == true) _fetchSessions();
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${months[d.month - 1]} ${d.day}, ${d.year}';
    } catch (_) { return iso; }
  }

  String _formatDuration(int mins) {
    if (mins < 60) return '${mins}m';
    final h = mins ~/ 60;
    final m = mins % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green1));
    }

    return Stack(children: [
      RefreshIndicator(
        color: AppColors.green1,
        onRefresh: _fetchSessions,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            _StatsRow(stats: _stats),
            const SizedBox(height: 20),
            if (_sessions.isEmpty)
              _EmptyState(onLog: _openLogSheet)
            else ...[
              Text('Session Log',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
              const SizedBox(height: 12),
              ..._sessions.map((s) {
                final student = s['studentId'] as Map<String, dynamic>? ?? {};
                final name    = '${student['firstName'] ?? ''} ${student['lastName'] ?? ''}'.trim();
                final topics  = List<String>.from(s['topics'] as List? ?? []);
                final notes   = s['notes'] as String? ?? '';
                final date    = _formatDate(s['date'] as String? ?? '');
                final dur     = _formatDuration(s['duration'] as int? ?? 0);

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      AppAvatar(
                        initials: name.isNotEmpty ? name.split(' ').map((w) => w[0]).take(2).join() : 'ST',
                        color: AppColors.blue2,
                        size: 40,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(name.isNotEmpty ? name : 'Student',
                              style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
                          Text('$date · $dur',
                              style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                        ]),
                      ),
                      GestureDetector(
                        onTap: () => _confirmDelete(s['_id'] as String),
                        child: const Icon(Icons.delete_outline, size: 18, color: AppColors.muted),
                      ),
                    ]),
                    if (topics.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 5, runSpacing: 5,
                        children: topics.map((t) => SkillChip(label: t)).toList(),
                      ),
                    ],
                    if (notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(notes,
                            style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted)),
                      ),
                    ],
                  ]),
                );
              }),
            ],
          ],
        ),
      ),
      Positioned(
        bottom: 16, right: 16,
        child: _FabBtn(label: '+ Log Session', onTap: _openLogSheet),
      ),
    ]);
  }

  Future<void> _confirmDelete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete session?', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: Text('This cannot be undone.', style: GoogleFonts.dmSans()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: GoogleFonts.dmSans(color: AppColors.muted))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text('Delete', style: GoogleFonts.dmSans(color: AppColors.red, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok == true) _deleteSession(id);
  }
}

// ── Stats row ───────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _StatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    final mins    = stats['totalMinutes'] as int? ?? 0;
    final hours   = (mins / 60).toStringAsFixed(1);
    return Row(children: [
      _StatCard(value: '${stats['totalSessions'] ?? 0}', label: 'Sessions', icon: '📋'),
      const SizedBox(width: 10),
      _StatCard(value: hours, label: 'Hours', icon: '⏱️'),
      const SizedBox(width: 10),
      _StatCard(value: '${stats['uniqueStudents'] ?? 0}', label: 'Students', icon: '👥'),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String value, label, icon;
  const _StatCard({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Column(children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.text)),
          Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
        ]),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onLog;
  const _EmptyState({required this.onLog});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 40),
        const Text('📋', style: TextStyle(fontSize: 44)),
        const SizedBox(height: 12),
        Text('No sessions yet', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
        const SizedBox(height: 4),
        Text('Log your first mentorship session', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
        const SizedBox(height: 20),
        GradientButton(label: '+ Log Session', onTap: onLog),
      ]),
    );
  }
}

// ── Unified log session bottom sheet ────────────────────────────────────────

class _LogSessionSheet extends StatefulWidget {
  final String token;
  const _LogSessionSheet({required this.token});

  @override
  State<_LogSessionSheet> createState() => _LogSessionSheetState();
}

class _LogSessionSheetState extends State<_LogSessionSheet> {
  // type toggle: false = mentee, true = team
  bool _isTeam = false;

  bool _loadingOptions = true;
  bool _submitting = false;

  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _teams    = [];
  String? _selectedStudentId;
  String? _selectedTeamId;

  DateTime _date     = DateTime.now();
  int _duration      = 60;
  final List<String> _topics = [];
  final _topicCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _durCtrl   = TextEditingController(text: '60');

  @override
  void initState() {
    super.initState();
    _fetchOptions();
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _notesCtrl.dispose();
    _durCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchOptions() async {
    try {
      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/sessions/my-students'),
            headers: {'Authorization': 'Bearer ${widget.token}'}),
        http.get(Uri.parse('$baseUrl/teams/mentored'),
            headers: {'Authorization': 'Bearer ${widget.token}'}),
      ]);
      if (!mounted) return;
      setState(() {
        if (results[0].statusCode == 200) {
          final raw = List<Map<String, dynamic>>.from(jsonDecode(results[0].body) as List);
          final seen = <String>{};
          _students = raw.where((s) => seen.add(s['_id']?.toString() ?? '')).toList();
          if (_students.isNotEmpty) _selectedStudentId = _students[0]['_id']?.toString();
        }
        if (results[1].statusCode == 200) {
          _teams = List<Map<String, dynamic>>.from(jsonDecode(results[1].body) as List);
          if (_teams.isNotEmpty) _selectedTeamId = _teams[0]['_id']?.toString();
        }
      });
    } catch (_) {}
    if (mounted) setState(() => _loadingOptions = false);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.green1)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _addTopic() {
    final t = _topicCtrl.text.trim();
    if (t.isEmpty || _topics.contains(t)) return;
    setState(() => _topics.add(t));
    _topicCtrl.clear();
  }

  bool get _canSubmit {
    if (_submitting || _loadingOptions) return false;
    if (_isTeam) return _selectedTeamId != null && _teams.isNotEmpty;
    return _selectedStudentId != null && _students.isNotEmpty;
  }

  Future<void> _submit() async {
    final dur = int.tryParse(_durCtrl.text.trim()) ?? 0;
    if (dur <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Enter a valid duration'), backgroundColor: AppColors.red));
      return;
    }
    setState(() => _submitting = true);
    try {
      final body = _isTeam
          ? {'teamId': _selectedTeamId, 'date': _date.toIso8601String(), 'duration': dur, 'topics': _topics, 'notes': _notesCtrl.text.trim()}
          : {'studentId': _selectedStudentId, 'date': _date.toIso8601String(), 'duration': dur, 'topics': _topics, 'notes': _notesCtrl.text.trim()};
      final endpoint = _isTeam ? '$baseUrl/sessions/team' : '$baseUrl/sessions';
      final res = await http.post(
        Uri.parse(endpoint),
        headers: {'Authorization': 'Bearer ${widget.token}', 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (res.statusCode == 201 && mounted) {
        Navigator.pop(context, true);
      } else if (mounted) {
        String msg = 'Failed to save';
        try { msg = (jsonDecode(res.body) as Map)['message'] as String? ?? msg; } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.red));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Network error'), backgroundColor: AppColors.red));
    }
    if (mounted) setState(() => _submitting = false);
  }

  String _fmtDate(DateTime d) {
    const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${mo[d.month - 1]} ${d.day}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text('Log Session',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.text)),
          const SizedBox(height: 14),

          // ── Type toggle ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              _TypeBtn(label: '👤 Mentee', active: !_isTeam,
                  onTap: () => setState(() => _isTeam = false)),
              _TypeBtn(label: '👥 Team',   active: _isTeam,
                  onTap: () => setState(() => _isTeam = true)),
            ]),
          ),
          const SizedBox(height: 18),

          // ── Picker (mentee or team) ──────────────────────────────
          _Label(_isTeam ? 'Team' : 'Mentee'),
          const SizedBox(height: 6),
          if (_loadingOptions)
            const Center(child: Padding(padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(color: AppColors.green1, strokeWidth: 2)))
          else if (_isTeam && _teams.isEmpty)
            _EmptyPickerHint('No teams assigned yet.')
          else if (!_isTeam && _students.isEmpty)
            _EmptyPickerHint('No accepted mentees yet.')
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border)),
              child: DropdownButtonHideUnderline(
                child: _isTeam
                    ? DropdownButton<String>(
                        value: _selectedTeamId,
                        isExpanded: true,
                        style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
                        items: _teams.map((t) => DropdownMenuItem(
                          value: t['_id']?.toString() ?? '',
                          child: Text(t['name'] as String? ?? ''),
                        )).toList(),
                        onChanged: (v) => setState(() => _selectedTeamId = v),
                      )
                    : DropdownButton<String>(
                        value: _selectedStudentId,
                        isExpanded: true,
                        style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
                        items: _students.map((s) => DropdownMenuItem(
                          value: s['_id']?.toString() ?? '',
                          child: Text(s['name'] as String? ?? ''),
                        )).toList(),
                        onChanged: (v) => setState(() => _selectedStudentId = v),
                      ),
              ),
            ),
          const SizedBox(height: 16),

          // ── Date ────────────────────────────────────────────────
          _Label('Date'),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border)),
              child: Row(children: [
                const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.muted),
                const SizedBox(width: 8),
                Text(_fmtDate(_date), style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text)),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 16, color: AppColors.muted),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          // ── Duration ────────────────────────────────────────────
          _Label('Duration (minutes)'),
          const SizedBox(height: 6),
          Row(children: [
            for (final p in [30, 60, 90, 120]) ...[
              GestureDetector(
                onTap: () => setState(() { _duration = p; _durCtrl.text = '$p'; }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: _duration == p ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
                    color: _duration == p ? null : AppColors.bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _duration == p ? Colors.transparent : AppColors.border),
                  ),
                  child: Text('${p}m', style: GoogleFonts.dmSans(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: _duration == p ? Colors.white : AppColors.muted)),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(child: TextField(
              controller: _durCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) => setState(() => _duration = int.tryParse(v) ?? 0),
              style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
              decoration: InputDecoration(
                hintText: 'Custom',
                hintStyle: GoogleFonts.dmSans(color: AppColors.muted, fontSize: 13),
                filled: true, fillColor: AppColors.bg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1)),
              ),
            )),
          ]),
          const SizedBox(height: 16),

          // ── Topics ──────────────────────────────────────────────
          _Label('Topics Covered'),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: TextField(
              controller: _topicCtrl,
              onSubmitted: (_) => _addTopic(),
              style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
              decoration: InputDecoration(
                hintText: 'e.g. Flutter, System Design…',
                hintStyle: GoogleFonts.dmSans(color: AppColors.muted, fontSize: 13),
                filled: true, fillColor: AppColors.bg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1)),
              ),
            )),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _addTopic,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.add, color: Colors.white, size: 18),
              ),
            ),
          ]),
          if (_topics.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: _topics.map((t) => GestureDetector(
              onTap: () => setState(() => _topics.remove(t)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: AppColors.greenBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.greenMid)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(t, style: GoogleFonts.dmSans(
                      fontSize: 12, color: AppColors.green2, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  const Icon(Icons.close, size: 12, color: AppColors.green2),
                ]),
              ),
            )).toList()),
          ],
          const SizedBox(height: 16),

          // ── Notes ───────────────────────────────────────────────
          _Label('Notes (optional)'),
          const SizedBox(height: 6),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
            decoration: InputDecoration(
              hintText: 'What was covered? Any progress or next steps?',
              hintStyle: GoogleFonts.dmSans(color: AppColors.muted, fontSize: 13),
              filled: true, fillColor: AppColors.bg,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1)),
            ),
          ),
          const SizedBox(height: 24),

          GestureDetector(
            onTap: _canSubmit ? _submit : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: _canSubmit ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
                color: _canSubmit ? null : AppColors.border,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(
                _submitting ? 'Saving…' : '✓ Save Session',
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
              )),
            ),
          ),
        ]),
      ),
    );
  }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TypeBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: active ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Center(child: Text(label,
            style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: active ? Colors.white : AppColors.muted))),
      ),
    ),
  );
}

class _EmptyPickerHint extends StatelessWidget {
  final String message;
  const _EmptyPickerHint(this.message);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.amberBorder)),
    child: Text(message, style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.amber)),
  );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.muted, letterSpacing: 0.3));
}

// ── FAB button ──────────────────────────────────────────────────────────────

class _FabBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FabBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(
            color: AppColors.green1.withValues(alpha: 0.35),
            blurRadius: 12, offset: const Offset(0, 4),
          )],
        ),
        child: Text(label, style: GoogleFonts.dmSans(
          color: Colors.white,
          fontWeight: FontWeight.w700, fontSize: 13,
        )),
      ),
    );
  }
}


// ── Student session history ──────────────────────────────────────────────────

class StudentSessionHistoryScreen extends StatefulWidget {
  const StudentSessionHistoryScreen({super.key});

  @override
  State<StudentSessionHistoryScreen> createState() => _StudentSessionHistoryScreenState();
}

class _StudentSessionHistoryScreenState extends State<StudentSessionHistoryScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _sessions = [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final res = await http.get(
        Uri.parse('$baseUrl/sessions/student'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200 && mounted) {
        setState(() => _sessions = List<Map<String, dynamic>>.from(jsonDecode(res.body) as List));
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${months[d.month - 1]} ${d.day}, ${d.year}';
    } catch (_) { return iso; }
  }

  String _formatDuration(int mins) {
    if (mins < 60) return '${mins}m';
    final h = mins ~/ 60;
    final m = mins % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green1));
    }

    if (_sessions.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('📚', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          Text('No sessions yet', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
          const SizedBox(height: 4),
          Text('Your mentorship sessions will appear here', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
        ]),
      );
    }

    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: _fetch,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _sessions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) {
          final s       = _sessions[i];
          final mentor  = s['mentorId'] as Map<String, dynamic>? ?? {};
          final name    = '${mentor['firstName'] ?? ''} ${mentor['lastName'] ?? ''}'.trim();
          final role    = mentor['designation'] as String? ?? '';
          final company = mentor['company'] as String? ?? '';
          final topics  = List<String>.from(s['topics'] as List? ?? []);
          final notes   = s['notes'] as String? ?? '';
          final date    = _formatDate(s['date'] as String? ?? '');
          final dur     = _formatDuration(s['duration'] as int? ?? 0);

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                AppAvatar(
                  initials: name.isNotEmpty ? name.split(' ').map((w) => w[0]).take(2).join() : 'ME',
                  color: AppColors.green1,
                  size: 42,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name.isNotEmpty ? name : 'Mentor',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
                    if (role.isNotEmpty || company.isNotEmpty)
                      Text([if (role.isNotEmpty) role, if (company.isNotEmpty) company].join(' · '),
                          style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(date, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(20)),
                    child: Text(dur, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.green2)),
                  ),
                ]),
              ]),
              if (topics.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 5, runSpacing: 5, children: topics.map((t) => SkillChip(label: t)).toList()),
              ],
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8)),
                  child: Text(notes, style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted)),
                ),
              ],
            ]),
          );
        },
      ),
    );
  }
}
