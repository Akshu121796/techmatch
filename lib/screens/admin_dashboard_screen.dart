import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../main.dart' show baseUrl;
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tab = 0;
  Map<String, dynamic>? _stats;
  List<dynamic> _users = [];
  bool _loadingStats = true;
  bool _loadingUsers = true;
  String _search = '';
  String _roleFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchStats();
    _fetchUsers();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _fetchStats() async {
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/admin/stats'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        setState(() { _stats = jsonDecode(res.body); _loadingStats = false; });
      } else {
        setState(() { _loadingStats = false; });
      }
    } catch (_) {
      setState(() { _loadingStats = false; });
    }
  }

  Future<void> _fetchUsers() async {
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/admin/users'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        setState(() { _users = jsonDecode(res.body); _loadingUsers = false; });
      } else {
        setState(() { _loadingUsers = false; });
      }
    } catch (_) {
      setState(() { _loadingUsers = false; });
    }
  }

  Future<void> _blockUser(String id, bool isBlocked) async {
    final action = isBlocked ? 'Unblock' : 'Block';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('$action User', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: Text(
          isBlocked
              ? 'Unblock this user? They will be able to log in again.'
              : 'Block this user? They will be unable to log in until unblocked.',
          style: GoogleFonts.dmSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.dmSans(color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action,
                style: GoogleFonts.dmSans(
                    color: isBlocked ? AppColors.green1 : Colors.orange,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      final token = await _getToken();
      final res = await http.patch(
        Uri.parse('$baseUrl/admin/users/$id/block'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          final idx = _users.indexWhere((u) => u['_id'] == id);
          if (idx != -1) _users[idx] = {..._users[idx], 'isBlocked': data['isBlocked']};
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(data['message']),
            backgroundColor: data['isBlocked'] == true ? Colors.orange : AppColors.green1,
          ));
        }
      }
    } catch (_) {}
  }

  Future<void> _deleteUser(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete User', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to delete this account? This cannot be undone.',
            style: GoogleFonts.dmSans()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: GoogleFonts.dmSans(color: AppColors.muted))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text('Delete', style: GoogleFonts.dmSans(color: AppColors.red, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      final token = await _getToken();
      final res = await http.delete(
        Uri.parse('$baseUrl/admin/users/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        setState(() => _users.removeWhere((u) => u['_id'] == id));
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('User deleted'), backgroundColor: AppColors.green2,
        ));
      }
    } catch (_) {}
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  List<dynamic> get _filteredUsers {
    return _users.where((u) {
      final matchesRole = _roleFilter == 'all' || u['role'] == _roleFilter;
      final matchesSearch = _search.isEmpty ||
          '${u['firstName']} ${u['lastName']}'.toLowerCase().contains(_search.toLowerCase()) ||
          (u['email'] ?? '').toLowerCase().contains(_search.toLowerCase());
      return matchesRole && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(child: Text('🛡️', style: TextStyle(fontSize: 16))),
          ),
          const SizedBox(width: 10),
          Text('Admin Dashboard',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.red),
            onPressed: _logout,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF6366F1), AppColors.blue2]))),
        ),
      ),
      body: Column(children: [
        // Tab bar
        Container(
          color: AppColors.card,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            _TabBtn(label: '📊 Overview', active: _tab == 0, onTap: () => setState(() => _tab = 0)),
            const SizedBox(width: 10),
            _TabBtn(label: '👥 Users', active: _tab == 1, onTap: () => setState(() => _tab = 1)),
          ]),
        ),
        const Divider(height: 1, color: AppColors.border),
        Expanded(child: _tab == 0 ? _buildOverview() : _buildUsers()),
      ]),
    );
  }

  // ── Overview tab ──
  Widget _buildOverview() {
    if (_loadingStats) return const Center(child: CircularProgressIndicator(color: AppColors.green1));

    final total      = _stats?['total']       ?? _users.length;
    final mentors    = _stats?['mentors']      ?? _users.where((u) => u['role'] == 'mentor').length;
    final participants = _stats?['participants'] ?? _users.where((u) => u['role'] == 'participant').length;
    final admins     = _stats?['admins']       ?? _users.where((u) => u['role'] == 'admin').length;

    return RefreshIndicator(
      color: AppColors.green1,
      onRefresh: () async { await _fetchStats(); await _fetchUsers(); },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Stats grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: [
              _StatCard(label: 'Total Users',    value: '$total',        color: AppColors.green1,         icon: '👥'),
              _StatCard(label: 'Mentors',         value: '$mentors',      color: AppColors.blue2,          icon: '🌟'),
              _StatCard(label: 'Participants',    value: '$participants', color: const Color(0xFF7C3AED),  icon: '🤝'),
              _StatCard(label: 'Admins',          value: '$admins',       color: const Color(0xFF6366F1),  icon: '🛡️'),
            ],
          ),
          const SizedBox(height: 24),

          // Recent users
          Text('Recent Signups',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
          const SizedBox(height: 12),
          ..._users.take(5).map((u) => _UserTile(user: u, onDelete: _deleteUser, onBlock: _blockUser)),
        ],
      ),
    );
  }

  // ── Users tab ──
  Widget _buildUsers() {
    return Column(children: [
      // Search + filter
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
            decoration: InputDecoration(
              hintText: 'Search by name or email…',
              hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 18),
              filled: true, fillColor: AppColors.card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: ['all', 'participant', 'mentor', 'admin'].map((r) {
              final isActive = _roleFilter == r;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _roleFilter = r),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: isActive ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
                      color: isActive ? null : AppColors.card,
                      border: Border.all(color: isActive ? Colors.transparent : AppColors.border),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(r[0].toUpperCase() + r.substring(1),
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 12,
                            color: isActive ? Colors.white : AppColors.muted)),
                  ),
                ),
              );
            }).toList()),
          ),
        ]),
      ),
      // User list
      Expanded(
        child: _loadingUsers
            ? const Center(child: CircularProgressIndicator(color: AppColors.green1))
            : _filteredUsers.isEmpty
                ? Center(child: Text('No users found',
                    style: GoogleFonts.dmSans(color: AppColors.muted)))
                : RefreshIndicator(
                    color: AppColors.green1,
                    onRefresh: _fetchUsers,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: _filteredUsers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _UserTile(user: _filteredUsers[i], onDelete: _deleteUser, onBlock: _blockUser),
                    ),
                  ),
      ),
    ]);
  }
}

// ── Stat card ──
class _StatCard extends StatelessWidget {
  final String label, value, icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const Spacer(),
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ]),
      const Spacer(),
      Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 26, color: AppColors.text)),
      Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
    ]),
  );
}

// ── User tile ──
class _UserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  final Function(String) onDelete;
  final Function(String, bool) onBlock;
  const _UserTile({required this.user, required this.onDelete, required this.onBlock});

  Color get _roleColor {
    switch (user['role']) {
      case 'mentor':      return AppColors.blue2;
      case 'admin':       return const Color(0xFF6366F1);
      default:            return AppColors.green1;
    }
  }

  String get _roleLabel {
    switch (user['role']) {
      case 'mentor':      return 'Mentor';
      case 'admin':       return 'Admin';
      default:            return 'Participant';
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = '${(user['firstName'] ?? 'U')[0]}${(user['lastName'] ?? 'S')[0]}'.toUpperCase();
    final isBlocked = user['isBlocked'] == true;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => showDialog(
        context: context,
        builder: (_) => UserProfileCard(
          firstName: user['firstName'] as String? ?? '',
          lastName:  user['lastName']  as String? ?? '',
          email:     user['email']     as String? ?? '',
          role:      user['role']      as String? ?? 'participant',
          skills:    List<String>.from(user['skills'] as List? ?? []),
          bio:       user['bio']               as String? ?? '',
          designation: user['designation']     as String? ?? '',
          company:     user['company']         as String? ?? '',
          branch:      user['branch']          as String? ?? '',
          year:        user['year']?.toString() ?? '',
          github:      user['github']          as String? ?? '',
          linkedin:    user['linkedin']        as String? ?? '',
        ),
      ),
      child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isBlocked ? Colors.orange.withOpacity(0.04) : AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isBlocked ? Colors.orange.withOpacity(0.4) : AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        // Avatar
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: isBlocked ? Colors.orange.withOpacity(0.12) : _roleColor.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Center(child: Text(initials,
              style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14,
                  color: isBlocked ? Colors.orange : _roleColor))),
        ),
        const SizedBox(width: 12),
        // Info
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${user['firstName'] ?? ''} ${user['lastName'] ?? ''}',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14,
                  color: isBlocked ? AppColors.muted : AppColors.text)),
          Text(user['email'] ?? '',
              style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 4),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _roleColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _roleColor.withOpacity(0.2)),
              ),
              child: Text(_roleLabel,
                  style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: _roleColor)),
            ),
            if (isBlocked) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Text('Blocked',
                    style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.orange)),
              ),
            ] else if ((user['skills'] as List?)?.isNotEmpty == true) ...[
              const SizedBox(width: 6),
              Text('${(user['skills'] as List).length} skills',
                  style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.muted)),
            ],
          ]),
        ])),
        // Tap hint icon
        const Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 18),
        // Block / Unblock + Delete buttons
        if (user['role'] != 'admin') ...[
          IconButton(
            icon: Icon(
              isBlocked ? Icons.lock_open_rounded : Icons.block_rounded,
              color: isBlocked ? AppColors.green1 : Colors.orange,
              size: 20,
            ),
            tooltip: isBlocked ? 'Unblock' : 'Block',
            onPressed: () => onBlock(user['_id'], isBlocked),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red, size: 20),
            onPressed: () => onDelete(user['_id']),
          ),
        ],
      ]),
    ));
  }
}

// ── Tab button ──
class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      decoration: BoxDecoration(
        gradient: active ? const LinearGradient(colors: [Color(0xFF6366F1), AppColors.blue2]) : null,
        color: active ? null : AppColors.bg,
        border: Border.all(color: active ? Colors.transparent : AppColors.border),
        borderRadius: BorderRadius.circular(20),
        boxShadow: active ? [BoxShadow(color: const Color(0xFF6366F1).withOpacity(0.3), blurRadius: 10)] : null,
      ),
      child: Text(label, style: GoogleFonts.dmSans(
          fontWeight: FontWeight.w600, fontSize: 13,
          color: active ? Colors.white : AppColors.muted)),
    ),
  );
}