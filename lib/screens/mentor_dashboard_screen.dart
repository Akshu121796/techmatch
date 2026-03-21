import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'swipe_screen.dart';
import 'chats_screen.dart';

class MentorDashboardScreen extends StatefulWidget {
  final Function(ChatMatch)? onOpenChat;
  const MentorDashboardScreen({super.key, this.onOpenChat});

  @override
  State<MentorDashboardScreen> createState() => _MentorDashboardScreenState();
}

class _MentorDashboardScreenState extends State<MentorDashboardScreen> {
  int _tab = 0;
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
      Container(
        color: AppColors.card,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _TabBtn(label: '🔍 Discover', active: _tab == 0, onTap: () => setState(() => _tab = 0)),
            const SizedBox(width: 8),
            _TabBtn(label: '📬 Requests', active: _tab == 1, onTap: () => setState(() => _tab = 1)),
            const SizedBox(width: 8),
            _TabBtn(label: '👥 Mentees', active: _tab == 2, onTap: () => setState(() => _tab = 2)),
            const SizedBox(width: 8),
            _TabBtn(label: '💬 Chat', active: _tab == 3, onTap: () => setState(() => _tab = 3)),
          ]),
        ),
      ),
      const Divider(height: 1, color: AppColors.border),
      Expanded(child: _buildContent()),
    ]);
  }

  Widget _buildContent() {
    switch (_tab) {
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
    }
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: active ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
          color: active ? null : AppColors.bg,
          border: Border.all(color: active ? Colors.transparent : AppColors.border),
          borderRadius: BorderRadius.circular(20),
          boxShadow: active ? [BoxShadow(color: AppColors.green1.withOpacity(0.27), blurRadius: 10)] : null,
        ),
        child: Text(label, style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13, color: active ? Colors.white : AppColors.muted)),
      ),
    );
  }
}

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
