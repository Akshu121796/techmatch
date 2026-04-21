import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../main.dart' show baseUrl;

class TeamChatScreen extends StatefulWidget {
  final String teamId;
  final String token;
  final String teamName;
  const TeamChatScreen({super.key, required this.teamId, required this.token, required this.teamName});
  @override
  State<TeamChatScreen> createState() => _TeamChatScreenState();
}

class _TeamChatScreenState extends State<TeamChatScreen> {
  final _msgCtrl    = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<dynamic> _messages = [];
  String? _userId;
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('userId');
    await _fetchMessages();
    // Poll every 5 seconds for new messages
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchMessages());
  }

  Future<void> _fetchMessages() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/teams/${widget.teamId}/messages'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      if (res.statusCode == 200) {
        setState(() { _messages = jsonDecode(res.body); _loading = false; });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/teams/${widget.teamId}/messages'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${widget.token}'},
        body: jsonEncode({'text': text}),
      );
      if (res.statusCode == 200) await _fetchMessages();
    } catch (_) {}
  }

  @override
  void dispose() { _timer?.cancel(); _msgCtrl.dispose(); _scrollCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.teamName, style: GoogleFonts.outfit(
              fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
          Text('Team Chat', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.green2)),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2]))),
        ),
      ),
      body: Column(children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.green1))
              : _messages.isEmpty
                  ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('💬', style: TextStyle(fontSize: 36)),
                      const SizedBox(height: 8),
                      Text('No messages yet', style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
                      Text('Say hello to your team!', style: GoogleFonts.dmSans(
                          fontSize: 13, color: AppColors.muted)),
                    ]))
                  : ListView.separated(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final m = _messages[i];
                        final isMe = m['sender'] == _userId ||
                            (m['sender'] is Map && m['sender']['_id'] == _userId);
                        return Column(
                          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            if (!isMe) Padding(
                              padding: const EdgeInsets.only(left: 4, bottom: 3),
                              child: Text(m['senderName'] ?? 'Member',
                                  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted,
                                      fontWeight: FontWeight.w600)),
                            ),
                            Container(
                              constraints: BoxConstraints(
                                  maxWidth: MediaQuery.of(context).size.width * 0.72),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: isMe ? const LinearGradient(
                                    colors: [AppColors.green1, AppColors.blue2]) : null,
                                color: isMe ? null : AppColors.card,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                                  bottomRight: Radius.circular(isMe ? 4 : 16),
                                ),
                                border: isMe ? null : Border.all(color: AppColors.border),
                                boxShadow: [BoxShadow(
                                    color: (isMe ? AppColors.green1 : Colors.black)
                                        .withOpacity(isMe ? 0.25 : 0.06),
                                    blurRadius: 8, offset: const Offset(0, 2))],
                              ),
                              child: Text(m['text'] ?? '',
                                  style: GoogleFonts.dmSans(fontSize: 13.5, height: 1.5,
                                      color: isMe ? Colors.white : AppColors.text)),
                            ),
                          ],
                        );
                      },
                    ),
        ),

        // Input bar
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
                controller: _msgCtrl,
                onSubmitted: (_) => _send(),
                style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Message the team…',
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
                  boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.3),
                      blurRadius: 10, offset: const Offset(0, 3))],
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}