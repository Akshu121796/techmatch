import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../main.dart' show baseUrl;

class NotificationsScreen extends StatefulWidget {
  final ValueNotifier<int>? refreshTrigger;
  const NotificationsScreen({super.key, this.refreshTrigger});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> _notifs = [];
  bool    _loading = true;
  bool    _error   = false;
  String? _token;

  @override
  void initState() {
    super.initState();
    widget.refreshTrigger?.addListener(_onRefreshTrigger);
    _init();
  }

  @override
  void didUpdateWidget(NotificationsScreen old) {
    super.didUpdateWidget(old);
    if (old.refreshTrigger != widget.refreshTrigger) {
      old.refreshTrigger?.removeListener(_onRefreshTrigger);
      widget.refreshTrigger?.addListener(_onRefreshTrigger);
    }
  }

  @override
  void dispose() {
    widget.refreshTrigger?.removeListener(_onRefreshTrigger);
    super.dispose();
  }

  void _onRefreshTrigger() => _fetch();

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    await _fetch();
  }

  Future<void> _fetch() async {
    if (!mounted) return;
    if (_token == null) {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token');
    }
    if (_token == null) {
      setState(() { _loading = false; _error = false; });
      return;
    }
    setState(() { _loading = _notifs.isEmpty; _error = false; });
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/notifications'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        setState(() {
          _notifs  = data.cast<Map<String, dynamic>>();
          _loading = false;
          _error   = false;
        });
      } else {
        setState(() { _loading = false; _error = _notifs.isEmpty; });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _error = _notifs.isEmpty; });
    }
  }

  Future<void> _markAllRead() async {
    if (_token == null) return;
    await http.patch(
      Uri.parse('$baseUrl/notifications/read-all'),
      headers: {'Authorization': 'Bearer $_token'},
    );
    setState(() {
      for (final n in _notifs) { n['read'] = true; }
    });
  }

  Future<void> _markRead(String id) async {
    if (_token == null) return;
    await http.patch(
      Uri.parse('$baseUrl/notifications/$id/read'),
      headers: {'Authorization': 'Bearer $_token'},
    );
    setState(() {
      final idx = _notifs.indexWhere((n) => n['_id'] == id);
      if (idx != -1) _notifs[idx]['read'] = true;
    });
  }

  int get _unreadCount => _notifs.where((n) => n['read'] != true).length;

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('⚠️', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 12),
          Text('Could not load notifications',
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
          const SizedBox(height: 6),
          Text('Check your connection and try again.',
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: _fetch,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.green1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Retry', style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600, color: AppColors.green2)),
          ),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetch,
      color: AppColors.green1,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.greenBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.greenMid),
                      ),
                      child: Text('$_unreadCount unread',
                          style: GoogleFonts.dmSans(
                              fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.green2)),
                    )
                  else
                    const SizedBox.shrink(),
                  if (_unreadCount > 0)
                    TextButton(
                      onPressed: _markAllRead,
                      child: Text('Mark all read',
                          style: GoogleFonts.dmSans(
                              fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.green2)),
                    ),
                ],
              ),
            ),
          ),
          if (_notifs.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.greenBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.greenMid),
                    ),
                    child: const Center(child: Text('🔔', style: TextStyle(fontSize: 30))),
                  ),
                  const SizedBox(height: 16),
                  Text('No notifications yet',
                      style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(height: 6),
                  Text("You'll see team invites, goal updates,\nand mentor responses here.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
                ]),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final n = _notifs[i];
                  return _NotifCard(
                    notif: n,
                    onTap: () {
                      if (n['read'] != true) _markRead(n['_id'] as String);
                    },
                  );
                },
                childCount: _notifs.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final Map<String, dynamic> notif;
  final VoidCallback onTap;
  const _NotifCard({required this.notif, required this.onTap});

  static const _icons = {
    'team_invite':      '👥',
    'invite_accepted':  '✅',
    'mentor_request':   '📬',
    'mentor_accepted':  '🎉',
    'mentor_declined':  '❌',
    'new_goal':         '🎯',
    'chat_request':     '💬',
    'chat_accepted':    '💬',
  };

  static const _colors = {
    'team_invite':      AppColors.blueBg,
    'invite_accepted':  AppColors.greenBg,
    'mentor_request':   AppColors.amberBg,
    'mentor_accepted':  AppColors.greenBg,
    'mentor_declined':  AppColors.redBg,
    'new_goal':         AppColors.greenBg,
    'chat_request':     AppColors.blueBg,
    'chat_accepted':    AppColors.greenBg,
  };

  static const _borderColors = {
    'team_invite':      AppColors.blueMid,
    'invite_accepted':  AppColors.greenMid,
    'mentor_request':   AppColors.amberBorder,
    'mentor_accepted':  AppColors.greenMid,
    'mentor_declined':  AppColors.redBorder,
    'new_goal':         AppColors.greenMid,
    'chat_request':     AppColors.blueMid,
    'chat_accepted':    AppColors.greenMid,
  };

  String _relativeTime(String? raw) {
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inSeconds < 60)  return 'Just now';
    if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
    if (diff.inHours   < 24)  return '${diff.inHours}h ago';
    if (diff.inDays    < 7)   return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final type    = notif['type'] as String? ?? '';
    final isRead  = notif['read'] == true;
    final icon    = _icons[type]        ?? '🔔';
    final bgColor = _colors[type]       ?? AppColors.greenBg;
    final bdColor = _borderColors[type] ?? AppColors.greenMid;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? AppColors.card : bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isRead ? AppColors.border : bdColor),
          boxShadow: isRead
              ? null
              : [BoxShadow(color: bdColor.withValues(alpha: 0.3), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: isRead ? AppColors.bg : AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: isRead ? AppColors.border : bdColor),
            ),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(notif['title'] as String? ?? '',
                      style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                          color: AppColors.text)),
                ),
                if (!isRead)
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: AppColors.green1, shape: BoxShape.circle),
                  ),
              ]),
              const SizedBox(height: 3),
              Text(notif['body'] as String? ?? '',
                  style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted, height: 1.4)),
              const SizedBox(height: 5),
              Text(_relativeTime(notif['createdAt'] as String?),
                  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}
