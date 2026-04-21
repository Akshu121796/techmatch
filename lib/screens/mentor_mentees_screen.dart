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

class MentorMenteesScreen extends StatefulWidget {
  const MentorMenteesScreen({super.key});

  @override
  State<MentorMenteesScreen> createState() => _MentorMenteesScreenState();
}

class _MentorMenteesScreenState extends State<MentorMenteesScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _teams   = [];
  List<Map<String, dynamic>> _mentees = [];
  String? _token;
  String? _myId;
  String? _error;
  bool _showTeams = false; // false = Mentees view, true = Teams view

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
        http.get(Uri.parse('$baseUrl/mentor-requests/mentees'),
            headers: {'Authorization': 'Bearer $_token'}),
      ]);
      if (!mounted) return;
      setState(() {
        if (results[0].statusCode == 200) {
          _teams = List<Map<String, dynamic>>.from(jsonDecode(results[0].body) as List);
        }
        if (results[1].statusCode == 200) {
          _mentees = List<Map<String, dynamic>>.from(jsonDecode(results[1].body) as List);
        }
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() { _loading = false; _error = 'Network error'; });
    }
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

    return Column(children: [
      // ── Toggle ──────────────────────────────────────────────────
      Container(
        color: AppColors.card,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(children: [
                _ToggleBtn(
                  label: '🎓 Mentees',
                  count: _mentees.length,
                  active: !_showTeams,
                  onTap: () => setState(() => _showTeams = false),
                ),
                _ToggleBtn(
                  label: '👥 Teams',
                  count: _teams.length,
                  active: _showTeams,
                  onTap: () => setState(() => _showTeams = true),
                ),
              ]),
            ),
          ),
        ]),
      ),
      const Divider(height: 1, color: AppColors.border),
      // ── Content ─────────────────────────────────────────────────
      Expanded(
        child: RefreshIndicator(
          color: AppColors.green1,
          onRefresh: _load,
          child: _showTeams ? _buildTeams() : _buildMentees(),
        ),
      ),
    ]);
  }

  // ── Teams list ────────────────────────────────────────────────────

  Widget _buildTeams() {
    if (_teams.isEmpty) {
      return ListView(children: [
        const SizedBox(height: 80),
        Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🤝', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 14),
          Text('No teams yet',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
          const SizedBox(height: 6),
          Text('Accept a team request to start mentoring.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
        ])),
      ]);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: _teams.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => _MenteeTeamCard(
        team: _teams[i],
        token: _token ?? '',
        myId: _myId ?? '',
      ),
    );
  }

  // ── Mentees list (accepted individual mentor requests) ───────────

  Widget _buildMentees() {
    if (_mentees.isEmpty) {
      return ListView(children: [
        const SizedBox(height: 80),
        Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🎓', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 14),
          Text('No mentees yet',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
          const SizedBox(height: 6),
          Text('Accept individual mentorship requests\nto see your mentees here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
        ])),
      ]);
    }

    const avatarColors = [
      AppColors.green1, AppColors.blue2,
      Color(0xFFF59E0B), Color(0xFF7C3AED),
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: _mentees.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final entry  = _mentees[i];
        final s      = entry['studentId'] as Map<String, dynamic>? ?? {};
        final fn     = s['firstName'] as String? ?? '';
        final ln     = s['lastName']  as String? ?? '';
        final skills = List<String>.from(s['skills'] as List? ?? []);
        final branch = s['branch'] as String? ?? '';
        final year   = s['year']   as String? ?? '';
        final bio    = s['bio']    as String? ?? '';
        final color  = avatarColors[i % avatarColors.length];

        String? acceptedLabel;
        final raw = entry['acceptedAt'] as String?;
        if (raw != null) {
          final dt = DateTime.tryParse(raw)?.toLocal();
          if (dt != null) acceptedLabel = 'Since ${dt.day}/${dt.month}/${dt.year}';
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: [BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppAvatar(
              initials: '${fn.isNotEmpty ? fn[0] : '?'}${ln.isNotEmpty ? ln[0] : ''}',
              color: color,
              size: 46,
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text('$fn $ln'.trim(),
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
                ),
                if (acceptedLabel != null)
                  Text(acceptedLabel,
                      style: GoogleFonts.dmSans(fontSize: 10.5, color: AppColors.muted)),
              ]),
              if (branch.isNotEmpty || year.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  [if (branch.isNotEmpty) branch, if (year.isNotEmpty) 'Year $year'].join(' · '),
                  style: GoogleFonts.dmSans(fontSize: 11.5, color: AppColors.muted),
                ),
              ],
              if (bio.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                        fontSize: 12.5, color: AppColors.muted, height: 1.4)),
              ],
              if (skills.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: skills.take(4).map((s) => SkillChip(label: s)).toList(),
                ),
              ],
            ])),
          ]),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Toggle button
// ─────────────────────────────────────────────────────────────────────────────

class _ToggleBtn extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;
  const _ToggleBtn({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2])
                : null,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label,
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: active ? Colors.white : AppColors.muted)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: active
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppColors.border,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('$count',
                  style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : AppColors.muted)),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Team card (Teams view)
// ─────────────────────────────────────────────────────────────────────────────

class _MenteeTeamCard extends StatelessWidget {
  final Map<String, dynamic> team;
  final String token;
  final String myId;
  const _MenteeTeamCard({required this.team, required this.token, required this.myId});

  static const _avatarColors = [
    AppColors.green1, AppColors.blue2,
    Color(0xFFF59E0B), Color(0xFF7C3AED),
  ];

  void _showInfoSheet(BuildContext context) {
    final teamName    = team['name']        as String? ?? 'Team';
    final domain      = team['domain']      as String? ?? '';
    final description = team['description'] as String? ?? '';
    final createdAt   = team['createdAt']   as String?;
    final members     = (team['members'] as List? ?? []).cast<Map<String, dynamic>>();
    final dc          = AppColors.domainColor(domain);

    String? createdLabel;
    if (createdAt != null) {
      final dt = DateTime.tryParse(createdAt)?.toLocal();
      if (dt != null) createdLabel = '${dt.day}/${dt.month}/${dt.year}';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.85,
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
                  Row(children: [
                    Container(
                      width: 48, height: 48,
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
                      if (createdLabel != null)
                        Text('Created $createdLabel',
                            style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                    ])),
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
                  const SizedBox(height: 20),
                  Row(children: [
                    Text('Mentees',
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
                    final m      = e.value;
                    final fn     = m['firstName'] as String? ?? '';
                    final ln     = m['lastName']  as String? ?? '';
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
                          color: color, size: 36,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('$fn $ln'.trim(),
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.text)),
                          if (skills.isNotEmpty)
                            Text(skills.take(3).join(' · '),
                                style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
                        ])),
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
        GestureDetector(
          onTap: () => _showInfoSheet(context),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [dc, AppColors.blue2]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(
                teamName.isNotEmpty ? teamName[0].toUpperCase() : 'T',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              )),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(teamName,
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
              Text(
                '${members.length} ${members.length == 1 ? 'mentee' : 'mentees'}'
                '${domain.isNotEmpty ? ' · $domain' : ''}',
                style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted),
              ),
            ])),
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
        Row(children: [
          ...members.take(5).toList().asMap().entries.map((e) {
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
          if (members.length > 5)
            Container(
              width: 32, height: 32,
              decoration: const BoxDecoration(color: AppColors.border, shape: BoxShape.circle),
              child: Center(child: Text('+${members.length - 5}',
                  style: GoogleFonts.dmSans(
                      fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.muted))),
            ),
        ]),
        const SizedBox(height: 16),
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
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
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
