import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class ChatsScreen extends StatefulWidget {
  final List<ChatMatch> matches;
  final ChatMatch? initialMatch;
  const ChatsScreen({super.key, required this.matches, this.initialMatch});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  ChatMatch? _active;

  @override
  void initState() {
    super.initState();
    _active = widget.initialMatch ?? (widget.matches.isNotEmpty ? widget.matches.first : null);
  }

  @override
  void didUpdateWidget(ChatsScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialMatch != null && widget.initialMatch?.id != _active?.id) {
      setState(() => _active = widget.initialMatch);
    } else if (_active == null && widget.matches.isNotEmpty) {
      setState(() => _active = widget.matches.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.matches.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('💬', style: TextStyle(fontSize: 36)),
        const SizedBox(height: 8),
        Text('No matches yet', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
        const SizedBox(height: 4),
        Text('Swipe right to start matching!', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
      ]));
    }

    return Column(
      children: [
        // Match list at top (horizontal scroll)
        Container(
          height: 90,
          color: AppColors.card,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            scrollDirection: Axis.horizontal,
            itemCount: widget.matches.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (_, i) {
              final m = widget.matches[i];
              final isActive = _active?.id == m.id;
              return GestureDetector(
                onTap: () => setState(() => _active = m),
                child: Column(children: [
                  Stack(children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: isActive ? AppColors.green1 : Colors.transparent, width: 2.5),
                      ),
                      child: AppAvatar(initials: m.initials, color: m.color, size: 48),
                    ),
                    if (m.unread > 0) Positioned(
                      top: 0, right: 0,
                      child: Container(
                        width: 16, height: 16,
                        decoration: BoxDecoration(color: AppColors.red, shape: BoxShape.circle,
                          border: Border.all(color: AppColors.card, width: 1.5)),
                        child: Center(child: Text('${m.unread}', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700))),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(m.name.split(' ').first, style: GoogleFonts.dmSans(
                    fontSize: 11, fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                    color: isActive ? AppColors.green2 : AppColors.muted,
                  )),
                ]),
              );
            },
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        // Chat pane
        if (_active != null) Expanded(child: _ChatPane(match: _active!)),
      ],
    );
  }
}

class _ChatPane extends StatefulWidget {
  final ChatMatch match;
  const _ChatPane({required this.match});

  @override
  State<_ChatPane> createState() => _ChatPaneState();
}

class _ChatPaneState extends State<_ChatPane> {
  final _scrollCtrl = ScrollController();
  final _textCtrl = TextEditingController();
  List<ChatMessage> _msgs = [
    ChatMessage(fromMe: false, text: 'Hey! Loved your project idea 🚀'),
    ChatMessage(fromMe: true, text: "Thanks! I think your skills complement mine really well"),
    ChatMessage(fromMe: false, text: 'Totally! Should we pair up for SIH?'),
  ];

  void _send() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() { _msgs = [..._msgs, ChatMessage(fromMe: true, text: text)]; });
    _textCtrl.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() { _msgs = [..._msgs, ChatMessage(fromMe: false, text: "Sounds great! Let's sync up soon 🚀")]; });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dc = AppColors.domainColor(widget.match.domain);
    return Column(children: [
      // Chat header
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: AppColors.card,
        child: Row(children: [
          AppAvatar(initials: widget.match.initials, color: widget.match.color, size: 40),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.match.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.text)),
            Text('● Online', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.green2)),
          ])),
          DomainPill(label: widget.match.domain, color: dc),
        ]),
      ),
      const Divider(height: 1, color: AppColors.border),
      // Messages
      Expanded(
        child: ListView.separated(
          controller: _scrollCtrl,
          padding: const EdgeInsets.all(16),
          itemCount: _msgs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final m = _msgs[i];
            return Align(
              alignment: m.fromMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.65),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: m.fromMe ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
                  color: m.fromMe ? null : AppColors.card,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(m.fromMe ? 16 : 4),
                    bottomRight: Radius.circular(m.fromMe ? 4 : 16),
                  ),
                  border: m.fromMe ? null : Border.all(color: AppColors.border),
                  boxShadow: [BoxShadow(color: (m.fromMe ? AppColors.green1 : Colors.black).withOpacity(m.fromMe ? 0.27 : 0.07), blurRadius: 12, offset: const Offset(0, 2))],
                ),
                child: Text(m.text, style: GoogleFonts.dmSans(fontSize: 13.5, height: 1.55, color: m.fromMe ? Colors.white : AppColors.text)),
              ),
            );
          },
        ),
      ),
      // Input
      Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(color: AppColors.card, border: Border(top: BorderSide(color: AppColors.border))),
        child: Row(children: [
          Expanded(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: AppColors.bg, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
            child: TextField(
              controller: _textCtrl,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(border: InputBorder.none, hintText: 'Type a message…',
                hintStyle: GoogleFonts.dmSans(color: AppColors.muted, fontSize: 13.5)),
              style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
            ),
          )),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _send,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('→', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    ]);
  }
}
