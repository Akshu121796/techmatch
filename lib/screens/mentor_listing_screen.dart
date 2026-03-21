import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class MentorListingScreen extends StatefulWidget {
  const MentorListingScreen({super.key});

  @override
  State<MentorListingScreen> createState() => _MentorListingScreenState();
}

class _MentorListingScreenState extends State<MentorListingScreen> {
  String _filter = 'All';
  final Set<int> _requested = {};

  List<Mentor> get _list =>
      _filter == 'All' ? AppData.mentors : AppData.mentors.where((m) => m.domain == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: FilterBar(active: _filter, onChanged: (f) => setState(() => _filter = f)),
        ),
        Expanded(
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
        ),
      ],
    );
  }
}

class _MentorCard extends StatelessWidget {
  final Mentor mentor;
  final bool isRequested;
  final VoidCallback onRequest;

  const _MentorCard({required this.mentor, required this.isRequested, required this.onRequest});

  @override
  Widget build(BuildContext context) {
    final dc = AppColors.domainColor(mentor.domain);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
            ]),
          ),
        ],
      ),
    );
  }
}
