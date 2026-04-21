<<<<<<< HEAD
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../main.dart' show baseUrl;
=======
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

class SwipeCard extends StatefulWidget {
  final Student profile;
  final Function(bool liked) onSwipe;
  final bool isMentor;
  const SwipeCard({super.key, required this.profile, required this.onSwipe, this.isMentor = false});
  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard> with TickerProviderStateMixin {
  late AnimationController _snapBack;
  late AnimationController _flyOut;
  late Animation<Offset> _snapAnim;
  late Animation<Offset> _flyAnim;
  late Animation<double> _flyRotation;

  Offset _drag = Offset.zero;
  bool _isDragging = false;
  bool _isFlying = false;

  @override
  void initState() {
    super.initState();
    _snapBack = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _flyOut   = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
    _snapAnim    = Tween<Offset>(begin: Offset.zero, end: Offset.zero).animate(CurvedAnimation(parent: _snapBack, curve: Curves.elasticOut));
    _flyAnim     = Tween<Offset>(begin: Offset.zero, end: Offset.zero).animate(CurvedAnimation(parent: _flyOut,   curve: Curves.easeOut));
    _flyRotation = Tween<double>(begin: 0, end: 0).animate(CurvedAnimation(parent: _flyOut, curve: Curves.easeOut));
  }

  @override
  void dispose() { _snapBack.dispose(); _flyOut.dispose(); super.dispose(); }

  void _onPanStart(DragStartDetails d) {
    _snapBack.stop();
    setState(() { _isDragging = true; _isFlying = false; _drag = Offset.zero; });
  }

  void _onPanUpdate(DragUpdateDetails d) => setState(() => _drag += d.delta);

  void _onPanEnd(DragEndDetails d) {
    final Offset vel = d.velocity.pixelsPerSecond;
    final bool fling = vel.dx.abs() > 600;
    final bool thresh = _drag.dx.abs() > 100;
    if (fling || thresh) {
      _triggerFlyOut(fling ? vel.dx > 0 : _drag.dx > 0, vel);
    } else {
      _triggerSnapBack();
    }
  }

  void _triggerSnapBack() {
    _snapAnim = Tween<Offset>(begin: _drag, end: Offset.zero)
        .animate(CurvedAnimation(parent: _snapBack, curve: Curves.elasticOut));
    _snapBack.forward(from: 0).then((_) {
      if (mounted) setState(() { _drag = Offset.zero; _isDragging = false; });
    });
    setState(() => _isDragging = false);
  }

  void _triggerFlyOut(bool goRight, Offset vel) {
    final Offset startDrag = _drag;
    _flyAnim = Tween<Offset>(
      begin: startDrag,
      end: Offset(goRight ? 750.0 : -750.0, startDrag.dy + vel.dy * 0.1),
    ).animate(CurvedAnimation(parent: _flyOut, curve: Curves.easeOut));

    _flyRotation = Tween<double>(
      begin: startDrag.dx * 0.0015,
      end: goRight ? 0.4 : -0.4,
    ).animate(CurvedAnimation(parent: _flyOut, curve: Curves.easeOut));

    setState(() { _isFlying = true; _isDragging = false; });
    _flyOut.forward(from: 0).then((_) { if (mounted) widget.onSwipe(goRight); });
  }

  @override
  Widget build(BuildContext context) {
    final Color dc = AppColors.domainColor(widget.profile.domain);

    if (_isFlying) {
      return AnimatedBuilder(
        animation: _flyOut,
        builder: (_, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..translate(_flyAnim.value.dx, _flyAnim.value.dy)
            ..rotateZ(_flyRotation.value),
          child: child,
        ),
        child: _buildCardWithLabels(dc, pinLabel: _drag.dx >= 0),
      );
    }

    if (!_isDragging && _snapBack.isAnimating) {
      return AnimatedBuilder(
        animation: _snapBack,
        builder: (_, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..translate(_snapAnim.value.dx, _snapAnim.value.dy)
            ..rotateZ(_snapAnim.value.dx * 0.0015),
          child: child,
        ),
        child: _buildCard(dc),
      );
    }

    final double ratio = (_drag.dx / 100).clamp(-1.0, 1.0);
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translate(_drag.dx, _drag.dy)
          ..rotateZ(_drag.dx * 0.0015),
        child: Stack(children: [
          _buildCard(dc),
          if (ratio >  0.25) _buildLabel('CONNECT ✓', AppColors.green1, AppColors.greenBg,  ratio, false),
          if (ratio < -0.25) _buildLabel('SKIP ✕',    AppColors.red,    AppColors.redBg,   -ratio, true),
        ]),
      ),
    );
  }

  Widget _buildCardWithLabels(Color dc, {required bool pinLabel}) {
    return Stack(children: [
      _buildCard(dc),
      if (pinLabel)  _buildLabel('CONNECT ✓', AppColors.green1, AppColors.greenBg, 1.0, false),
      if (!pinLabel) _buildLabel('SKIP ✕',    AppColors.red,    AppColors.redBg,   1.0, true),
    ]);
  }

  Widget _buildLabel(String text, Color color, Color bg, double opacity, bool rightSide) {
    return Positioned(
      top: 20,
      left: rightSide ? null : 20,
      right: rightSide ? 20 : null,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: rightSide ? 0.14 : -0.14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(color: bg, border: Border.all(color: color, width: 2), borderRadius: BorderRadius.circular(10)),
            child: Text(text, style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18, color: color)),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Color dc) {
    final p = widget.profile;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.11), blurRadius: 40, offset: const Offset(0, 8)),
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 1),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(height: 5, decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue1]),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        )),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              AppAvatar(initials: p.initials, color: dc, size: 60),
              const SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
                const SizedBox(height: 2),
                Text(p.domain, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 4),
                Text('● ${p.experience}', style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600, fontSize: 11,
                  color: p.experience == 'Advanced' ? AppColors.green2 : p.experience == 'Intermediate' ? AppColors.blue2 : AppColors.muted,
                )),
              ])),
              DomainPill(label: p.domain, color: dc),
            ]),
            const SizedBox(height: 13),
            Text(p.bio, style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFF334155), height: 1.65)),
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.bg, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('PROJECT IDEA', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 10, color: AppColors.muted, letterSpacing: 2)),
                const SizedBox(height: 3),
                Text(p.project, style: GoogleFonts.dmSans(fontWeight: FontWeight.w500, fontSize: 13, color: AppColors.text)),
              ]),
            ),
            const SizedBox(height: 13),
            Wrap(spacing: 5, runSpacing: 5, children: p.skills.map((s) => SkillChip(label: s)).toList()),
            const SizedBox(height: 13),
            Wrap(spacing: 7, runSpacing: 5, children: [
              _LinkBadge(label: '⌥ github/${p.github}',     bg: AppColors.bg,     textColor: AppColors.muted, borderColor: AppColors.border),
              _LinkBadge(label: 'in linkedin/${p.linkedin}', bg: AppColors.blueBg, textColor: AppColors.blue2, borderColor: AppColors.blueMid),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _LinkBadge extends StatelessWidget {
  final String label;
  final Color bg, textColor, borderColor;
  const _LinkBadge({required this.label, required this.bg, required this.textColor, required this.borderColor});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: bg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(6)),
    child: Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: textColor)),
  );
}

class MatchPopup extends StatelessWidget {
  final Student match;
  final bool isMentor;
  final VoidCallback onDismiss;
  final Function(ChatMatch)? onOpenChat;
  const MatchPopup({super.key, required this.match, required this.onDismiss, this.isMentor = false, this.onOpenChat});

  @override
  Widget build(BuildContext context) {
    final Color dc = AppColors.domainColor(match.domain);
    return GestureDetector(
      onTap: onDismiss,
      child: Container(
        color: Colors.black.withOpacity(0.45),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: AppColors.card, borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 80, offset: const Offset(0, 24))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('🎉', style: TextStyle(fontSize: 50)),
                const SizedBox(height: 10),
<<<<<<< HEAD
                Text("It's a Match!", style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 28, color: AppColors.text)),
                const SizedBox(height: 8),
                Text(
                  'You and ${match.name} both want to collaborate!',
=======
                Text(isMentor ? 'Request Sent!' : "It's a Match!", style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 28, color: AppColors.text)),
                const SizedBox(height: 8),
                Text(
                  isMentor ? 'Your request was sent to ${match.name}' : 'You and ${match.name} both want to collaborate!',
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
                  style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.muted), textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  AppAvatar(initials: 'ME', color: AppColors.green1, size: 66),
                  const SizedBox(width: 16),
                  AppAvatar(initials: match.initials, color: dc, size: 66),
                ]),
                const SizedBox(height: 26),
                Row(children: [
                  Expanded(child: GestureDetector(
                    onTap: onDismiss,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: AppColors.bg, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
                      child: Center(child: Text('Keep Swiping', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.muted))),
                    ),
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: GradientButton(label: '💬 Open Chat', onTap: () {
                    onDismiss();
                    onOpenChat?.call(ChatMatch(
<<<<<<< HEAD
                      id: match.id, userId: match.dbId, name: match.name, initials: match.initials,
=======
                      id: match.id, name: match.name, initials: match.initials,
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
                      color: match.color, domain: match.domain,
                      lastMsg: 'You matched! Say hello 👋', time: 'just now', unread: 1,
                    ));
                  })),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class SwipeScreen extends StatefulWidget {
<<<<<<< HEAD
  final Function(ChatMatch)? onOpenChat;
  final bool isMentor;
  const SwipeScreen({super.key, this.onOpenChat, this.isMentor = false});
=======
  final List<Student> profiles;
  final Function(Student)? onMatch;
  final Function(ChatMatch)? onOpenChat;
  final bool isMentor;
  const SwipeScreen({super.key, required this.profiles, this.onMatch, this.onOpenChat, this.isMentor = false});
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
<<<<<<< HEAD
  String _filter   = 'All';
  bool   _browse   = false;
  List<Student> _allProfiles = [];
  List<Student> _queue = [];
  Student? _matchPop;
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadParticipants(); }

  Future<void> _loadParticipants() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final res = await http.get(
        Uri.parse('$baseUrl/users/participants'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body) as List;
        final profiles = data.map((u) => Student.fromApi(u as Map<String, dynamic>)).toList();
        setState(() { _allProfiles = profiles; _queue = List.from(_filtered); _loading = false; });
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Student> get _filtered =>
      _filter == 'All' ? _allProfiles : _allProfiles.where((p) => p.domain == _filter).toList();
=======
  String _filter = 'All';
  List<Student> _queue = [];
  Student? _matchPop;
  final _rng = Random();

  @override
  void initState() { super.initState(); _queue = List.from(widget.profiles); }

  List<Student> get _filtered =>
      _filter == 'All' ? widget.profiles : widget.profiles.where((p) => p.domain == _filter).toList();
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

  void _onFilterChanged(String f) => setState(() { _filter = f; _queue = List.from(_filtered); });

  void _handleSwipe(bool liked) {
    if (_queue.isEmpty) return;
    final Student cur = _queue.first;
<<<<<<< HEAD
    setState(() { _queue = _queue.skip(1).toList(); });
    if (liked && cur.dbId != null) _saveMatch(cur);
  }

  Future<void> _saveMatch(Student other) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final res = await http.post(
        Uri.parse('$baseUrl/matches'),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
        body: jsonEncode({'userId': other.dbId}),
      );
      if (res.statusCode == 200 && mounted) {
        setState(() => _matchPop = other);
      }
    } catch (_) {}
=======
    if (liked && _rng.nextDouble() > 0.35) {
      setState(() { _matchPop = cur; });
      widget.onMatch?.call(cur);
    }
    setState(() { _queue = _queue.skip(1).toList(); });
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.green1));
    return Stack(children: [
      Column(children: [
        // Mode toggle
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              _ModeBtn(label: '🃏 Swipe',      active: !_browse, onTap: () => setState(() => _browse = false)),
              _ModeBtn(label: '📋 Browse All', active:  _browse, onTap: () => setState(() => _browse = true)),
            ]),
          ),
        ),
        if (!_browse)
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: FilterBar(active: _filter, onChanged: _onFilterChanged)),
        Expanded(child: _browse
            ? _BrowseView(profiles: _allProfiles, filter: _filter, onFilterChanged: _onFilterChanged, onOpenChat: widget.onOpenChat)
            : (_queue.isEmpty ? _buildEmpty() : _buildStack())),
        if (!_browse && _queue.isNotEmpty) _buildButtons(),
        const SizedBox(height: 16),
      ]),
      if (_matchPop != null) MatchPopup(match: _matchPop!, isMentor: widget.isMentor, onDismiss: () => setState(() => _matchPop = null), onOpenChat: widget.onOpenChat),
=======
    return Stack(children: [
      Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: FilterBar(active: _filter, onChanged: _onFilterChanged)),
        Expanded(child: _queue.isEmpty ? _buildEmpty() : _buildStack()),
        if (_queue.isNotEmpty) _buildButtons(),
        const SizedBox(height: 16),
      ]),
      if (_matchPop != null) MatchPopup(match: _matchPop!, isMentor: widget.isMentor, onDismiss: () => setState(() => _matchPop = null)),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
    ]);
  }

  Widget _buildEmpty() => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Text('✨', style: TextStyle(fontSize: 44)),
    const SizedBox(height: 12),
    Text("You've seen everyone!", style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
    const SizedBox(height: 4),
    Text('Check back later for new profiles', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
    const SizedBox(height: 16),
<<<<<<< HEAD
    GradientButton(label: '↺ Start Over', onTap: _loadParticipants),
=======
    GradientButton(label: '↺ Start Over', onTap: () => setState(() => _queue = List.from(_filtered))),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  ]));

  Widget _buildStack() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Stack(clipBehavior: Clip.none, children: [
      if (_queue.length > 2) Positioned(left: 12, right: 12, top: 18,
        child: Container(height: 520, decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16)]))),
      if (_queue.length > 1) Positioned(left: 6, right: 6, top: 9,
        child: Container(height: 520, decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16)]))),
      SwipeCard(key: ValueKey(_queue.first.id), profile: _queue.first, onSwipe: _handleSwipe, isMentor: widget.isMentor),
    ]),
  );

  Widget _buildButtons() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      GestureDetector(onTap: () => _handleSwipe(false), child: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.redBg, border: Border.all(color: AppColors.redBorder, width: 2)),
        child: const Center(child: Text('✕', style: TextStyle(fontSize: 20, color: AppColors.red))),
      )),
      Text('${_queue.length} profile${_queue.length != 1 ? 's' : ''} left', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
      GestureDetector(onTap: () => _handleSwipe(true), child: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.greenBg, border: Border.all(color: AppColors.greenMid, width: 2)),
        child: const Center(child: Text('♥', style: TextStyle(fontSize: 20, color: AppColors.green2))),
      )),
    ]),
  );
}
<<<<<<< HEAD

// ── Mode toggle button ──
class _ModeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ModeBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          gradient: active ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
          color: active ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(label,
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: active ? Colors.white : AppColors.muted)),
        ),
      ),
    ),
  );
}

// ── Browse All Teams view ──
// ── Browse All Participants view ──
class _BrowseView extends StatefulWidget {
  final List<Student> profiles;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final Function(ChatMatch)? onOpenChat;
  const _BrowseView({required this.profiles, required this.filter, required this.onFilterChanged, this.onOpenChat});

  @override
  State<_BrowseView> createState() => _BrowseViewState();
}

class _BrowseViewState extends State<_BrowseView> {
  String _search = '';
  final _searchCtrl = TextEditingController();
  Set<String> _chattedIds = {};  // userIds with an accepted DM

  @override
  void initState() {
    super.initState();
    _fetchChattedIds();
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _fetchChattedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final res = await http.get(
        Uri.parse('$baseUrl/dm/accepted'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200 && mounted) {
        final list = jsonDecode(res.body) as List;
        setState(() {
          _chattedIds = list.map((m) => m['userId']?.toString() ?? '').toSet();
        });
      }
    } catch (_) {}
  }

  List<Student> get _filtered {
    var list = widget.filter == 'All'
        ? widget.profiles
        : widget.profiles.where((p) => p.domain == widget.filter).toList();
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((p) =>
        p.name.toLowerCase().contains(q) ||
        p.domain.toLowerCase().contains(q) ||
        p.bio.toLowerCase().contains(q) ||
        p.skills.any((s) => s.toLowerCase().contains(q))
      ).toList();
    }
    return list;
  }

  void _openCard(Student p) {
    final alreadyChatted = p.dbId != null && _chattedIds.contains(p.dbId);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ParticipantCardSheet(
        profile: p,
        onOpenChat: widget.onOpenChat,
        alreadyChatted: alreadyChatted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: FilterBar(active: widget.filter, onChanged: widget.onFilterChanged),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _search = v),
          style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text),
          decoration: InputDecoration(
            hintText: 'Search by name, domain, skills…',
            hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
            prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.muted),
            suffixIcon: _search.isNotEmpty
                ? GestureDetector(
                    onTap: () { _searchCtrl.clear(); setState(() => _search = ''); },
                    child: const Icon(Icons.close_rounded, size: 16, color: AppColors.muted))
                : null,
            filled: true, fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
          ),
        ),
      ),
      // Count + hint
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(children: [
          Text('${list.length} participant${list.length != 1 ? 's' : ''}',
              style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('Tap to view profile', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
        ]),
      ),
      // Table header
      Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          const SizedBox(width: 36),
          const SizedBox(width: 10),
          Expanded(flex: 3, child: Text('PARTICIPANT', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 1.2))),
          Expanded(flex: 2, child: Text('DOMAIN', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 1.2))),
          SizedBox(width: 52, child: Center(child: Text('LEVEL', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 1.2)))),
        ]),
      ),
      // Rows
      Expanded(
        child: list.isEmpty
            ? Center(child: Text('No participants found', style: GoogleFonts.dmSans(color: AppColors.muted)))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: list.length,
                itemBuilder: (context, i) => _ParticipantRow(
                  profile: list[i],
                  isLast: i == list.length - 1,
                  alreadyChatted: list[i].dbId != null && _chattedIds.contains(list[i].dbId),
                  onTap: () => _openCard(list[i]),
                ),
              ),
      ),
    ]);
  }
}

// ── Table row ──
class _ParticipantRow extends StatelessWidget {
  final Student profile;
  final bool isLast;
  final bool alreadyChatted;
  final VoidCallback onTap;
  const _ParticipantRow({required this.profile, required this.isLast, required this.onTap, this.alreadyChatted = false});

  @override
  Widget build(BuildContext context) {
    final dc = AppColors.domainColor(profile.domain);
    final expColor = profile.experience == 'Advanced'
        ? AppColors.green2
        : profile.experience == 'Intermediate'
            ? AppColors.blue2
            : AppColors.muted;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border(
            left:   BorderSide(color: AppColors.border),
            right:  BorderSide(color: AppColors.border),
            bottom: BorderSide(color: AppColors.border),
          ),
          borderRadius: isLast ? const BorderRadius.vertical(bottom: Radius.circular(12)) : BorderRadius.zero,
        ),
        child: Row(children: [
          AppAvatar(initials: profile.initials, color: dc, size: 36),
          const SizedBox(width: 10),
          Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(profile.name,
                  style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (alreadyChatted) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.blueBg, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.blueMid)),
                  child: Text('💬', style: const TextStyle(fontSize: 9)),
                ),
              ],
            ]),
            if (profile.skills.isNotEmpty)
              Text(profile.skills.take(2).join(' · '),
                  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          Expanded(flex: 2, child: profile.domain.isNotEmpty
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(color: dc.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                  child: Text(profile.domain,
                      style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: dc),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                )
              : const SizedBox()),
          SizedBox(
            width: 52,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(profile.experience.isNotEmpty ? profile.experience[0] : '–',
                  style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: expColor)),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.muted),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ── Participant profile bottom sheet ──
class _ParticipantCardSheet extends StatefulWidget {
  final Student profile;
  final Function(ChatMatch)? onOpenChat;
  final bool alreadyChatted;
  const _ParticipantCardSheet({required this.profile, this.onOpenChat, this.alreadyChatted = false});

  @override
  State<_ParticipantCardSheet> createState() => _ParticipantCardSheetState();
}

class _ParticipantCardSheetState extends State<_ParticipantCardSheet> {
  bool _chatLoading = false;

  void _navigateToChat() {
    Navigator.pop(context);
    widget.onOpenChat?.call(ChatMatch(
      id:       widget.profile.id,
      userId:   widget.profile.dbId,
      name:     widget.profile.name,
      initials: widget.profile.initials,
      color:    widget.profile.color,
      domain:   widget.profile.domain,
      lastMsg:  '',
      time:     '',
      unread:   0,
    ));
  }

  Future<void> _startChat() async {
    if (widget.profile.dbId == null) return;
    // If a DM already exists, go straight to chat without re-POSTing
    if (widget.alreadyChatted) { _navigateToChat(); return; }
    setState(() => _chatLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      await http.post(
        Uri.parse('$baseUrl/matches'),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
        body: jsonEncode({'userId': widget.profile.dbId}),
      );
    } catch (_) {}
    if (!mounted) return;
    setState(() => _chatLoading = false);
    _navigateToChat();
  }

  @override
  Widget build(BuildContext context) {
    final p  = widget.profile;
    final dc = AppColors.domainColor(p.domain);
    final expColor = p.experience == 'Advanced'
        ? AppColors.green2
        : p.experience == 'Intermediate'
            ? AppColors.blue2
            : AppColors.muted;

    return DraggableScrollableSheet(
      initialChildSize: 0.80,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
          ),
          Expanded(
            child: ListView(controller: ctrl, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 4))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(height: 5, decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue1]),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  )),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        AppAvatar(initials: p.initials, color: dc, size: 60),
                        const SizedBox(width: 13),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
                          const SizedBox(height: 2),
                          Text(p.domain, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                          const SizedBox(height: 4),
                          Text('● ${p.experience}', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 11, color: expColor)),
                        ])),
                        DomainPill(label: p.domain, color: dc),
                      ]),
                      const SizedBox(height: 13),
                      Text(p.bio, style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFF334155), height: 1.65)),
                      const SizedBox(height: 13),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.bg, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('PROJECT IDEA', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 10, color: AppColors.muted, letterSpacing: 2)),
                          const SizedBox(height: 3),
                          Text(p.project, style: GoogleFonts.dmSans(fontWeight: FontWeight.w500, fontSize: 13, color: AppColors.text)),
                        ]),
                      ),
                      const SizedBox(height: 13),
                      Wrap(spacing: 5, runSpacing: 5, children: p.skills.map((s) => SkillChip(label: s)).toList()),
                      const SizedBox(height: 13),
                      Wrap(spacing: 7, runSpacing: 5, children: [
                        _LinkBadge(label: '⌥ github/${p.github}',     bg: AppColors.bg,     textColor: AppColors.muted, borderColor: AppColors.border),
                        _LinkBadge(label: 'in linkedin/${p.linkedin}', bg: AppColors.blueBg, textColor: AppColors.blue2, borderColor: AppColors.blueMid),
                      ]),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              // Chat button
              if (widget.onOpenChat != null)
                GestureDetector(
                  onTap: _chatLoading ? null : _startChat,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
                    ),
                    child: Center(
                      child: _chatLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(widget.alreadyChatted ? '💬 Continue Chat with ${p.name.split(' ').first}' : '💬 Start Chat with ${p.name.split(' ').first}',
                              style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ]),
          ),
        ]),
      ),
    );
  }
}
=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
