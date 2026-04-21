import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../main.dart' show baseUrl;
import 'team_chat_screen.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

String _relativeTime(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  final dt = DateTime.tryParse(raw);
  if (dt == null) return '';
  final diff = DateTime.now().difference(dt.toLocal());
  if (diff.inSeconds < 60)  return 'now';
  if (diff.inMinutes < 60)  return '${diff.inMinutes}m';
  if (diff.inHours   < 24)  return '${diff.inHours}h';
  if (diff.inDays    < 7)   return '${diff.inDays}d';
  return '${dt.day}/${dt.month}';
}

ChatMatch _rawToMatch(Map<String, dynamic> m) {
  final s = Student.fromApi({
    '_id':       m['userId']?.toString() ?? '',
    'firstName': m['firstName'] ?? '',
    'lastName':  m['lastName']  ?? '',
    'skills':    m['skills']    ?? [],
    'bio':       m['bio']       ?? '',
    'year':      m['year']      ?? '',
  });
  return s.toMatch(
    lastMsg: m['lastMessage'] as String? ?? '',
    time:    _relativeTime(m['sentAt'] as String?),
  );
}

// ── Main screen ───────────────────────────────────────────────────────────────

class ChatsScreen extends StatefulWidget {
  final ChatMatch? initialMatch;
  const ChatsScreen({super.key, this.initialMatch});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  List<Map<String, dynamic>> _convos     = [];
  List<Map<String, dynamic>> _teamChats  = [];
  bool   _loading = true;
  String _search  = '';
  String? _token;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAll().then((_) {
      if (widget.initialMatch != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _openChat(widget.initialMatch!));
      }
    });
  }

  @override
  void didUpdateWidget(ChatsScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialMatch != null &&
        widget.initialMatch?.id != old.initialMatch?.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openChat(widget.initialMatch!);
      });
    }
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';
    if (mounted) setState(() => _loading = true);
    try {
      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/dm/conversations'),     headers: {'Authorization': 'Bearer $_token'}),
        http.get(Uri.parse('$baseUrl/teams/chats-summary'), headers: {'Authorization': 'Bearer $_token'}),
      ]);
      if (mounted) {
        setState(() {
          if (results[0].statusCode == 200)
            _convos    = List<Map<String, dynamic>>.from(jsonDecode(results[0].body));
          if (results[1].statusCode == 200)
            _teamChats = List<Map<String, dynamic>>.from(jsonDecode(results[1].body));
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  void _openChat(ChatMatch match) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ChatDetailScreen(match: match, onReturn: _loadAll),
      ),
    );
  }

  List<Map<String, dynamic>> get _filtered {
    if (_search.isEmpty) return _convos;
    final q = _search.toLowerCase();
    return _convos.where((m) {
      final name = '${m['firstName'] ?? ''} ${m['lastName'] ?? ''}'.toLowerCase();
      final msg  = (m['lastMessage'] ?? '').toString().toLowerCase();
      return name.contains(q) || msg.contains(q);
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredTeams {
    if (_search.isEmpty) return _teamChats;
    final q = _search.toLowerCase();
    return _teamChats.where((t) {
      final name   = (t['name'] ?? '').toString().toLowerCase();
      final domain = (t['domain'] ?? '').toString().toLowerCase();
      final msg    = (t['lastMessage'] ?? '').toString().toLowerCase();
      return name.contains(q) || domain.contains(q) || msg.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.green1));

    final all      = _filtered;
    final teams    = _filteredTeams;
    // incoming requests: pending DM where I am NOT the initiator
    final requests = all.where((m) => m['dmStatus'] == 'pending' && m['isInitiator'] == false).toList();
    // everyone else: accepted, no DM yet, or pending-sent
    final rest     = all.where((m) => !(m['dmStatus'] == 'pending' && m['isInitiator'] == false)).toList();
    final isEmpty  = all.isEmpty && teams.isEmpty;

    return Column(children: [
      // Search bar
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _search = v),
          style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
          decoration: InputDecoration(
            hintText: 'Search conversations…',
            hintStyle: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.muted),
            prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.muted),
            suffixIcon: _search.isNotEmpty
                ? GestureDetector(
                    onTap: () { _searchCtrl.clear(); setState(() => _search = ''); },
                    child: const Icon(Icons.close_rounded, size: 16, color: AppColors.muted))
                : null,
            filled: true, fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border:        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
          ),
        ),
      ),

      if (isEmpty)
        Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('💬', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 10),
          Text('No conversations yet',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
          const SizedBox(height: 4),
          Text('Match with someone to start chatting',
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
        ])))
      else
        Expanded(
          child: RefreshIndicator(
            color: AppColors.green1,
            onRefresh: _loadAll,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (requests.isNotEmpty) ...[
                  _SectionLabel(label: 'Message Requests', count: requests.length),
                  ...requests.map((m) => _ConvoRow(raw: m, onTap: () => _openChat(_rawToMatch(m)))),
                  const SizedBox(height: 4),
                ],
                if (rest.isNotEmpty) ...[
                  if (requests.isNotEmpty) _SectionLabel(label: 'Messages', count: rest.length),
                  ...rest.map((m) => _ConvoRow(raw: m, onTap: () => _openChat(_rawToMatch(m)))),
                ],
                if (teams.isNotEmpty) ...[
                  _SectionLabel(label: 'Team Chats', count: teams.length),
                  ...teams.map((t) => _TeamConvoRow(
                    team: t,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TeamChatScreen(
                        teamId:   t['_id'] as String,
                        teamName: t['name'] as String? ?? 'Team',
                        token:    _token ?? '',
                      )),
                    ),
                  )),
                ],
              ],
            ),
          ),
        ),
    ]);
  }
}

// ── Section label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final int count;
  const _SectionLabel({required this.label, required this.count});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
    child: Row(children: [
      Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.muted, letterSpacing: 0.5)),
      const SizedBox(width: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.greenMid)),
        child: Text('$count', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green2)),
      ),
    ]),
  );
}

// ── Conversation row ──────────────────────────────────────────────────────────

class _ConvoRow extends StatelessWidget {
  final Map<String, dynamic> raw;
  final VoidCallback onTap;
  const _ConvoRow({required this.raw, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final firstName   = raw['firstName']   as String? ?? '';
    final lastName    = raw['lastName']    as String? ?? '';
    final name        = '$firstName $lastName'.trim();
    final initials    = '${firstName.isNotEmpty ? firstName[0] : 'U'}${lastName.isNotEmpty ? lastName[0] : 'N'}';
    final lastMsg     = raw['lastMessage'] as String? ?? '';
    final time        = _relativeTime(raw['sentAt'] as String?);
    final dmStatus    = raw['dmStatus']    as String? ?? 'none';
    final isInitiator = raw['isInitiator'] as bool?   ?? true;
    final match       = _rawToMatch(raw);

    final isIncoming  = dmStatus == 'pending' && !isInitiator;
    final isWaiting   = dmStatus == 'pending' &&  isInitiator;
    final isAccepted  = dmStatus == 'accepted';
    final noChat      = dmStatus == 'none';

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(children: [
          // Avatar with status ring
          Stack(children: [
            Container(
              decoration: isIncoming
                  ? BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.amber, width: 2))
                  : isAccepted
                      ? BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.green1.withOpacity(0.5), width: 2))
                      : noChat
                          ? BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border, width: 1.5))
                          : null,
              child: AppAvatar(initials: initials, color: match.color, size: 50),
            ),
            if (isIncoming)
              Positioned(
                bottom: 0, right: 0,
                child: Container(
                  width: 16, height: 16,
                  decoration: BoxDecoration(color: AppColors.amber, shape: BoxShape.circle, border: Border.all(color: AppColors.card, width: 1.5)),
                  child: const Center(child: Text('!', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w900))),
                ),
              ),
          ]),
          const SizedBox(width: 13),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(name,
                    style: GoogleFonts.outfit(
                        fontWeight: isIncoming ? FontWeight.w700 : FontWeight.w600,
                        fontSize: 14.5,
                        color: AppColors.text),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (time.isNotEmpty)
                Text(time, style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: isIncoming ? AppColors.amber : AppColors.muted)),
            ]),
            const SizedBox(height: 3),
            Row(children: [
              if (isIncoming)
                _Badge(label: 'REQUEST', color: AppColors.amber, bg: AppColors.amberBg, border: AppColors.amberBorder),
              if (isWaiting)
                _Badge(label: 'WAITING', color: AppColors.muted, bg: AppColors.bg, border: AppColors.border),
              Expanded(
                child: Text(
                  lastMsg.isNotEmpty ? lastMsg : (isWaiting ? 'Waiting for acceptance…' : noChat ? 'Tap to say hello 👋' : 'Say hello 👋'),
                  style: GoogleFonts.dmSans(
                      fontSize: 12.5,
                      color: isIncoming ? AppColors.text : AppColors.muted,
                      fontWeight: isIncoming ? FontWeight.w600 : FontWeight.w400),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ])),

          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.muted),
        ]),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color, bg, border;
  const _Badge({required this.label, required this.color, required this.bg, required this.border});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 6),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4), border: Border.all(color: border)),
    child: Text(label, style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w800, color: color, letterSpacing: 0.5)),
  );
}

// ── Team conversation row ─────────────────────────────────────────────────────

class _TeamConvoRow extends StatelessWidget {
  final Map<String, dynamic> team;
  final VoidCallback onTap;
  const _TeamConvoRow({required this.team, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name        = team['name']          as String? ?? 'Team';
    final domain      = team['domain']        as String? ?? '';
    final memberCount = team['memberCount']   as int?    ?? 0;
    final lastMsg     = team['lastMessage']   as String? ?? '';
    final sentAt      = team['lastMessageAt'] as String?;
    final senderName  = team['lastSenderName']as String? ?? '';
    final time        = _relativeTime(sentAt);
    final dc          = AppColors.domainColor(domain);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(children: [
          // Group avatar
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.green1, AppColors.blue2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.group_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 13),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(name,
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14.5, color: AppColors.text),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (time.isNotEmpty)
                Text(time, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
            ]),
            const SizedBox(height: 3),
            Row(children: [
              if (domain.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: dc.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: dc.withOpacity(0.3)),
                  ),
                  child: Text(domain, style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: dc)),
                ),
              ],
              Expanded(
                child: Text(
                  lastMsg.isNotEmpty
                      ? (senderName.isNotEmpty ? '$senderName: $lastMsg' : lastMsg)
                      : '$memberCount members · No messages yet',
                  style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ])),

          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.muted),
        ]),
      ),
    );
  }
}

// ── Chat detail screen ────────────────────────────────────────────────────────

class _ChatDetailScreen extends StatelessWidget {
  final ChatMatch match;
  final VoidCallback? onReturn;
  const _ChatDetailScreen({required this.match, this.onReturn});

  @override
  Widget build(BuildContext context) {
    final dc = AppColors.domainColor(match.domain);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.text),
          onPressed: () { onReturn?.call(); Navigator.pop(context); },
        ),
        title: Row(children: [
          AppAvatar(initials: match.initials, color: match.color, size: 36),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(match.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
            if (match.domain.isNotEmpty)
              Text(match.domain, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
          ])),
        ]),
        actions: [
          if (match.domain.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: DomainPill(label: match.domain, color: dc),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: _ChatPane(match: match, showHeader: false, onAcceptOrDecline: onReturn),
    );
  }
}

// ── Chat pane ─────────────────────────────────────────────────────────────────

class _ChatPane extends StatefulWidget {
  final ChatMatch match;
  final bool showHeader;
  final VoidCallback? onAcceptOrDecline;
  const _ChatPane({required this.match, this.showHeader = true, this.onAcceptOrDecline});

  @override
  State<_ChatPane> createState() => _ChatPaneState();
}

class _ChatPaneState extends State<_ChatPane> {
  final _scrollCtrl = ScrollController();
  final _textCtrl   = TextEditingController();
  List<dynamic> _msgs = [];
  String? _myUserId;
  String? _token;
  bool _loading    = true;
  bool _accepting  = false;
  String _dmStatus   = 'pending';
  String? _initiatorId;
  Timer? _timer;

  bool get _isInitiator => _initiatorId == _myUserId;
  bool get _isRequest   => _dmStatus == 'pending' && !_isInitiator;

  @override
  void initState() { super.initState(); _init(); }

  @override
  void didUpdateWidget(_ChatPane old) {
    super.didUpdateWidget(old);
    if (old.match.userId != widget.match.userId) {
      _timer?.cancel();
      _msgs = [];
      _dmStatus = 'pending';
      _initiatorId = null;
      _init();
    }
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _myUserId = prefs.getString('userId');
    _token    = prefs.getString('token');
    await _fetchMessages();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchMessages());
  }

  Future<void> _fetchMessages() async {
    final otherId = widget.match.userId;
    if (otherId == null || _token == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/dm/$otherId'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _msgs        = data['messages'] as List? ?? [];
          _dmStatus    = data['status']      as String? ?? 'pending';
          _initiatorId = data['initiatorId']?.toString();
          _loading     = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text    = _textCtrl.text.trim();
    final otherId = widget.match.userId;
    if (text.isEmpty || otherId == null || _token == null) return;
    _textCtrl.clear();
    try {
      await http.post(
        Uri.parse('$baseUrl/dm/$otherId'),
        headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
        body: jsonEncode({'text': text}),
      );
      await _fetchMessages();
    } catch (_) {}
  }

  Future<void> _accept() async {
    final otherId = widget.match.userId;
    if (otherId == null || _token == null || _accepting) return;
    setState(() => _accepting = true);
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/dm/$otherId/accept'),
        headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        await _fetchMessages();
        widget.onAcceptOrDecline?.call();
      } else {
        final body = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(body['message'] ?? 'Failed to accept request'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'), backgroundColor: AppColors.red,
      ));
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  Future<void> _decline() async {
    final otherId = widget.match.userId;
    if (otherId == null || _token == null) return;
    await http.post(
      Uri.parse('$baseUrl/dm/$otherId/decline'),
      headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
    );
    widget.onAcceptOrDecline?.call();
    if (mounted) Navigator.pop(context);
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dc = AppColors.domainColor(widget.match.domain);
    return Column(children: [
      // Internal header (only shown when embedded in old-style screen)
      if (widget.showHeader) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: AppColors.card,
          child: Row(children: [
            AppAvatar(initials: widget.match.initials, color: widget.match.color, size: 40),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.match.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
              Text(_dmStatus == 'accepted' ? 'Direct Message' : (_isInitiator ? 'Waiting for acceptance…' : 'Message Request'),
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w500, fontSize: 12,
                      color: _dmStatus == 'accepted' ? AppColors.muted : AppColors.amber)),
            ])),
            DomainPill(label: widget.match.domain, color: dc),
          ]),
        ),
        const Divider(height: 1, color: AppColors.border),
      ],

      // Accept / Decline banner
      if (_isRequest && !_loading) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: AppColors.amberBg,
          child: Row(children: [
            Expanded(child: Text(
              '${widget.match.name.split(' ').first} wants to chat with you',
              style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.text),
            )),
            GestureDetector(
              onTap: _decline,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.card, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(8)),
                child: Text('Decline', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted)),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _accepting ? null : _accept,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _accepting
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('Accept', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ]),
        ),
        const Divider(height: 1, color: AppColors.amberBorder),
      ],

      // Messages
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.green1))
            : widget.match.userId == null
                ? Center(child: Text('Cannot load chat', style: GoogleFonts.dmSans(color: AppColors.muted)))
                : _msgs.isEmpty
                    ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                        AppAvatar(initials: widget.match.initials, color: widget.match.color, size: 64),
                        const SizedBox(height: 12),
                        Text(widget.match.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
                        const SizedBox(height: 6),
                        Text('Say hello to ${widget.match.name.split(' ').first}!',
                            style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
                      ]))
                    : ListView.separated(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.all(16),
                        itemCount: _msgs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final m        = _msgs[i];
                          final senderId = m['senderId'] is Map
                              ? m['senderId']['_id']?.toString()
                              : m['senderId']?.toString();
                          final isMe = senderId == _myUserId;
                          return Column(
                            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              if (!isMe) Padding(
                                padding: const EdgeInsets.only(left: 4, bottom: 3),
                                child: Text(m['senderName'] ?? '',
                                    style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
                              ),
                              Container(
                                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.65),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: isMe ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
                                  color: isMe ? null : AppColors.card,
                                  borderRadius: BorderRadius.only(
                                    topLeft:     const Radius.circular(16),
                                    topRight:    const Radius.circular(16),
                                    bottomLeft:  Radius.circular(isMe ? 16 : 4),
                                    bottomRight: Radius.circular(isMe ? 4 : 16),
                                  ),
                                  border: isMe ? null : Border.all(color: AppColors.border),
                                  boxShadow: [BoxShadow(
                                    color: (isMe ? AppColors.green1 : Colors.black).withOpacity(isMe ? 0.27 : 0.07),
                                    blurRadius: 12, offset: const Offset(0, 2),
                                  )],
                                ),
                                child: Text(m['text'] ?? '',
                                    style: GoogleFonts.dmSans(fontSize: 13.5, height: 1.55,
                                        color: isMe ? Colors.white : AppColors.text)),
                              ),
                            ],
                          );
                        },
                      ),
      ),

      // Input
      if (_isRequest)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          color: AppColors.card,
          child: Center(child: Text('Accept the request to reply',
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted))),
        )
      else
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(children: [
            Expanded(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.bg,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _textCtrl,
                onSubmitted: (_) => _send(),
                style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Type a message…',
                  hintStyle: GoogleFonts.dmSans(color: AppColors.muted, fontSize: 13.5),
                ),
              ),
            )),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _send,
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 3))],
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ]),
        ),
    ]);
  }
}
