import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'team_chat_screen.dart';
import 'goal_board_screen.dart';
import '../main.dart' show baseUrl;

class MentorTeamRequestsScreen extends StatefulWidget {
  const MentorTeamRequestsScreen({super.key});
  @override
  State<MentorTeamRequestsScreen> createState() => _MentorTeamRequestsScreenState();
}

class _MentorTeamRequestsScreenState extends State<MentorTeamRequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  List<dynamic> _pending  = [];
  List<dynamic> _accepted = [];
  bool _loading = true;
  String? _myId;
  String? _token;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    _myId  = prefs.getString('userId');
    _token = prefs.getString('token');
    return {'Authorization': 'Bearer ${prefs.getString('token') ?? ''}', 'Content-Type': 'application/json'};
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final h = await _headers();
      final res = await http.get(Uri.parse('$baseUrl/mentor-requests'), headers: h);
      if (mounted && res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _pending  = data['pending']  ?? [];
          _accepted = data['accepted'] ?? [];
          _loading  = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _respond(String teamId, String action) async {
    final h = await _headers();
    final res = await http.post(
      Uri.parse('$baseUrl/teams/$teamId/mentor-respond'),
      headers: h, body: jsonEncode({'action': action}),
    );
    if (mounted) {
      final b = jsonDecode(res.body);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res.statusCode == 200
            ? (action == 'accept' ? 'Accepted! You joined the team chat 🎉' : 'Request declined')
            : (b['message'] ?? 'Failed')),
        backgroundColor: res.statusCode == 200 && action == 'accept' ? AppColors.green2 : AppColors.red,
      ));
      if (res.statusCode == 200 && action == 'accept') _tabs.animateTo(1);
      _load();
    }
  }

  void _showRequestDetail(Map<String, dynamic> team) {
    final req     = team['mentorRequest'];
    final members = List<dynamic>.from(team['members'] ?? []);
    final docUrl  = req['projectDocUrl'];
    final hasDoc  = docUrl != null && docUrl.toString().isNotEmpty;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(children: [
            // Handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Expanded(child: Text('Team Request', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.text))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.amberBorder)),
                  child: Text('Pending', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.amber)),
                ),
              ]),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView(controller: ctrl, padding: const EdgeInsets.all(20), children: [

                // Team name + domain
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.greenMid),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Text('👥', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(team['name'] ?? '', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.greenMid)),
                        child: Text('${members.length}/${team['maxSize']} members', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green2)),
                      ),
                    ]),
                    if ((team['domain'] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(team['domain'], style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                    ],
                  ]),
                ),
                const SizedBox(height: 16),

                // Project details
                if ((req['projectTitle'] ?? '').isNotEmpty) ...[
                  _DetailLabel('Project'),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(req['projectTitle'] ?? '', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
                      if ((req['projectDescription'] ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(req['projectDescription'] ?? '', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted, height: 1.6)),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 14),
                ],

                // Document
                if (hasDoc) ...[
                  _DetailLabel('Project Document'),
                  GestureDetector(
                    onTap: () {
                      // In production use url_launcher to open the link
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Link: $docUrl', style: GoogleFonts.dmSans()),
                        action: SnackBarAction(label: 'Copy', onPressed: () {}),
                      ));
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.blueMid)),
                      child: Row(children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: AppColors.blueBg, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.description_outlined, color: AppColors.blue2, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(req['projectDocName'] ?? 'Project Document',
                              style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                          Text('Tap to view link', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.blue2)),
                        ])),
                        const Icon(Icons.open_in_new_rounded, color: AppColors.blue2, size: 18),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Message from leader
                if ((req['message'] ?? '').isNotEmpty) ...[
                  _DetailLabel('Message from Leader'),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.format_quote_rounded, color: AppColors.muted, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(req['message'], style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text, height: 1.6, fontStyle: FontStyle.italic))),
                    ]),
                  ),
                  const SizedBox(height: 14),
                ],

                // Team members
                _DetailLabel('Team Members'),
                Container(
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  child: Column(children: members.asMap().entries.map((e) {
                    final m = e.value;
                    final isLast = e.key == members.length - 1;
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(children: [
                        AppAvatar(
                          initials: '${(m['firstName'] ?? 'U')[0]}${(m['lastName'] ?? 'S')[0]}',
                          color: m['role'] == 'leader' ? AppColors.green1 : AppColors.blue2,
                          size: 38,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${m['firstName'] ?? ''} ${m['lastName'] ?? ''}',
                              style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                          Text(m['email'] ?? '', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                        ])),
                        if (m['role'] == 'leader') Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(5), border: Border.all(color: AppColors.greenMid)),
                          child: Text('Leader', style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.green2)),
                        ),
                      ]),
                    );
                  }).toList()),
                ),
                const SizedBox(height: 24),

                // Action buttons
                Row(children: [
                  Expanded(child: GestureDetector(
                    onTap: () { Navigator.pop(context); _respond(team['_id'], 'accept'); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.27), blurRadius: 12, offset: const Offset(0, 3))],
                      ),
                      child: Center(child: Text('✓ Accept & Join Chat',
                          style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white))),
                    ),
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: GestureDetector(
                    onTap: () { Navigator.pop(context); _respond(team['_id'], 'decline'); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(color: AppColors.redBg, border: Border.all(color: AppColors.redBorder), borderRadius: BorderRadius.circular(12)),
                      child: Center(child: Text('✕ Decline',
                          style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.red))),
                    ),
                  )),
                ]),
                const SizedBox(height: 16),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card, elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Team Requests', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.green2,
          unselectedLabelColor: AppColors.muted,
          indicatorColor: AppColors.green1,
          labelStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'Requests (${_pending.length})'),
            Tab(text: 'My Teams (${_accepted.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.green1))
          : TabBarView(controller: _tabs, children: [
              _buildPending(),
              _buildAccepted(),
            ]),
    );
  }

  Widget _buildPending() {
    if (_pending.isEmpty) return _empty('No pending requests', 'Student teams will appear here when they send you a request', '📬');
    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _pending.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final t   = _pending[i];
          final req = t['mentorRequest'];
          return GestureDetector(
            onTap: () => _showRequestDetail(t),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(10)),
                    child: const Center(child: Text('👥', style: TextStyle(fontSize: 20))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Team ${t['name']} has sent you a request',
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                    Text('${(t['members'] as List).length} members · ${t['domain'] ?? ''}',
                        style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.amberBorder)),
                    child: Text('New', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.amber)),
                  ),
                ]),
                if ((req['projectTitle'] ?? '').isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('PROJECT', style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 1.5)),
                      const SizedBox(height: 2),
                      Text(req['projectTitle'], style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text)),
                    ]),
                  ),
                ],
                const SizedBox(height: 12),
                Row(children: [
                  const Icon(Icons.touch_app_outlined, size: 13, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text('Tap to view full details', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                  const Spacer(),
                  if ((req['projectDocUrl'] ?? '').isNotEmpty) Row(children: [
                    const Icon(Icons.description_outlined, size: 13, color: AppColors.blue2),
                    const SizedBox(width: 3),
                    Text('Has document', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.blue2, fontWeight: FontWeight.w600)),
                  ]),
                ]),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAccepted() {
    if (_accepted.isEmpty) return _empty('No active teams', 'Teams you mentor will appear here after you accept their request', '🌟');
    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _accepted.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final t = _accepted[i];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.greenMid),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(10)),
                  child: const Center(child: Text('👥', style: TextStyle(fontSize: 20))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t['name'] ?? '', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
                  Text('${(t['members'] as List).length} members · ${t['domain'] ?? ''}',
                      style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                  if ((t['projectTitle'] ?? '').isNotEmpty)
                    Text(t['projectTitle'], style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.green2, fontWeight: FontWeight.w600)),
                ])),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => GoalBoardScreen(
                        teamId: t['_id'] as String,
                        myId: _myId ?? '',
                        canDelete: true,
                        canAdd: true,
                      ),
                    )),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.track_changes_rounded, color: Colors.white, size: 15),
                        const SizedBox(width: 5),
                        Text('Goal Board', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => TeamChatScreen(teamId: t['_id'], teamName: t['name'] ?? '', token: _token ?? ''),
                    )),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.greenMid),
                      ),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.green2, size: 15),
                        const SizedBox(width: 5),
                        Text('Group Chat', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.green2)),
                      ]),
                    ),
                  ),
                ),
              ]),
            ]),
          );
        },
      ),
    );
  }

  Widget _empty(String title, String sub, String emoji) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(emoji, style: const TextStyle(fontSize: 44)),
      const SizedBox(height: 12),
      Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text), textAlign: TextAlign.center),
      const SizedBox(height: 6),
      Text(sub, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted), textAlign: TextAlign.center),
    ]),
  ));
}

Widget _DetailLabel(String label) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
);