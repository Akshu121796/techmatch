import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../navigation/route_observer.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'create_team_screen.dart';
import 'team_detail_screen.dart';
import '../main.dart' show baseUrl;

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});
  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> with RouteAware {
  List<Map<String, dynamic>> _teams = [];
  List<Map<String, dynamic>> _invites = [];
  bool _loading = true;
  String? _userId;
  String? _token;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _fetchTeams();
    _fetchInvites();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _token  = prefs.getString('token');
    _userId = prefs.getString('userId');
    await Future.wait([_fetchTeams(), _fetchInvites()]);
  }

  Future<void> _fetchTeams() async {
    if (mounted) setState(() => _loading = true);
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/teams/mine'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          _teams = List<Map<String, dynamic>>.from(data is List ? data : []);
          _loading = false;
        });
      } else {
        if (mounted) setState(() { _teams = []; _loading = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _teams = []; _loading = false; });
    }
  }

  Future<void> _fetchInvites() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/invites'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() => _invites = List<Map<String, dynamic>>.from(data is List ? data : []));
      }
    } catch (_) {}
  }

  Future<void> _respondToInvite(String teamId, bool accept) async {
    try {
      final endpoint = accept ? 'accept' : 'decline';
      final res = await http.post(
        Uri.parse('$baseUrl/teams/$teamId/$endpoint'),
        headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
      );
      if (res.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(accept ? 'You joined the team!' : 'Invite declined'),
          backgroundColor: accept ? AppColors.green2 : AppColors.muted,
        ));
        await Future.wait([_fetchTeams(), _fetchInvites()]);
      } else if (mounted) {
        final body = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(body['message'] ?? 'Something went wrong'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (_) {}
  }

  void _openCreateTeam() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => CreateTeamScreen(token: _token!)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.green1));

    final canCreate = _teams.length < 5;

    if (_teams.isEmpty && _invites.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('👥', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text("You're not in a team yet",
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
        const SizedBox(height: 6),
        Text('Create a team and invite your teammates',
            style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
        const SizedBox(height: 20),
        GradientButton(label: '+ Create a Team', onTap: _openCreateTeam),
      ]));
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: _openCreateTeam,
              backgroundColor: AppColors.green1,
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text('New Team',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.green1,
        onRefresh: () => Future.wait([_fetchTeams(), _fetchInvites()]),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            // Header
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('My Teams', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.text)),
                Text('${_teams.length}/5 teams joined',
                    style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
              ])),
            ]),
            const SizedBox(height: 16),

            // Pending invites section
            if (_invites.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('Pending Invites (${_invites.length})',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
              ),
              ..._invites.map((invite) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.greenMid, width: 1.5),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.greenMid),
                      ),
                      child: const Center(child: Text('📩', style: TextStyle(fontSize: 18))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(invite['name'] ?? invite['teamName'] ?? 'Team Invite',
                          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
                      if ((invite['domain'] ?? '').toString().isNotEmpty)
                        Text(invite['domain'].toString(),
                            style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.greenBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.greenMid),
                      ),
                      child: Text('Invited', style: GoogleFonts.dmSans(
                          fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green2)),
                    ),
                  ]),
                  if ((invite['description'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(invite['description'].toString(),
                        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _respondToInvite(invite['_id'].toString(), false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Center(child: Text('Decline',
                              style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.muted))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _respondToInvite(invite['_id'].toString(), true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(child: Text('Join Team',
                              style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white))),
                        ),
                      ),
                    ),
                  ]),
                ]),
              )),
              const SizedBox(height: 8),
            ],

            ..._teams.map((team) => _TeamCard(
              team: team,
              myId: _userId ?? '',
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => TeamDetailScreen(team: team, myId: _userId ?? ''),
              )),
            )),

            if (!canCreate) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.amberBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.amberBorder),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.amber, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text('You\'ve reached the 5-team limit.',
                      style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.amber, fontWeight: FontWeight.w600))),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  final Map<String, dynamic> team;
  final String myId;
  final VoidCallback onTap;
  const _TeamCard({required this.team, required this.myId, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final members   = List<dynamic>.from(team['members'] ?? []);
    final maxSize   = (team['maxSize'] as num?)?.toInt() ?? 5;
    final isLeader  = team['leaderId']?.toString() == myId;
    final mentor    = team['mentor'] as Map?;
    final mStatus   = (team['mentorRequest'] as Map?)?['status'] ?? 'none';

    String mentorLabel;
    Color  mentorColor;
    if (mentor != null) {
      mentorLabel = '🎓 ${mentor['firstName']} ${mentor['lastName']}';
      mentorColor = AppColors.green2;
    } else if (mStatus == 'pending') {
      mentorLabel = '⏳ Request pending';
      mentorColor = AppColors.amber;
    } else {
      mentorLabel = 'No mentor yet';
      mentorColor = AppColors.muted;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.greenMid),
              ),
              child: const Center(child: Text('👥', style: TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(team['name'] ?? '',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
              if ((team['domain'] ?? '').isNotEmpty)
                Text(team['domain'], style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
            ])),
            if (isLeader)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.greenBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.greenMid),
                ),
                child: Text('Leader', style: GoogleFonts.dmSans(
                    fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green2)),
              ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.people_outline_rounded, size: 14, color: AppColors.muted),
            const SizedBox(width: 4),
            Text('${members.length}/$maxSize members',
                style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
            const SizedBox(width: 16),
            Text(mentorLabel, style: GoogleFonts.dmSans(fontSize: 12, color: mentorColor, fontWeight: FontWeight.w600)),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.muted),
          ]),
        ]),
      ),
    );
  }
}
