import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class AppAvatar extends StatelessWidget {
  final String initials;
  final Color color;
  final double size;
  const AppAvatar({super.key, required this.initials, required this.color, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.87), color.withOpacity(0.53)],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w700,
            fontSize: size * 0.33,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class DomainPill extends StatelessWidget {
  final String label;
  final Color color;
  const DomainPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        border: Border.all(color: color.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontWeight: FontWeight.w600,
          fontSize: 11,
          color: color,
        ),
      ),
    );
  }
}

class SkillChip extends StatelessWidget {
  final String label;
  const SkillChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted),
      ),
    );
  }
}

class FilterBar extends StatelessWidget {
  final String active;
  final ValueChanged<String> onChanged;
  const FilterBar({super.key, required this.active, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'AI/ML', 'Web Dev', 'Data Science'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isActive = active == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: isActive
                      ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2])
                      : null,
                  color: isActive ? null : AppColors.bg,
                  border: Border.all(
                    color: isActive ? Colors.transparent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isActive
                      ? [BoxShadow(color: AppColors.green1.withOpacity(0.27), blurRadius: 10, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Text(
                  f,
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: isActive ? Colors.white : AppColors.muted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final double? width;
  const GradientButton({super.key, required this.label, required this.onTap, this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.27), blurRadius: 14, offset: const Offset(0, 3))],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const SectionHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.text)),
          const SizedBox(height: 2),
          Text(subtitle, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// UserProfileCard – shown after signup and on user tile tap in admin
// ─────────────────────────────────────────────
class UserProfileCard extends StatelessWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final List<String> skills;
  final String bio;
  final String designation;
  final String company;
  final String branch;
  final String year;
  final String github;
  final String linkedin;
  /// Whether to show the "Account Created!" success badge.
  final bool showSuccessBadge;
  /// Label for the dismiss button.
  final String dismissLabel;

  const UserProfileCard({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.skills = const [],
    this.bio = '',
    this.designation = '',
    this.company = '',
    this.branch = '',
    this.year = '',
    this.github = '',
    this.linkedin = '',
    this.showSuccessBadge = false,
    this.dismissLabel = 'Close',
  });

  Color get _roleColor {
    switch (role) {
      case 'mentor':  return AppColors.blue2;
      case 'admin':   return const Color(0xFF6366F1);
      default:        return AppColors.green1;
    }
  }

  String get _roleLabel {
    switch (role) {
      case 'mentor':  return '🌟 Mentor';
      case 'admin':   return '🛡️ Admin';
      default:        return '🤝 Participant';
    }
  }

  String get _initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U';
    final l = lastName.isNotEmpty  ? lastName[0].toUpperCase()  : 'S';
    return '$f$l';
  }

  @override
  Widget build(BuildContext context) {
    final fullName = '${firstName.trim()} ${lastName.trim()}'.trim();
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _roleColor.withOpacity(0.18),
              blurRadius: 40,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Gradient header ──
            Container(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_roleColor.withOpacity(0.15), AppColors.card],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  if (showSuccessBadge)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.green1.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.green1.withOpacity(0.3)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.green1, size: 14),
                        const SizedBox(width: 6),
                        Text('Account Created!',
                            style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.green2)),
                      ]),
                    ),
                  if (showSuccessBadge) const SizedBox(height: 18),
                  // Avatar
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_roleColor, _roleColor.withOpacity(0.6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: _roleColor.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
                    ),
                    child: Center(
                      child: Text(_initials,
                          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 26, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(fullName.isNotEmpty ? fullName : 'User',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.text),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _roleColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _roleColor.withOpacity(0.25)),
                    ),
                    child: Text(_roleLabel,
                        style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: _roleColor)),
                  ),
                ],
              ),
            ),

            // ── Info section ──
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(color: AppColors.border),
                    const SizedBox(height: 4),
                    ProfileInfoRow(icon: Icons.email_outlined, text: email, color: _roleColor),
                    if (role == 'mentor' && (designation.isNotEmpty || company.isNotEmpty))
                      ProfileInfoRow(
                        icon: Icons.work_outline_rounded,
                        text: [designation, company].where((s) => s.isNotEmpty).join(' @ '),
                        color: _roleColor,
                      ),
                    if (role == 'participant' && (branch.isNotEmpty || year.isNotEmpty))
                      ProfileInfoRow(
                        icon: Icons.school_outlined,
                        text: [if (branch.isNotEmpty) branch, if (year.isNotEmpty) 'Year $year'].join(' • '),
                        color: _roleColor,
                      ),
                    if (github.isNotEmpty)
                      ProfileInfoRow(icon: Icons.code_rounded, text: 'github.com/$github', color: _roleColor),
                    if (linkedin.isNotEmpty)
                      ProfileInfoRow(icon: Icons.link_rounded, text: 'linkedin.com/in/$linkedin', color: _roleColor),
                    if (bio.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('About',
                          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.muted)),
                      const SizedBox(height: 4),
                      Text(bio,
                          style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
                          maxLines: 3, overflow: TextOverflow.ellipsis),
                    ],
                    if (skills.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text('Skills',
                          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.muted)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6, runSpacing: 6,
                        children: skills.map((s) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [_roleColor.withOpacity(0.15), _roleColor.withOpacity(0.07)]),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _roleColor.withOpacity(0.2)),
                          ),
                          child: Text(s, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: _roleColor)),
                        )).toList(),
                      ),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ── Dismiss button ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [_roleColor, _roleColor.withOpacity(0.7)]),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: _roleColor.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
                  ),
                  child: Center(
                    child: Text(dismissLabel,
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const ProfileInfoRow({super.key, required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Icon(icon, size: 15, color: color.withOpacity(0.7)),
      const SizedBox(width: 8),
      Expanded(child: Text(text,
          style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text),
          overflow: TextOverflow.ellipsis)),
    ]),
  );
}

