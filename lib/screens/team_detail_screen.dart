// ═══════════════════════════════════════════════════
// FILE: lib/screens/team_detail_screen.dart
// ═══════════════════════════════════════════════════
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'package:flutter/services.dart';
import 'team_chat_screen.dart';
import 'send_mentor_request_screen.dart';
import 'goal_board_screen.dart';
import '../main.dart' show baseUrl;

class TeamDetailScreen extends StatefulWidget {
  final Map<String, dynamic> team;
  final String myId;
  const TeamDetailScreen({super.key, required this.team, required this.myId});
  @override
  State<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
  late Map<String, dynamic> _team;
  bool _loading = false;
  String _token = '';
  final _searchCtrl = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _searching = false;
  List<dynamic> _mentors = [];
  List<Map<String, dynamic>> _sessions = [];
  bool _loadingSessions = false;

  @override
  void initState() {
    super.initState();
    _team = widget.team;
    _loadToken();
    _refreshTeam();
    if (_isLeader) _loadMentors();
    _fetchSessions();
  }

  bool get _isLeader {
    final leaderId = _team['leaderId'];
    if (leaderId is Map) return leaderId['_id']?.toString() == widget.myId;
    return leaderId?.toString() == widget.myId;
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _token = prefs.getString('token') ?? '');
  }

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    return {'Authorization': 'Bearer ${prefs.getString('token') ?? ''}', 'Content-Type': 'application/json'};
  }

  Future<void> _refreshTeam() async {
    try {
      final h = await _headers();
      final res = await http.get(Uri.parse('$baseUrl/teams/${_team['_id']}'), headers: h);
      if (res.statusCode == 200 && mounted) {
        setState(() => _team = jsonDecode(res.body));
        if (_isLeader && _mentors.isEmpty) _loadMentors();
      }
    } catch (_) {}
  }

  Future<void> _loadMentors() async {
    try {
      final h = await _headers();
      final res = await http.get(Uri.parse('$baseUrl/mentors'), headers: h);
      if (res.statusCode == 200 && mounted) setState(() => _mentors = jsonDecode(res.body));
    } catch (_) {}
  }

  Future<void> _fetchSessions() async {
    setState(() => _loadingSessions = true);
    try {
      final h = await _headers();
      final res = await http.get(Uri.parse('$baseUrl/sessions/team/${_team['_id']}'), headers: h);
      if (res.statusCode == 200 && mounted) {
        setState(() => _sessions = List<Map<String, dynamic>>.from(jsonDecode(res.body) as List));
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingSessions = false);
  }

  bool get _isTeamMentor {
    final mentor = _team['mentor'] as Map<String, dynamic>?;
    return mentor != null && mentor['userId']?.toString() == widget.myId;
  }

  void _openLogSessionSheet() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    if (!mounted) return;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TeamSessionSheet(token: token, teamId: _team['_id'] as String),
    );
    if (ok == true) _fetchSessions();
  }

  Future<void> _deleteSession(String sessionId) async {
    try {
      final h = await _headers();
      await http.delete(Uri.parse('$baseUrl/sessions/$sessionId'), headers: h);
      _fetchSessions();
    } catch (_) {}
  }

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) { setState(() => _searchResults = []); return; }
    setState(() => _searching = true);
    try {
      final h = await _headers();
      final res = await http.get(Uri.parse('$baseUrl/users/search?email=${Uri.encodeComponent(query)}'), headers: h);
      if (mounted) setState(() { _searchResults = res.statusCode == 200 ? jsonDecode(res.body) : []; _searching = false; });
    } catch (_) { if (mounted) setState(() => _searching = false); }
  }

  Future<void> _inviteMember(String userId) async {
    setState(() => _loading = true);
    try {
      final h = await _headers();
      final res = await http.post(
        Uri.parse('$baseUrl/teams/${_team['_id']}/invite'),
        headers: h, body: jsonEncode({'userId': userId}),
      );
      final b = jsonDecode(res.body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res.statusCode == 200 ? 'Invite sent ✓' : (b['message'] ?? 'Failed')),
        backgroundColor: res.statusCode == 200 ? AppColors.green2 : AppColors.red,
      ));
      if (res.statusCode == 200) { _searchCtrl.clear(); setState(() => _searchResults = []); _refreshTeam(); }
    } catch (_) {} finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _deleteTeam() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Team', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.text)),
        content: Text(
          'Are you sure you want to delete "${_team['name']}"? This cannot be undone and all chat history will be lost.',
          style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.dmSans(color: AppColors.muted, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: GoogleFonts.dmSans(color: AppColors.red, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _loading = true);
    try {
      final h = await _headers();
      final res = await http.delete(Uri.parse('$baseUrl/teams/${_team['_id']}'), headers: h);
      if (!mounted) return;
      if (res.statusCode == 200) {
        Navigator.pop(context, 'deleted');
      } else {
        final b = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(b['message'] ?? 'Failed to delete team'),
          backgroundColor: AppColors.red,
        ));
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _removeMember(String userId) async {
    final h = await _headers();
    await http.delete(Uri.parse('$baseUrl/teams/${_team['_id']}/members/$userId'), headers: h);
    _refreshTeam();
  }

  Future<void> _sendMentorRequest(String mentorId) async {
    setState(() => _loading = true);
    try {
      final h = await _headers();
      final res = await http.post(
        Uri.parse('$baseUrl/teams/${_team['_id']}/mentor-request'),
        headers: h, body: jsonEncode({'mentorId': mentorId}),
      );
      final b = jsonDecode(res.body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res.statusCode == 200 ? 'Mentor request sent ✓' : (b['message'] ?? 'Failed')),
        backgroundColor: res.statusCode == 200 ? AppColors.green2 : AppColors.red,
      ));
      if (res.statusCode == 200) _refreshTeam();
    } catch (_) {} finally { if (mounted) setState(() => _loading = false); }
  }

  void _showMentorPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Text('Select a Mentor', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
          const SizedBox(height: 16),
          ..._mentors.map((m) => ListTile(
            leading: AppAvatar(initials: '${m['firstName'][0]}${m['lastName'][0]}', color: AppColors.blue2, size: 40),
            title: Text('${m['firstName']} ${m['lastName']}', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: AppColors.text)),
            subtitle: Text(m['designation'] ?? m['role'] ?? '', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
            onTap: () { Navigator.pop(context); _sendMentorRequest(m['_id']); },
          )),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final members      = List<dynamic>.from(_team['members'] ?? []);
    final pendingInvites = List<dynamic>.from(_team['pendingInvites'] ?? []);
    final hasMentor    = _team['mentor'] != null;
    final mentorReq    = _team['mentorRequest'];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card, elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Text(_team['name'] ?? '', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
        actions: [
          IconButton(
            icon: const Icon(Icons.track_changes_rounded, color: AppColors.blue2),
            tooltip: 'Goal Board',
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => GoalBoardScreen(
                teamId:    _team['_id'] as String,
                myId:      widget.myId,
                canDelete: _isLeader || _isTeamMentor,
                canAdd:    false,
              ),
            )),
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.green2),
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => TeamChatScreen(teamId: _team['_id'], teamName: _team['name'] ?? '', token: _token),
            )),
          ),
          if (_isLeader)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
              tooltip: 'Delete Team',
              onPressed: _loading ? null : _deleteTeam,
            ),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2])))),
      ),
      body: RefreshIndicator(
        color: AppColors.green1,
        onRefresh: _refreshTeam,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          // Team info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
              borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.greenMid),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(_team['name'] ?? '', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.greenMid)),
                  child: Text('${members.length}/${_team['maxSize']} members',
                      style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.green2)),
                ),
              ]),
              if ((_team['description'] ?? '').isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(_team['description'], style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
              ],
              if ((_team['domain'] ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.white.withOpacity(0.7), borderRadius: BorderRadius.circular(6)),
                  child: Text(_team['domain'], style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.green2)),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 20),

          // Members
          _sectionTitle('Members (${members.length})'),
          ...members.map((m) {
            final isThisLeader = m['role'] == 'leader';
            final isMe = m['userId'] == widget.myId;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                AppAvatar(initials: '${(m['firstName'] ?? 'U')[0]}${(m['lastName'] ?? 'S')[0]}', color: isThisLeader ? AppColors.green1 : AppColors.blue2, size: 40),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${m['firstName'] ?? ''} ${m['lastName'] ?? ''}${isMe ? ' (You)' : ''}',
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
                  Text(m['email'] ?? '', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                ])),
                if (isThisLeader) Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.greenMid)),
                  child: Text('Leader', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green2)),
                ),
                if (_isLeader && !isThisLeader && !isMe) IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded, color: AppColors.red, size: 20),
                  onPressed: () => _removeMember(m['userId']),
                ),
              ]),
            );
          }),

          // Pending invites (leader only)
          if (_isLeader && pendingInvites.isNotEmpty) ...[
            const SizedBox(height: 8),
            _sectionTitle('Pending Invites (${pendingInvites.length})'),
            ...pendingInvites.map((i) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.amberBorder)),
              child: Row(children: [
                AppAvatar(initials: '${(i['firstName'] ?? 'U')[0]}${(i['lastName'] ?? 'S')[0]}', color: AppColors.amber, size: 38),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${i['firstName'] ?? ''} ${i['lastName'] ?? ''}', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                  Text(i['email'] ?? '', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.amberBorder)),
                  child: Text('Pending', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.amber)),
                ),
              ]),
            )),
          ],

          // Invite member (leader only)
          if (_isLeader && members.length < (_team['maxSize'] as int)) ...[
            const SizedBox(height: 16),
            _sectionTitle('Invite a Member'),
            TextField(
              controller: _searchCtrl,
              onChanged: _searchUsers,
              style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
              decoration: InputDecoration(
                hintText: 'Search by email…',
                hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 18),
                suffixIcon: _searching ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.green1))) : null,
                filled: true, fillColor: AppColors.card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            if (_searchResults.isNotEmpty) Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(color: AppColors.card, border: Border.all(color: AppColors.green1, width: 1.5), borderRadius: BorderRadius.circular(10)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Column(children: _searchResults.asMap().entries.map((e) {
                  final u = e.value;
                  return GestureDetector(
                    onTap: () => _inviteMember(u['_id']),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(border: e.key != 0 ? const Border(top: BorderSide(color: AppColors.border)) : null),
                      child: Row(children: [
                        AppAvatar(initials: '${(u['firstName'] ?? 'U')[0]}${(u['lastName'] ?? 'S')[0]}', color: AppColors.blue2, size: 36),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${u['firstName'] ?? ''} ${u['lastName'] ?? ''}', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                          Text(u['email'] ?? '', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                        ])),
                        const Icon(Icons.add_circle_outline_rounded, color: AppColors.green1, size: 20),
                      ]),
                    ),
                  );
                }).toList()),
              ),
            ),
          ],

          // Mentor section
          const SizedBox(height: 20),
          _sectionTitle('Mentor'),
          if (hasMentor) Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.greenMid)),
            child: Row(children: [
              AppAvatar(initials: '${(_team['mentor']['firstName'] ?? 'M')[0]}${(_team['mentor']['lastName'] ?? 'T')[0]}', color: AppColors.green1, size: 44),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${_team['mentor']['firstName'] ?? ''} ${_team['mentor']['lastName'] ?? ''}',
                    style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
                Text('Team Mentor', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.green2, fontWeight: FontWeight.w600)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.greenMid)),
                child: Text('Active', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green2)),
              ),
            ]),
          )
          else if (mentorReq != null && mentorReq['status'] == 'pending' && mentorReq['mentorId'] != null) Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.amberBorder)),
            child: Row(children: [
              const Icon(Icons.hourglass_empty_rounded, color: AppColors.amber),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Request sent to ${mentorReq['mentorName'] ?? 'mentor'}', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.text)),
                Text('Waiting for response…', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                if (_cooldownLabel(mentorReq) != null) ...[
                  const SizedBox(height: 3),
                  Text('Can resend in ${_cooldownLabel(mentorReq)}', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                ],
              ])),
            ]),
          )
          else if (_isLeader) GestureDetector(
            onTap: () async {
              final sent = await Navigator.push<bool>(context, MaterialPageRoute(
                builder: (_) => SendMentorRequestScreen(team: _team),
              ));
              if (sent == true) _refreshTeam();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.27), blurRadius: 12, offset: const Offset(0, 3))],
              ),
              child: Center(child: Text('🎓  Send Mentor Request', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white))),
            ),
          )
          else Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: Center(child: Text('No mentor assigned yet', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted))),
          ),

          // Sessions section
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: _sectionTitle('Sessions (${_sessions.length})')),
            if (_isTeamMentor)
              GestureDetector(
                onTap: _openLogSessionSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('+ Log', style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ),
          ]),
          if (_loadingSessions)
            const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: AppColors.green1, strokeWidth: 2)))
          else if (_sessions.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Center(child: Text(
                _isTeamMentor ? 'No sessions yet. Tap + Log to add one.' : 'No sessions logged yet.',
                style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
              )),
            )
          else
            ..._sessions.map((s) {
              final mentor  = s['mentorId'] as Map<String, dynamic>? ?? {};
              final mName   = '${mentor['firstName'] ?? ''} ${mentor['lastName'] ?? ''}'.trim();
              final topics  = List<String>.from(s['topics'] as List? ?? []);
              final notes   = s['notes'] as String? ?? '';
              final mins    = s['duration'] as int? ?? 0;
              final durStr  = mins < 60 ? '${mins}m' : '${mins ~/ 60}h${mins % 60 > 0 ? ' ${mins % 60}m' : ''}';
              String dateStr = '';
              try {
                final d = DateTime.parse(s['date'] as String).toLocal();
                const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
                dateStr = '${mo[d.month - 1]} ${d.day}, ${d.year}';
              } catch (_) {}
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(mName.isNotEmpty ? mName : 'Mentor',
                          style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                      Text('$dateStr · $durStr', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                    ])),
                    if (_isTeamMentor)
                      GestureDetector(
                        onTap: () => _deleteSession(s['_id'] as String),
                        child: const Icon(Icons.delete_outline, size: 17, color: AppColors.muted),
                      ),
                  ]),
                  if (topics.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(spacing: 5, runSpacing: 4, children: topics.map((t) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.greenMid)),
                      child: Text(t, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.green2, fontWeight: FontWeight.w600)),
                    )).toList()),
                  ],
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(notes, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                  ],
                ]),
              );
            }),

          const SizedBox(height: 24),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => GoalBoardScreen(
                    teamId:    _team['_id'] as String,
                    myId:      widget.myId,
                    canDelete: _isLeader || _isTeamMentor,
                    canAdd:    false,
                  ),
                )),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.25), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.track_changes_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text('Goal Board', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white)),
                  ])),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => TeamChatScreen(teamId: _team['_id'], teamName: _team['name'] ?? '', token: _token),
                )),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.card, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.greenMid),
                  ),
                  child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.green2, size: 18),
                    const SizedBox(width: 8),
                    Text('Group Chat', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.green2)),
                  ])),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  String? _cooldownLabel(Map<String, dynamic> req) {
    final sentAt = req['sentAt'];
    if (sentAt == null) return null;
    try {
      final sent = DateTime.parse(sentAt.toString());
      final remaining = sent.add(const Duration(days: 2)).difference(DateTime.now());
      if (remaining.isNegative) return null;
      if (remaining.inHours >= 24) return '${remaining.inDays}d ${remaining.inHours % 24}h';
      if (remaining.inHours > 0) return '${remaining.inHours}h ${remaining.inMinutes % 60}m';
      return '${remaining.inMinutes}m';
    } catch (_) {
      return null;
    }
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(t, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
  );
}

// ── Log team session bottom sheet ────────────────────────────────────────────

class _TeamSessionSheet extends StatefulWidget {
  final String token;
  final String teamId;
  const _TeamSessionSheet({required this.token, required this.teamId});

  @override
  State<_TeamSessionSheet> createState() => _TeamSessionSheetState();
}

class _TeamSessionSheetState extends State<_TeamSessionSheet> {
  bool _submitting = false;
  DateTime _date = DateTime.now();
  int _duration = 60;
  final List<String> _topics = [];
  final _topicCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _durCtrl   = TextEditingController(text: '60');

  @override
  void dispose() {
    _topicCtrl.dispose();
    _notesCtrl.dispose();
    _durCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.green1)),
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

  Future<void> _submit() async {
    final dur = int.tryParse(_durCtrl.text.trim()) ?? 0;
    if (dur <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Enter a valid duration'), backgroundColor: AppColors.red));
      return;
    }
    setState(() => _submitting = true);
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/sessions/team'),
        headers: {'Authorization': 'Bearer ${widget.token}', 'Content-Type': 'application/json'},
        body: jsonEncode({
          'teamId': widget.teamId,
          'date': _date.toIso8601String(),
          'duration': dur,
          'topics': _topics,
          'notes': _notesCtrl.text.trim(),
        }),
      );
      if (res.statusCode == 201 && mounted) {
        Navigator.pop(context, true);
      } else if (mounted) {
        String msg = 'Failed to save';
        try { msg = (jsonDecode(res.body) as Map)['message'] as String? ?? msg; } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.red));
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
          Text('Log Team Session', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.text)),
          const SizedBox(height: 18),

          // Date
          _lbl('Date'),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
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

          // Duration
          _lbl('Duration (minutes)'),
          const SizedBox(height: 6),
          Row(children: [
            for (final p in [30, 60, 90, 120]) ...[
              GestureDetector(
                onTap: () => setState(() { _duration = p; _durCtrl.text = '$p'; }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: _duration == p ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
                    color: _duration == p ? null : AppColors.bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _duration == p ? Colors.transparent : AppColors.border),
                  ),
                  child: Text('${p}m', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600,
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

          // Topics
          _lbl('Topics Covered'),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: TextField(
              controller: _topicCtrl,
              onSubmitted: (_) => _addTopic(),
              style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
              decoration: InputDecoration(
                hintText: 'e.g. System Design, Flutter…',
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
                  borderRadius: BorderRadius.circular(10),
                ),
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
                decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.greenMid)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(t, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.green2, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  const Icon(Icons.close, size: 12, color: AppColors.green2),
                ]),
              ),
            )).toList()),
          ],
          const SizedBox(height: 16),

          // Notes
          _lbl('Notes (optional)'),
          const SizedBox(height: 6),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
            decoration: InputDecoration(
              hintText: 'What was covered? Next steps?',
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
            onTap: _submitting ? null : () { _submit(); },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: _submitting ? null : const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                color: _submitting ? AppColors.border : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(
                _submitting ? 'Saving…' : '✓ Save Session',
                style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
              )),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _lbl(String text) => Text(text,
      style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.muted));
}