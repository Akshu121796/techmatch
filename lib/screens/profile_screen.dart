import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
<<<<<<< HEAD
import '../main.dart' show baseUrl;
=======

const String _baseUrl = 'http://desktop-g7r83ta:5000';
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        setState(() { _error = 'Not logged in'; _loading = false; });
        return;
      }
      final res = await http.get(
<<<<<<< HEAD
        Uri.parse('$baseUrl/me'),
=======
        Uri.parse('$_baseUrl/me'),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        setState(() { _user = jsonDecode(res.body); _loading = false; });
      } else {
        setState(() { _error = 'Failed to load profile'; _loading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Could not reach server'; _loading = false; });
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('My Profile',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.green2),
            onPressed: () async {
              if (_user == null) return;
              final updated = await Navigator.push<Map<String, dynamic>>(
                context,
                MaterialPageRoute(builder: (_) => EditProfileScreen(user: _user!)),
              );
              if (updated != null) {
                setState(() { _user = updated; });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.red),
            onPressed: _logout,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2]))),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.green1))
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_error!, style: GoogleFonts.dmSans(color: AppColors.muted)),
                  const SizedBox(height: 12),
                  GradientButton(label: 'Retry', onTap: () { setState(() => _loading = true); _fetchProfile(); }),
                ]))
              : _buildProfile(),
    );
  }

  Widget _buildProfile() {
    final u = _user!;
    final isMentor = u['role'] == 'mentor';
    final initials = '${(u['firstName'] ?? 'U')[0]}${(u['lastName'] ?? 'S')[0]}'.toUpperCase();

    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: _fetchProfile,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Avatar + name ──
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.greenMid),
            ),
            child: Column(children: [
              AppAvatar(initials: initials, color: AppColors.green1, size: 72),
              const SizedBox(height: 12),
              Text('${u['firstName'] ?? ''} ${u['lastName'] ?? ''}',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 22, color: AppColors.text)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.greenMid),
                ),
                child: Text(
                  isMentor ? '🌟 Mentor' : '🤝 Participant',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 12,
                      color: AppColors.green2),
                ),
              ),
              if ((u['bio'] ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(u['bio'], style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
                    textAlign: TextAlign.center),
              ],
            ]),
          ),
          const SizedBox(height: 16),

          // ── Contact info ──
          _InfoCard(title: 'Contact', icon: Icons.person_outline_rounded, rows: [
            if ((u['email'] ?? '').isNotEmpty) ProfileRow('Email', u['email']),
            if ((u['phone'] ?? '').isNotEmpty) ProfileRow('Phone', u['phone']),
          ]),

          // ── Skills ──
          if ((u['skills'] as List?)?.isNotEmpty == true) ...[
            _SectionTitle('Skills'),
            Wrap(spacing: 8, runSpacing: 8, children: (u['skills'] as List).map((s) =>
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(s.toString(),
                    style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
              )
            ).toList()),
            const SizedBox(height: 16),
          ],

          // ── Links ──
          if ((u['github'] ?? '').isNotEmpty || (u['linkedin'] ?? '').isNotEmpty ||
              (u['portfolio'] ?? '').isNotEmpty)
            _InfoCard(title: 'Links', icon: Icons.link_rounded, rows: [
              if ((u['github']   ?? '').isNotEmpty) ProfileRow('GitHub',    u['github']),
              if ((u['linkedin'] ?? '').isNotEmpty) ProfileRow('LinkedIn',  u['linkedin']),
              if ((u['portfolio']?? '').isNotEmpty) ProfileRow('Portfolio', u['portfolio']),
            ]),

          // ── Mentor fields ──
          if (isMentor) ...[
            _InfoCard(title: 'Professional', icon: Icons.work_outline_rounded, rows: [
              if ((u['designation']    ?? '').isNotEmpty) ProfileRow('Designation',  u['designation']),
              if ((u['company']        ?? '').isNotEmpty) ProfileRow('Company',       u['company']),
              if (u['experienceYears'] != null)           ProfileRow('Experience',    '${u['experienceYears']} years'),
              if (u['availabilityHours'] != null)         ProfileRow('Availability',  '${u['availabilityHours']} hrs/week'),
            ]),
            _InfoCard(title: 'Mentorship', icon: Icons.school_outlined, rows: [
              if ((u['menteeLevel']  ?? '').isNotEmpty) ProfileRow('Mentee Level',   u['menteeLevel']),
              if ((u['meetingMode']  ?? '').isNotEmpty) ProfileRow('Meeting Mode',   u['meetingMode']),
            ]),
            if ((u['mentorshipType'] as List?)?.isNotEmpty == true) ...[
              _SectionTitle('Mentorship Types'),
              Wrap(spacing: 8, runSpacing: 8, children: (u['mentorshipType'] as List).map((s) =>
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.blueBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.blueMid),
                  ),
                  child: Text(s.toString(),
                      style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.blue2, fontWeight: FontWeight.w600)),
                )
              ).toList()),
              const SizedBox(height: 16),
            ],
          ],

          // ── Participant fields ──
          if (!isMentor) ...[
            _InfoCard(title: 'Academic', icon: Icons.school_outlined, rows: [
              if ((u['branch'] ?? '').isNotEmpty) ProfileRow('Branch', u['branch']),
              if ((u['year']   ?? '').isNotEmpty) ProfileRow('Year',   u['year']),
            ]),
            if ((u['achievement'] ?? '').isNotEmpty)
              _InfoCard(title: 'Achievements', icon: Icons.emoji_events_outlined, rows: [
                ProfileRow('', u['achievement']),
              ]),
            if ((u['leetcode'] ?? '').isNotEmpty)
              _InfoCard(title: 'Coding', icon: Icons.code_rounded, rows: [
                ProfileRow('LeetCode', u['leetcode']),
              ]),
          ],

          const SizedBox(height: 8),
          // Logout button
          GestureDetector(
            onTap: _logout,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.redBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.redBorder),
              ),
              child: Center(child: Text('Sign Out',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.red))),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}



class ProfileRow {
  final String label;
  final String value;
  const ProfileRow(this.label, this.value);
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
  );
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<ProfileRow> rows;
  const _InfoCard({required this.title, required this.icon, required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(children: [
            Icon(icon, size: 16, color: AppColors.green1),
            const SizedBox(width: 7),
            Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
          ]),
        ),
        const Divider(height: 1, color: AppColors.border),
        ...rows.map((r) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: r.label.isEmpty
              ? Text(r.value, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text, height: 1.6))
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 110, child: Text(r.label,
                      style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted))),
                  Expanded(child: Text(r.value,
                      style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text, fontWeight: FontWeight.w600))),
                ]),
        )),
      ]),
    );
  }
}