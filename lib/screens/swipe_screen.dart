import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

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
                Text(isMentor ? 'Request Sent!' : "It's a Match!", style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 28, color: AppColors.text)),
                const SizedBox(height: 8),
                Text(
                  isMentor ? 'Your request was sent to ${match.name}' : 'You and ${match.name} both want to collaborate!',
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
                      id: match.id, name: match.name, initials: match.initials,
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
  final List<Student> profiles;
  final Function(Student)? onMatch;
  final Function(ChatMatch)? onOpenChat;
  final bool isMentor;
  const SwipeScreen({super.key, required this.profiles, this.onMatch, this.onOpenChat, this.isMentor = false});
  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  String _filter = 'All';
  List<Student> _queue = [];
  Student? _matchPop;
  final _rng = Random();

  @override
  void initState() { super.initState(); _queue = List.from(widget.profiles); }

  List<Student> get _filtered =>
      _filter == 'All' ? widget.profiles : widget.profiles.where((p) => p.domain == _filter).toList();

  void _onFilterChanged(String f) => setState(() { _filter = f; _queue = List.from(_filtered); });

  void _handleSwipe(bool liked) {
    if (_queue.isEmpty) return;
    final Student cur = _queue.first;
    if (liked && _rng.nextDouble() > 0.35) {
      setState(() { _matchPop = cur; });
      widget.onMatch?.call(cur);
    }
    setState(() { _queue = _queue.skip(1).toList(); });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: FilterBar(active: _filter, onChanged: _onFilterChanged)),
        Expanded(child: _queue.isEmpty ? _buildEmpty() : _buildStack()),
        if (_queue.isNotEmpty) _buildButtons(),
        const SizedBox(height: 16),
      ]),
      if (_matchPop != null) MatchPopup(match: _matchPop!, isMentor: widget.isMentor, onDismiss: () => setState(() => _matchPop = null)),
    ]);
  }

  Widget _buildEmpty() => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Text('✨', style: TextStyle(fontSize: 44)),
    const SizedBox(height: 12),
    Text("You've seen everyone!", style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
    const SizedBox(height: 4),
    Text('Check back later for new profiles', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
    const SizedBox(height: 16),
    GradientButton(label: '↺ Start Over', onTap: () => setState(() => _queue = List.from(_filtered))),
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
