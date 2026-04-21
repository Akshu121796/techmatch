<<<<<<< HEAD
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'chats_screen.dart';
import 'session_tracker_screen.dart';
import 'team_chat_screen.dart';
import 'goal_board_screen.dart';
import '../main.dart' show baseUrl;

// ═══════════════════════════════════════════════════════════════════
// Shell
// ═══════════════════════════════════════════════════════════════════
=======
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'swipe_screen.dart';
import 'chats_screen.dart';
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

class MentorDashboardScreen extends StatefulWidget {
  final Function(ChatMatch)? onOpenChat;
  const MentorDashboardScreen({super.key, this.onOpenChat});

  @override
  State<MentorDashboardScreen> createState() => _MentorDashboardScreenState();
}

class _MentorDashboardScreenState extends State<MentorDashboardScreen> {
  int _tab = 0;
<<<<<<< HEAD
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchPendingCount();
  }

  Future<void> _fetchPendingCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/mentor-requests/incoming'),
            headers: {'Authorization': 'Bearer $token'}),
        http.get(Uri.parse('$baseUrl/mentor-requests'),
            headers: {'Authorization': 'Bearer $token'}),
      ]);
      if (!mounted) return;
      int count = 0;
      if (results[0].statusCode == 200) {
        count += (jsonDecode(results[0].body) as List).length;
      }
      if (results[1].statusCode == 200) {
        final body = jsonDecode(results[1].body) as Map<String, dynamic>;
        count += ((body['pending'] as List?) ?? []).length;
      }
      setState(() => _pendingCount = count);
    } catch (_) {}
  }

  void _switchToRequests() => setState(() { _tab = 1; _pendingCount = 0; });
  void _switchToTeams()    => setState(() => _tab = 2);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // ── Tab bar ──────────────────────────────────────────────
=======
  List<ChatMatch> _menteeMatches = [
    ChatMatch(id: 4, name: 'Sneha Kulkarni', initials: 'SK', color: Color(0xFFF59E0B),
      domain: 'AI/ML', lastMsg: 'Thanks for accepting! When can we call?', time: '5m ago', unread: 1),
  ];

  void _handleMatch(Student s) {
    if (_menteeMatches.any((m) => m.id == s.id)) return;
    setState(() => _menteeMatches = [..._menteeMatches, s.toMatch(lastMsg: 'Mentorship accepted 🎓', time: 'just now', unread: 1)]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Tab bar
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
      Container(
        color: AppColors.card,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
<<<<<<< HEAD
            _TabBtn(label: '🏠 Overview',  active: _tab == 0, onTap: () => setState(() => _tab = 0)),
            const SizedBox(width: 8),
            Stack(clipBehavior: Clip.none, children: [
              _TabBtn(label: '📬 Requests', active: _tab == 1, onTap: _switchToRequests),
              if (_pendingCount > 0)
                Positioned(
                  right: -4, top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                    child: Text('$_pendingCount',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
            ]),
            const SizedBox(width: 8),
            _TabBtn(label: '👥 Teams',    active: _tab == 2, onTap: _switchToTeams),
            const SizedBox(width: 8),
            _TabBtn(label: '📊 Sessions', active: _tab == 3, onTap: () => setState(() => _tab = 3)),
            const SizedBox(width: 8),
            _TabBtn(label: '💬 Chat',     active: _tab == 4, onTap: () => setState(() => _tab = 4)),
=======
            _TabBtn(label: '🔍 Discover', active: _tab == 0, onTap: () => setState(() => _tab = 0)),
            const SizedBox(width: 8),
            _TabBtn(label: '📬 Requests', active: _tab == 1, onTap: () => setState(() => _tab = 1)),
            const SizedBox(width: 8),
            _TabBtn(label: '👥 Mentees', active: _tab == 2, onTap: () => setState(() => _tab = 2)),
            const SizedBox(width: 8),
            _TabBtn(label: '💬 Chat', active: _tab == 3, onTap: () => setState(() => _tab = 3)),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
          ]),
        ),
      ),
      const Divider(height: 1, color: AppColors.border),
      Expanded(child: _buildContent()),
    ]);
  }

  Widget _buildContent() {
    switch (_tab) {
<<<<<<< HEAD
      case 0: return _OverviewTab(onViewRequests: _switchToRequests, onViewTeams: _switchToTeams);
      case 1: return const _RequestsTab();
      case 2: return const _TeamsTab();
      case 3: return const SessionTrackerScreen();
      case 4: return const ChatsScreen();
      default: return const SizedBox.shrink();
=======
      case 0:
        return SwipeScreen(profiles: AppData.students, onMatch: _handleMatch, isMentor: true);
      case 1:
        return _RequestsTab();
      case 2:
        return _MenteesTab();
      case 3:
        return ChatsScreen(matches: _menteeMatches);
      default:
        return const SizedBox.shrink();
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
    }
  }
}

<<<<<<< HEAD
// ═══════════════════════════════════════════════════════════════════
// Tab 0 — Overview
// ═══════════════════════════════════════════════════════════════════

class _OverviewTab extends StatefulWidget {
  final VoidCallback onViewRequests;
  final VoidCallback onViewTeams;
  const _OverviewTab({required this.onViewRequests, required this.onViewTeams});

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  bool _loading = true;
  String _firstName = '';
  List<Map<String, dynamic>> _requests       = [];
  List<Map<String, dynamic>> _teams          = [];
  List<Map<String, dynamic>> _recentSessions = [];
  List<Map<String, dynamic>> _goalStats      = [];
  Map<String, dynamic> _sessionStats = {'totalSessions': 0, 'totalMinutes': 0, 'uniqueStudents': 0};
  String? _token;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    _token     = prefs.getString('token');
    _firstName = prefs.getString('firstName') ?? '';

    try {
      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/mentor-requests/incoming'),
            headers: {'Authorization': 'Bearer $_token'}),
        http.get(Uri.parse('$baseUrl/teams/mentored'),
            headers: {'Authorization': 'Bearer $_token'}),
        http.get(Uri.parse('$baseUrl/sessions/mentor'),
            headers: {'Authorization': 'Bearer $_token'}),
        http.get(Uri.parse('$baseUrl/mentor/goal-stats'),
            headers: {'Authorization': 'Bearer $_token'}),
      ]);
      if (!mounted) return;
      setState(() {
        if (results[0].statusCode == 200) {
          _requests = List<Map<String, dynamic>>.from(jsonDecode(results[0].body) as List);
        }
        if (results[1].statusCode == 200) {
          _teams = List<Map<String, dynamic>>.from(jsonDecode(results[1].body) as List);
        }
        if (results[2].statusCode == 200) {
          final body = jsonDecode(results[2].body) as Map<String, dynamic>;
          _sessionStats  = body['stats']    as Map<String, dynamic>? ?? _sessionStats;
          final allSessions = List<Map<String, dynamic>>.from(body['sessions'] as List? ?? []);
          _recentSessions = allSessions.take(3).toList();
        }
        if (results[3].statusCode == 200) {
          _goalStats = List<Map<String, dynamic>>.from(jsonDecode(results[3].body) as List);
        }
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, dynamic>? _statsForTeam(String teamId) {
    try {
      return _goalStats.firstWhere((s) => s['teamId'].toString() == teamId);
    } catch (_) { return null; }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green1));
    }
    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _buildBanner(),
          _buildStats(),
          if (_requests.isNotEmpty) ...[
            _SectionHeader(
              title: 'Pending Requests',
              action: _requests.length > 2 ? 'See all (${_requests.length})' : null,
              onAction: widget.onViewRequests,
            ),
            ..._requests.take(2).map(_buildRequestRow),
          ],
          _SectionHeader(
            title: 'Active Teams',
            action: _teams.length > 3 ? 'See all' : null,
            onAction: widget.onViewTeams,
          ),
          if (_teams.isEmpty)
            _buildEmptyTeams()
          else
            ..._teams.take(3).map((t) => _TeamRowTile(
                  team: t, onTap: widget.onViewTeams,
                  goalStats: _statsForTeam(t['_id']?.toString() ?? ''),
                )),
          _SectionHeader(title: 'Mentorship Insights'),
          _buildAnalytics(),
        ],
      ),
    );
  }

  // ── Banner ────────────────────────────────────────────────────

  Widget _buildBanner() {
    final subtext = _teams.isEmpty && _requests.isEmpty
        ? 'No active teams yet — accept requests to get started.'
        : '${_teams.length} active ${_teams.length == 1 ? 'team' : 'teams'}'
          '${_requests.isNotEmpty ? ' · ${_requests.length} pending ${_requests.length == 1 ? 'request' : 'requests'}' : ''}';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.green1, AppColors.blue2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$_greeting${_firstName.isNotEmpty ? ', $_firstName' : ''}! 👋',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
        const SizedBox(height: 4),
        Text(subtext,
            style: GoogleFonts.dmSans(fontSize: 13, color: Colors.white.withValues(alpha: 0.9))),
      ]),
    );
  }

  // ── Stats row ─────────────────────────────────────────────────

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(children: [
        Expanded(child: _StatCard(
          icon: '👥',
          label: 'Active Teams',
          value: '${_teams.length}',
          color: AppColors.greenBg,
          borderColor: AppColors.greenMid,
          valueColor: AppColors.green2,
          onTap: widget.onViewTeams,
        )),
        const SizedBox(width: 12),
        Expanded(child: _StatCard(
          icon: '📬',
          label: 'Pending Requests',
          value: '${_requests.length}',
          color: _requests.isNotEmpty ? AppColors.amberBg : AppColors.bg,
          borderColor: _requests.isNotEmpty ? AppColors.amberBorder : AppColors.border,
          valueColor: _requests.isNotEmpty ? AppColors.amber : AppColors.muted,
          onTap: _requests.isNotEmpty ? widget.onViewRequests : null,
        )),
      ]),
    );
  }

  // ── Request preview row ───────────────────────────────────────

  Widget _buildRequestRow(Map<String, dynamic> r) {
    final student  = r['studentId'] as Map<String, dynamic>? ?? {};
    final fn       = student['firstName'] as String? ?? '';
    final ln       = student['lastName']  as String? ?? '';
    final initials = '${fn.isNotEmpty ? fn[0] : '?'}${ln.isNotEmpty ? ln[0] : '?'}';
    final skills   = List<String>.from(student['skills'] as List? ?? []);
    final expiry   = _expiryLabel(r['expiresAt'] as String? ?? '');

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amberBorder),
      ),
      child: Row(children: [
        AppAvatar(initials: initials, color: AppColors.amber, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$fn $ln'.trim(),
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
            if (skills.isNotEmpty)
              Text(skills.take(3).join(' · '),
                  style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted)),
            if (expiry.isNotEmpty)
              Text(expiry,
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: AppColors.amber, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: widget.onViewRequests,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.amber,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('Review',
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700, fontSize: 12, color: Colors.white)),
          ),
        ),
      ]),
    );
  }

  // ── Empty teams placeholder ───────────────────────────────────

  Widget _buildEmptyTeams() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🤝', style: TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text('No active teams yet',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.text)),
          const SizedBox(height: 2),
          Text('Accept team requests to start mentoring.',
              style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
        ]),
      ),
    );
  }

  // ── Analytics section ─────────────────────────────────────────

  Widget _buildAnalytics() {
    final totalMins      = _sessionStats['totalMinutes']  as int? ?? 0;
    final totalHrs       = totalMins ~/ 60;
    final totalSess      = _sessionStats['totalSessions'] as int? ?? 0;
    final completedGoals = _goalStats.fold<int>(0, (s, t) => s + (t['completed'] as int? ?? 0));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Left: metric cards ──────────────────────────────
            Expanded(
              flex: 5,
              child: Column(children: [
                _InsightMetricCard(label: 'Total Hours',     value: '$totalHrs'),
                const SizedBox(height: 10),
                _InsightMetricCard(label: 'Sessions',        value: '$totalSess'),
                const SizedBox(height: 10),
                _InsightMetricCard(label: 'Goals Completed', value: '$completedGoals'),
              ]),
            ),
            const SizedBox(width: 12),
            // ── Right: recent activity ──────────────────────────
            Expanded(
              flex: 6,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Recent Activity',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                const SizedBox(height: 10),
                if (_recentSessions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('No sessions yet',
                        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                  )
                else
                  ..._recentSessions.map((s) {
                    final isTeam  = s['teamId'] != null && s['studentId'] == null;
                    final student = s['studentId'] as Map<String, dynamic>?;
                    final team    = s['teamId']    as Map<String, dynamic>?;
                    final name    = isTeam
                        ? (team?['name'] as String? ?? 'Team')
                        : '${student?['firstName'] ?? ''} ${student?['lastName'] ?? ''}'.trim();
                    final topics  = List<String>.from(s['topics'] as List? ?? []);
                    final dur     = _fmtDur(s['duration'] as int? ?? 0);
                    final ago     = _timeAgo(s['date'] as String? ?? '');
                    final label   = topics.isNotEmpty ? topics.first : (isTeam ? 'Team session' : 'Session');

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          width: 8, height: 8,
                          margin: const EdgeInsets.only(top: 4, right: 8),
                          decoration: const BoxDecoration(
                              color: AppColors.green1, shape: BoxShape.circle),
                        ),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: AppColors.text)),
                          const SizedBox(height: 2),
                          Text(
                            '${name.isNotEmpty ? name : (isTeam ? 'Team' : 'Student')} · $dur${ago.isNotEmpty ? ' · $ago' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.dmSans(fontSize: 10.5, color: AppColors.muted),
                          ),
                        ])),
                      ]),
                    );
                  }),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtDur(int mins) {
    if (mins < 60) return '${mins}m';
    final h = mins ~/ 60; final m = mins % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  String _timeAgo(String iso) {
    try {
      final diff = DateTime.now().difference(DateTime.parse(iso).toLocal());
      if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
      if (diff.inHours   < 24)  return '${diff.inHours}h ago';
      if (diff.inDays    < 7)   return '${diff.inDays}d ago';
      final d = DateTime.parse(iso).toLocal();
      const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${mo[d.month - 1]} ${d.day}';
    } catch (_) { return ''; }
  }

  String _expiryLabel(String raw) {
    try {
      final diff = DateTime.parse(raw).difference(DateTime.now());
      if (diff.isNegative) return 'Expired';
      if (diff.inDays > 0)  return '${diff.inDays}d ${diff.inHours % 24}h left';
      if (diff.inHours > 0) return '${diff.inHours}h left';
      return '${diff.inMinutes}m left';
    } catch (_) {
      return '';
    }
  }
}

// ═══════════════════════════════════════════════════════════════════
// Tab 2 — Teams (live data from /teams/mentored)
// ═══════════════════════════════════════════════════════════════════

class _TeamsTab extends StatefulWidget {
  const _TeamsTab();

  @override
  State<_TeamsTab> createState() => _TeamsTabState();
}

class _TeamsTabState extends State<_TeamsTab> {
  bool _loading = true;
  List<Map<String, dynamic>> _teams     = [];
  List<Map<String, dynamic>> _goalStats = [];
  String? _token;
  String? _myId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _myId  = prefs.getString('userId');
    try {
      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/teams/mentored'),
            headers: {'Authorization': 'Bearer $_token'}),
        http.get(Uri.parse('$baseUrl/mentor/goal-stats'),
            headers: {'Authorization': 'Bearer $_token'}),
      ]);
      if (!mounted) return;
      if (results[0].statusCode == 200) {
        setState(() {
          _teams = List<Map<String, dynamic>>.from(jsonDecode(results[0].body) as List);
        });
      } else {
        setState(() { _error = 'Could not load teams'; });
      }
      if (results[1].statusCode == 200) {
        setState(() {
          _goalStats = List<Map<String, dynamic>>.from(jsonDecode(results[1].body) as List);
        });
      }
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) setState(() { _loading = false; _error = 'Network error'; });
    }
  }

  Map<String, dynamic>? _statsFor(String teamId) {
    try {
      return _goalStats.firstWhere((s) => s['teamId'].toString() == teamId);
    } catch (_) { return null; }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green1));
    }
    if (_error != null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('⚠️', style: TextStyle(fontSize: 36)),
        const SizedBox(height: 12),
        Text(_error!, style: GoogleFonts.dmSans(color: AppColors.red, fontSize: 14)),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: _load,
          child: Text('Retry',
              style: GoogleFonts.dmSans(
                  color: AppColors.green1, fontWeight: FontWeight.w700, fontSize: 14)),
        ),
      ]));
    }
    if (_teams.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🤝', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 12),
        Text('No teams assigned yet',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
        const SizedBox(height: 4),
        Text('Accept a team request to start mentoring.',
            style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
      ]));
    }
    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _teams.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) => _TeamDetailCard(
            team: _teams[i], token: _token ?? '', myId: _myId ?? '',
            goalStats: _statsFor(_teams[i]['_id']?.toString() ?? '')),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Tab 1 — Requests (team + individual)
// ═══════════════════════════════════════════════════════════════════

class _RequestsTab extends StatefulWidget {
  const _RequestsTab();

  @override
  State<_RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<_RequestsTab> {
  bool _loading = true;
  List<Map<String, dynamic>> _teamRequests       = []; // from GET /mentor-requests
  List<Map<String, dynamic>> _individualRequests = []; // from GET /mentor-requests/incoming
  String? _error;
  String? _token;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token');
      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/mentor-requests'),
            headers: {'Authorization': 'Bearer $_token'}),
        http.get(Uri.parse('$baseUrl/mentor-requests/incoming'),
            headers: {'Authorization': 'Bearer $_token'}),
      ]);
      if (!mounted) return;
      setState(() {
        if (results[0].statusCode == 200) {
          final body = jsonDecode(results[0].body) as Map<String, dynamic>;
          _teamRequests = List<Map<String, dynamic>>.from(
              (body['pending'] as List?) ?? []);
        }
        if (results[1].statusCode == 200) {
          _individualRequests = List<Map<String, dynamic>>.from(
              jsonDecode(results[1].body) as List);
        }
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Network error'; _loading = false; });
    }
  }

  Future<void> _respondTeam(String teamId, String action, String teamName) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/teams/$teamId/mentor-respond'),
        headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
        body: jsonEncode({'action': action}),
      );
      if (res.statusCode == 200 && mounted) {
        setState(() => _teamRequests.removeWhere((r) => r['_id'] == teamId));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(action == 'accept'
              ? 'Accepted $teamName\'s request!'
              : 'Declined $teamName\'s request'),
          backgroundColor: action == 'accept' ? AppColors.green1 : AppColors.muted,
        ));
      }
    } catch (_) {
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Network error. Please try again.'),
        backgroundColor: AppColors.red,
      )); }
    }
  }

  Future<void> _respondIndividual(String requestId, String action, String name) async {
    try {
      final res = await http.patch(
        Uri.parse('$baseUrl/mentor-requests/$requestId/respond'),
        headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
        body: jsonEncode({'action': action}),
      );
      if (res.statusCode == 200 && mounted) {
        setState(() => _individualRequests.removeWhere((r) => r['_id'] == requestId));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(action == 'accepted'
              ? 'Accepted $name\'s request!'
              : 'Declined $name\'s request'),
          backgroundColor: action == 'accepted' ? AppColors.green1 : AppColors.muted,
        ));
      }
    } catch (_) {
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Network error. Please try again.'),
        backgroundColor: AppColors.red,
      )); }
    }
  }

  String _expiryLabel(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final diff = DateTime.parse(raw).difference(DateTime.now());
      if (diff.isNegative) return 'Expired';
      if (diff.inDays > 0)  return '${diff.inDays}d ${diff.inHours % 24}h left';
      if (diff.inHours > 0) return '${diff.inHours}h ${diff.inMinutes % 60}m left';
      return '${diff.inMinutes}m left';
    } catch (_) { return ''; }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green1));
    }
    if (_error != null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('⚠️', style: TextStyle(fontSize: 36)),
        const SizedBox(height: 12),
        Text(_error!, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.red)),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _fetch,
          child: Text('Retry',
              style: GoogleFonts.dmSans(color: AppColors.green1, fontWeight: FontWeight.w700)),
        ),
      ]));
    }
    if (_teamRequests.isEmpty && _individualRequests.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('📭', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 12),
        Text('No pending requests',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
        const SizedBox(height: 4),
        Text('New requests will appear here',
            style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
      ]));
    }

    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: _fetch,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // ── Team requests ──────────────────────────────────────
          if (_teamRequests.isNotEmpty) ...[
            _RequestSectionHeader(label: '👥 Team Requests', count: _teamRequests.length),
            ..._teamRequests.map((r) => _TeamRequestCard(
              team: r,
              onAccept: () => _respondTeam(r['_id'] as String, 'accept',   r['name'] as String? ?? 'Team'),
              onDecline: () => _respondTeam(r['_id'] as String, 'decline', r['name'] as String? ?? 'Team'),
            )),
            const SizedBox(height: 8),
          ],
          // ── Individual requests ────────────────────────────────
          if (_individualRequests.isNotEmpty) ...[
            _RequestSectionHeader(label: '👤 Individual Requests', count: _individualRequests.length),
            ..._individualRequests.map((r) {
              final student   = r['studentId'] as Map<String, dynamic>? ?? {};
              final firstName = student['firstName'] as String? ?? '';
              final lastName  = student['lastName']  as String? ?? '';
              final fullName  = '$firstName $lastName'.trim();
              final initials  = '${firstName.isNotEmpty ? firstName[0] : 'U'}${lastName.isNotEmpty ? lastName[0] : 'N'}';
              final branch    = student['branch'] as String? ?? '';
              final year      = student['year']   as String? ?? '';
              final expiry    = _expiryLabel(r['expiresAt'] as String?);
              final requestId = r['_id'] as String;
              final purpose   = r['purpose']  as String? ?? '';
              final aboutMe   = r['aboutMe']  as String? ?? '';
              final skills    = List<String>.from(r['skills']  as List? ?? []);
              final helpWith  = r['helpWith'] as String? ?? '';

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12, offset: const Offset(0, 2))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // ── Header ──────────────────────────────────
                  Row(children: [
                    AppAvatar(initials: initials, color: AppColors.blue2, size: 46),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(fullName,
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                      if (branch.isNotEmpty || year.isNotEmpty)
                        Text(
                          [if (branch.isNotEmpty) branch, if (year.isNotEmpty) 'Year $year'].join(' · '),
                          style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted),
                        ),
                    ])),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: AppColors.amberBg,
                            border: Border.all(color: AppColors.amberBorder),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('Pending',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w600, fontSize: 11, color: AppColors.amber)),
                      ),
                      if (expiry.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(expiry, style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.muted)),
                      ],
                    ]),
                  ]),
                  // ── Purpose badge ────────────────────────────
                  if (purpose.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.greenBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.greenMid),
                      ),
                      child: Text(purpose,
                          style: GoogleFonts.dmSans(
                              fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.green2)),
                    ),
                  ],
                  // ── About me ─────────────────────────────────
                  if (aboutMe.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _SheetLabel('About Me'),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: AppColors.bg, borderRadius: BorderRadius.circular(8)),
                      child: Text(aboutMe,
                          style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted, height: 1.4)),
                    ),
                  ],
                  // ── Skills ───────────────────────────────────
                  if (skills.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(spacing: 5, runSpacing: 5,
                        children: skills.map((s) => SkillChip(label: s)).toList()),
                  ],
                  // ── What I need help with ────────────────────
                  if (helpWith.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _SheetLabel('What I Need Help With'),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.blueBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.blueMid),
                      ),
                      child: Text(helpWith,
                          style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.text, height: 1.4)),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: GradientButton(
                      label: '✓ Accept',
                      onTap: () => _respondIndividual(requestId, 'accepted', fullName),
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: GestureDetector(
                      onTap: () => _respondIndividual(requestId, 'declined', fullName),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                            color: AppColors.redBg,
                            border: Border.all(color: AppColors.redBorder),
                            borderRadius: BorderRadius.circular(12)),
                        child: Center(child: Text('✕ Decline',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.red))),
                      ),
                    )),
                  ]),
                ]),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _RequestSectionHeader extends StatelessWidget {
  final String label;
  final int count;
  const _RequestSectionHeader({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Text(label,
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.amberBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.amberBorder),
          ),
          child: Text('$count',
              style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.amber)),
        ),
      ]),
    );
  }
}

class _TeamRequestCard extends StatelessWidget {
  final Map<String, dynamic> team;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  const _TeamRequestCard({required this.team, required this.onAccept, required this.onDecline});

  void _showDetails(BuildContext context) {
    final teamName  = team['name']   as String? ?? 'Team';
    final domain    = team['domain'] as String? ?? '';
    final members   = (team['members'] as List? ?? []).cast<Map<String, dynamic>>();
    final mentorReq = team['mentorRequest'] as Map<String, dynamic>? ?? {};
    final projTitle = mentorReq['projectTitle']       as String? ?? '';
    final projDesc  = mentorReq['projectDescription'] as String? ?? '';
    final message   = mentorReq['message']            as String? ?? '';
    final docUrl    = mentorReq['projectDocUrl']      as String? ?? '';
    final docName   = mentorReq['projectDocName']     as String? ?? '';
    final sentAt    = mentorReq['sentAt']             as String?;
    final dc        = AppColors.domainColor(domain);

    String? sentLabel;
    if (sentAt != null) {
      final dt = DateTime.tryParse(sentAt)?.toLocal();
      if (dt != null) {
        const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        sentLabel = '${mo[dt.month - 1]} ${dt.day}, ${dt.year}';
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Expanded(
              child: ListView(
                controller: ctrl,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // ── Header ──────────────────────────────────────
                  Row(children: [
                    Container(
                      width: 50, height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [dc, AppColors.blue2]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(child: Text(
                        teamName.isNotEmpty ? teamName[0].toUpperCase() : 'T',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                      )),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(teamName,
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.text)),
                      Text(
                        '${members.length} ${members.length == 1 ? 'member' : 'members'}'
                        '${domain.isNotEmpty ? ' · $domain' : ''}',
                        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted),
                      ),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                          color: AppColors.amberBg,
                          border: Border.all(color: AppColors.amberBorder),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text('Pending',
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w600, fontSize: 11, color: AppColors.amber)),
                    ),
                  ]),
                  if (sentLabel != null) ...[
                    const SizedBox(height: 6),
                    Text('Sent on $sentLabel',
                        style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted)),
                  ],

                  // ── Project title ────────────────────────────────
                  if (projTitle.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _SheetLabel('Project'),
                    const SizedBox(height: 6),
                    Text(projTitle,
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                  ],

                  // ── Project description ──────────────────────────
                  if (projDesc.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SheetLabel('Description'),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border)),
                      child: Text(projDesc,
                          style: GoogleFonts.dmSans(
                              fontSize: 13, color: AppColors.muted, height: 1.5)),
                    ),
                  ],

                  // ── Specific help needed ─────────────────────────
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SheetLabel('Specific help needed'),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: AppColors.blueBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.blueMid)),
                      child: Text(message,
                          style: GoogleFonts.dmSans(
                              fontSize: 13, color: AppColors.text, height: 1.5)),
                    ),
                  ],

                  // ── Document ─────────────────────────────────────
                  if (docUrl.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SheetLabel('Attached Document'),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final uri = Uri.tryParse(docUrl);
                        if (uri != null && await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                            color: AppColors.greenBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.greenMid)),
                        child: Row(children: [
                          const Text('📄', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              docName.isNotEmpty ? docName : 'View Document',
                              style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColors.green2),
                            ),
                          ),
                          const Icon(Icons.open_in_new_rounded,
                              size: 16, color: AppColors.green2),
                        ]),
                      ),
                    ),
                  ],

                  // ── Members ──────────────────────────────────────
                  if (members.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _SheetLabel('Team Members'),
                    const SizedBox(height: 8),
                    ...members.asMap().entries.map((e) {
                      const colors = [
                        AppColors.green1, AppColors.blue2,
                        Color(0xFFF59E0B), Color(0xFF7C3AED),
                      ];
                      final m      = e.value;
                      final fn     = m['firstName'] as String? ?? '';
                      final ln     = m['lastName']  as String? ?? '';
                      final skills = List<String>.from(m['skills'] as List? ?? []);
                      final color  = colors[e.key % colors.length];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border)),
                        child: Row(children: [
                          AppAvatar(
                            initials: '${fn.isNotEmpty ? fn[0] : '?'}${ln.isNotEmpty ? ln[0] : ''}',
                            color: color, size: 34,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('$fn $ln'.trim(),
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.text)),
                            if (skills.isNotEmpty)
                              Text(skills.take(3).join(' · '),
                                  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                          ])),
                        ]),
                      );
                    }),
                  ],

                  // ── Actions ──────────────────────────────────────
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(child: GradientButton(
                      label: '✓ Accept',
                      onTap: () { Navigator.pop(context); onAccept(); },
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: GestureDetector(
                      onTap: () { Navigator.pop(context); onDecline(); },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                            color: AppColors.redBg,
                            border: Border.all(color: AppColors.redBorder),
                            borderRadius: BorderRadius.circular(12)),
                        child: Center(child: Text('✕ Decline',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.red))),
                      ),
                    )),
                  ]),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teamName  = team['name']   as String? ?? 'Team';
    final domain    = team['domain'] as String? ?? '';
    final members   = (team['members'] as List? ?? []);
    final mentorReq = team['mentorRequest'] as Map<String, dynamic>? ?? {};
    final projTitle = mentorReq['projectTitle'] as String? ?? '';
    final hasDoc    = (mentorReq['projectDocUrl'] as String? ?? '').isNotEmpty;
    final dc        = AppColors.domainColor(domain);

    return GestureDetector(
      onTap: () => _showDetails(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [dc, AppColors.blue2]),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Center(child: Text(
                teamName.isNotEmpty ? teamName[0].toUpperCase() : 'T',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(teamName,
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
              Text(
                '${members.length} ${members.length == 1 ? 'member' : 'members'}'
                '${domain.isNotEmpty ? ' · $domain' : ''}',
                style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted),
              ),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.amberBg,
                  border: Border.all(color: AppColors.amberBorder),
                  borderRadius: BorderRadius.circular(20)),
              child: Text('Pending',
                  style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600, fontSize: 11, color: AppColors.amber)),
            ),
          ]),
          if (projTitle.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(projTitle,
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.text)),
          ],
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.muted),
            const SizedBox(width: 4),
            Text('Tap to view full details',
                style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted)),
            if (hasDoc) ...[
              const SizedBox(width: 10),
              const Text('📄', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 2),
              Text('Doc attached',
                  style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.green2, fontWeight: FontWeight.w600)),
            ],
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: GradientButton(label: '✓ Accept', onTap: onAccept)),
            const SizedBox(width: 8),
            Expanded(child: GestureDetector(
              onTap: onDecline,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                    color: AppColors.redBg,
                    border: Border.all(color: AppColors.redBorder),
                    borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text('✕ Decline',
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.red))),
              ),
            )),
          ]),
        ]),
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  final String text;
  const _SheetLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.dmSans(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: AppColors.muted,
          letterSpacing: 0.3));
}

// ═══════════════════════════════════════════════════════════════════
// Shared card/row widgets
// ═══════════════════════════════════════════════════════════════════

// Full detail card — used in Teams tab
class _TeamDetailCard extends StatelessWidget {
  final Map<String, dynamic> team;
  final String token;
  final String myId;
  final Map<String, dynamic>? goalStats;
  const _TeamDetailCard({required this.team, required this.token, required this.myId, this.goalStats});

  static const _avatarColors = [
    AppColors.green1,
    AppColors.blue2,
    Color(0xFFF59E0B),
    Color(0xFF7C3AED),
  ];

  void _showInfoSheet(BuildContext context) {
    final teamName   = team['name']        as String? ?? 'Team';
    final domain     = team['domain']      as String? ?? '';
    final description = team['description'] as String? ?? '';
    final createdAt  = team['createdAt']   as String?;
    final members    = (team['members'] as List? ?? []).cast<Map<String, dynamic>>();
    final dc         = AppColors.domainColor(domain);

    String? createdLabel;
    if (createdAt != null) {
      final dt = DateTime.tryParse(createdAt)?.toLocal();
      if (dt != null) {
        createdLabel = '${dt.day}/${dt.month}/${dt.year}';
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.85,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(children: [
            // drag handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // ── Header ────────────────────────────────────
                  Row(children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [dc, AppColors.blue2]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          teamName.isNotEmpty ? teamName[0].toUpperCase() : 'T',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(teamName,
                            style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.text)),
                        if (createdLabel != null)
                          Text('Created $createdLabel',
                              style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                      ]),
                    ),
                    if (domain.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: dc.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: dc.withValues(alpha: 0.35)),
                        ),
                        child: Text(domain,
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w600, fontSize: 12, color: dc)),
                      ),
                  ]),
                  // ── Description ───────────────────────────────
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text('About the project',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w700, fontSize: 13.5, color: AppColors.text)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(description,
                          style: GoogleFonts.dmSans(
                              fontSize: 13, color: AppColors.muted, height: 1.5)),
                    ),
                  ],
                  // ── Members ───────────────────────────────────
                  const SizedBox(height: 20),
                  Row(children: [
                    Text('Team Members',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w700, fontSize: 13.5, color: AppColors.text)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.greenBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.greenMid),
                      ),
                      child: Text('${members.length}',
                          style: GoogleFonts.dmSans(
                              fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.green2)),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  ...members.asMap().entries.map((e) {
                    final m  = e.value;
                    final fn = m['firstName'] as String? ?? '';
                    final ln = m['lastName']  as String? ?? '';
                    final skills = List<String>.from(m['skills'] as List? ?? []);
                    final color  = _avatarColors[e.key % _avatarColors.length];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(children: [
                        AppAvatar(
                          initials: '${fn.isNotEmpty ? fn[0] : '?'}${ln.isNotEmpty ? ln[0] : ''}',
                          color: color,
                          size: 36,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('$fn $ln'.trim(),
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.text)),
                            if (skills.isNotEmpty)
                              Text(skills.take(3).join(' · '),
                                  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                          ]),
                        ),
                      ]),
                    );
                  }),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teamId   = team['_id']    as String? ?? '';
    final teamName = team['name']   as String? ?? 'Team';
    final domain   = team['domain'] as String? ?? '';
    final members  = (team['members'] as List? ?? []).cast<Map<String, dynamic>>();
    final dc       = AppColors.domainColor(domain);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Name + domain (tappable → info sheet) ─────────────
        GestureDetector(
          onTap: () => _showInfoSheet(context),
          child: Row(children: [
            Expanded(
              child: Text(teamName,
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
            ),
            if (domain.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: dc.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: dc.withValues(alpha: 0.3)),
                ),
                child: Text(domain,
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600, fontSize: 11, color: dc)),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.muted),
          ]),
        ),
        const SizedBox(height: 14),
        // ── Member avatars ─────────────────────────────────────
        Row(children: [
          ...members.take(4).toList().asMap().entries.map((e) {
            final m  = e.value;
            final fn = m['firstName'] as String? ?? '';
            final ln = m['lastName']  as String? ?? '';
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: AppAvatar(
                initials: '${fn.isNotEmpty ? fn[0] : '?'}${ln.isNotEmpty ? ln[0] : ''}',
                color: _avatarColors[e.key % _avatarColors.length],
                size: 32,
              ),
            );
          }),
          if (members.length > 4)
            Container(
              width: 32, height: 32,
              decoration: const BoxDecoration(color: AppColors.border, shape: BoxShape.circle),
              child: Center(child: Text('+${members.length - 4}',
                  style: GoogleFonts.dmSans(
                      fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.muted))),
            ),
          const SizedBox(width: 8),
          Text('${members.length} ${members.length == 1 ? 'member' : 'members'}',
              style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted)),
        ]),
        // ── Goal progress ──────────────────────────────────────
        Builder(builder: (_) {
          final total     = goalStats?['total']     as int? ?? 0;
          final completed = goalStats?['completed'] as int? ?? 0;
          if (total == 0) return const SizedBox(height: 16);
          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: _ProgressBar(completed: completed, total: total),
          );
        }),
        const SizedBox(height: 16),
        // ── Actions ────────────────────────────────────────────
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => TeamChatScreen(
                    teamId: teamId, teamName: teamName, token: token),
              )),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: AppColors.blueBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.blueMid),
                ),
                child: Center(child: Text('💬 Chat',
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.blue2))),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => GoalBoardScreen(
                    teamId: teamId, myId: myId, canAdd: true, canDelete: true),
              )),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text('🎯 Goals',
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white))),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}

// Compact row — used in Overview preview
class _TeamRowTile extends StatelessWidget {
  final Map<String, dynamic> team;
  final VoidCallback onTap;
  final Map<String, dynamic>? goalStats;
  const _TeamRowTile({required this.team, required this.onTap, this.goalStats});

  @override
  Widget build(BuildContext context) {
    final teamName = team['name']   as String? ?? 'Team';
    final domain   = team['domain'] as String? ?? '';
    final members  = (team['members'] as List? ?? []);
    final dc       = AppColors.domainColor(domain);
    final total     = goalStats?['total']     as int? ?? 0;
    final completed = goalStats?['completed'] as int? ?? 0;
    final hasGoals  = total > 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [dc, AppColors.blue2]),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(child: Text(
                teamName.isNotEmpty ? teamName[0].toUpperCase() : 'T',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
              )),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(teamName,
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
              Text(
                '${members.length} ${members.length == 1 ? 'member' : 'members'}'
                '${domain.isNotEmpty ? ' · $domain' : ''}',
                style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted),
              ),
            ])),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 20),
          ]),
          if (hasGoals) ...[
            const SizedBox(height: 10),
            _ProgressBar(completed: completed, total: total),
          ],
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Helper widgets
// ═══════════════════════════════════════════════════════════════════

class _InsightMetricCard extends StatelessWidget {
  final String label;
  final String value;
  const _InsightMetricCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.greenBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greenMid),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: GoogleFonts.dmSans(
                    fontSize: 10, color: AppColors.muted, fontWeight: FontWeight.w500)),
            const SizedBox(height: 3),
            Text(value,
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.text)),
          ]),
        ),
        const _MiniSparkline(),
      ]),
    );
  }
}

class _MiniSparkline extends StatelessWidget {
  const _MiniSparkline();

  @override
  Widget build(BuildContext context) {
    const heights = [6.0, 12.0, 8.0, 16.0, 10.0];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: heights.map((h) => Container(
        width: 3, height: h,
        margin: const EdgeInsets.only(left: 2),
        decoration: BoxDecoration(
          color: AppColors.green1.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(2),
        ),
      )).toList(),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int completed;
  final int total;
  const _ProgressBar({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Goals',
            style: GoogleFonts.dmSans(
                fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
        Text('$completed / $total',
            style: GoogleFonts.dmSans(
                fontSize: 11.5, color: AppColors.green2, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: pct,
          minHeight: 6,
          backgroundColor: AppColors.border,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.green1),
        ),
      ),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;
  final Color borderColor;
  final Color valueColor;
  final VoidCallback? onTap;
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.borderColor,
    required this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 10),
          Text(value,
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w800, fontSize: 30, color: valueColor)),
          const SizedBox(height: 2),
          Text(label,
              style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted)),
        ]),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const _SectionHeader({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w700, fontSize: 15.5, color: AppColors.text)),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(action!,
                  style: GoogleFonts.dmSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.green2)),
            ),
        ],
      ),
    );
  }
}

// ── Tab button (unchanged) ────────────────────────────────────────

=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
<<<<<<< HEAD
=======

>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  const _TabBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
<<<<<<< HEAD
          gradient: active
              ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2])
              : null,
          color: active ? null : AppColors.bg,
          border: Border.all(color: active ? Colors.transparent : AppColors.border),
          borderRadius: BorderRadius.circular(20),
          boxShadow: active
              ? [BoxShadow(
                  color: AppColors.green1.withValues(alpha: 0.27), blurRadius: 10)]
              : null,
        ),
        child: Text(label,
            style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: active ? Colors.white : AppColors.muted)),
=======
          gradient: active ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
          color: active ? null : AppColors.bg,
          border: Border.all(color: active ? Colors.transparent : AppColors.border),
          borderRadius: BorderRadius.circular(20),
          boxShadow: active ? [BoxShadow(color: AppColors.green1.withOpacity(0.27), blurRadius: 10)] : null,
        ),
        child: Text(label, style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13, color: active ? Colors.white : AppColors.muted)),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
      ),
    );
  }
}
<<<<<<< HEAD
=======

class _RequestsTab extends StatelessWidget {
  final _pending = [AppData.students[0], AppData.students[2]];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _pending.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (_, i) {
        final s = _pending[i];
        final dc = AppColors.domainColor(s.domain);
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 12, offset: const Offset(0, 2))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              AppAvatar(initials: s.initials, color: dc, size: 46),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                Text('${s.domain} · ${s.experience}', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.amberBg, border: Border.all(color: AppColors.amberBorder), borderRadius: BorderRadius.circular(20)),
                child: Text('Pending', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 11, color: AppColors.amber))),
            ]),
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8)),
              child: Text(s.project, style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted))),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: GradientButton(label: '✓ Accept', onTap: () {})),
              const SizedBox(width: 8),
              Expanded(child: GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(color: AppColors.redBg, border: Border.all(color: AppColors.redBorder), borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text('✕ Decline', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.red))),
                ),
              )),
            ]),
          ]),
        );
      },
    );
  }
}

class _MenteesTab extends StatelessWidget {
  final _mentees = [AppData.students[3]];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _mentees.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (_, i) {
        final s = _mentees[i];
        final dc = AppColors.domainColor(s.domain);
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.greenMid),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 12, offset: const Offset(0, 2))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              AppAvatar(initials: s.initials, color: dc, size: 48),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                const SizedBox(height: 2),
                Text(s.project, style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted)),
              ])),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 5, runSpacing: 5, children: s.skills.map((sk) => SkillChip(label: sk)).toList()),
            const SizedBox(height: 13),
            GradientButton(label: '💬 Open Chat', onTap: () {}, width: double.infinity),
          ]),
        );
      },
    );
  }
}
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
