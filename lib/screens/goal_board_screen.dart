import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../main.dart' show baseUrl;

class GoalBoardScreen extends StatefulWidget {
  final String teamId;
  final String myId;
  final bool canDelete; // leader or mentor
  final bool canAdd;   // mentor only
  const GoalBoardScreen({
    super.key,
    required this.teamId,
    required this.myId,
    required this.canDelete,
    this.canAdd = false,
  });

  @override
  State<GoalBoardScreen> createState() => _GoalBoardScreenState();
}

class _GoalBoardScreenState extends State<GoalBoardScreen> {
  List<Map<String, dynamic>> _goals = [];
  bool _loading = true;
  String _token = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';
    _fetch();
  }

  Future<Map<String, String>> get _headers =>
      Future.value({'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'});

  Future<void> _fetch() async {
    if (mounted) setState(() => _loading = true);
    try {
      final h = await _headers;
      final res = await http.get(Uri.parse('$baseUrl/teams/${widget.teamId}/goals'), headers: h);
      if (res.statusCode == 200 && mounted) {
        setState(() => _goals = List<Map<String, dynamic>>.from(jsonDecode(res.body)));
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggleGoal(String goalId) async {
    // Optimistic update
    setState(() {
      final idx = _goals.indexWhere((g) => g['_id'] == goalId);
      if (idx >= 0) {
        final current = _goals[idx]['completed'] as bool? ?? false;
        _goals[idx]['completed'] = !current;
      }
    });
    try {
      final h = await _headers;
      final res = await http.patch(
        Uri.parse('$baseUrl/teams/${widget.teamId}/goals/$goalId/toggle'),
        headers: h,
      );
      if (res.statusCode == 200 && mounted) {
        final updated = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          final idx = _goals.indexWhere((g) => g['_id'] == goalId);
          if (idx >= 0) _goals[idx] = updated;
        });
      }
    } catch (_) { _fetch(); }
  }

  Future<void> _deleteGoal(String goalId) async {
    try {
      final h = await _headers;
      await http.delete(Uri.parse('$baseUrl/teams/${widget.teamId}/goals/$goalId'), headers: h);
      _fetch();
    } catch (_) {}
  }

  Future<void> _toggleMilestone(String goalId, String milestoneId) async {
    // Optimistic update
    setState(() {
      final g = _goals.firstWhere((g) => g['_id'] == goalId, orElse: () => {});
      if (g.isEmpty) return;
      final ms = (g['milestones'] as List).firstWhere(
          (m) => m['_id'] == milestoneId, orElse: () => null);
      if (ms != null) ms['completed'] = !(ms['completed'] as bool? ?? false);
    });
    try {
      final h = await _headers;
      final res = await http.patch(
        Uri.parse('$baseUrl/teams/${widget.teamId}/goals/$goalId/milestones/$milestoneId/toggle'),
        headers: h,
      );
      if (res.statusCode == 200 && mounted) {
        final updated = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          final idx = _goals.indexWhere((g) => g['_id'] == goalId);
          if (idx >= 0) _goals[idx] = updated;
        });
      }
    } catch (_) { _fetch(); }
  }

  Future<void> _deleteMilestone(String goalId, String milestoneId) async {
    try {
      final h = await _headers;
      final res = await http.delete(
        Uri.parse('$baseUrl/teams/${widget.teamId}/goals/$goalId/milestones/$milestoneId'),
        headers: h,
      );
      if (res.statusCode == 200 && mounted) {
        final updated = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          final idx = _goals.indexWhere((g) => g['_id'] == goalId);
          if (idx >= 0) _goals[idx] = updated;
        });
      }
    } catch (_) {}
  }

  Future<void> _uploadAttachment(String goalId) async {
    FilePickerResult? result;
    result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.first;
    final filePath = picked.path;
    if (filePath == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please pick a file from device storage, not cloud.'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
          const SizedBox(width: 12),
          Text('Uploading ${picked.name}…', style: GoogleFonts.dmSans(fontSize: 13)),
        ]),
        duration: const Duration(seconds: 30),
        backgroundColor: AppColors.card,
      ),
    );
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/teams/${widget.teamId}/goals/$goalId/attachments'),
      )
        ..headers['Authorization'] = 'Bearer $_token'
        ..files.add(await http.MultipartFile.fromPath('file', filePath, filename: picked.name));
      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      if (res.statusCode == 200) {
        final updated = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          final idx = _goals.indexWhere((g) => g['_id'] == goalId);
          if (idx >= 0) _goals[idx] = updated;
        });
      } else {
        final body = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(body['message'] ?? 'Upload failed'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Upload error: $e'),
          backgroundColor: AppColors.red,
        ));
      }
    }
  }

  Future<void> _deleteAttachment(String goalId, String attachmentId) async {
    try {
      final h = await _headers;
      final res = await http.delete(
        Uri.parse('$baseUrl/teams/${widget.teamId}/goals/$goalId/attachments/$attachmentId'),
        headers: h,
      );
      if (res.statusCode == 200 && mounted) {
        final updated = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          final idx = _goals.indexWhere((g) => g['_id'] == goalId);
          if (idx >= 0) _goals[idx] = updated;
        });
      }
    } catch (_) {}
  }

  Future<void> _addMilestone(String goalId, String text) async {
    try {
      final h = await _headers;
      final res = await http.post(
        Uri.parse('$baseUrl/teams/${widget.teamId}/goals/$goalId/milestones'),
        headers: h,
        body: jsonEncode({'text': text}),
      );
      if (res.statusCode == 200 && mounted) {
        final updated = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          final idx = _goals.indexWhere((g) => g['_id'] == goalId);
          if (idx >= 0) _goals[idx] = updated;
        });
      }
    } catch (_) {}
  }

  void _showAddGoalSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddGoalSheet(),
    );
    if (result == null || !mounted) return;
    try {
      final h = await _headers;
      final res = await http.post(
        Uri.parse('$baseUrl/teams/${widget.teamId}/goals'),
        headers: h,
        body: jsonEncode(result),
      );
      if (res.statusCode == 201 && mounted) {
        await _fetch();
      }
    } catch (_) {}
  }

  void _showAddMilestoneDialog(String goalId) async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Add Milestone', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
          decoration: InputDecoration(
            hintText: 'e.g. Submit resume to 3 companies',
            hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
            filled: true, fillColor: AppColors.bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.dmSans(color: AppColors.muted))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text('Add', style: GoogleFonts.dmSans(color: AppColors.green2, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (text != null && text.isNotEmpty) _addMilestone(goalId, text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Text('Goal Board', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2]))),
        ),
      ),
      floatingActionButton: widget.canAdd
          ? FloatingActionButton.extended(
              onPressed: _showAddGoalSheet,
              backgroundColor: AppColors.green1,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text('Add Goal', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.green1))
          : RefreshIndicator(
              color: AppColors.green1,
              onRefresh: _fetch,
              child: _goals.isEmpty
                  ? ListView(children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                      Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text('🎯', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text('No goals yet', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
                        const SizedBox(height: 6),
                        Text(widget.canAdd ? 'Tap + Add Goal to set your first goal' : 'Your mentor will add goals here', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
                      ])),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _goals.length,
                      itemBuilder: (_, i) => _GoalCard(
                        goal: _goals[i],
                        canDelete: widget.canDelete,
                        onDelete: () => _deleteGoal(_goals[i]['_id'] as String),
                        onToggleGoal: () => _toggleGoal(_goals[i]['_id'] as String),
                        onToggle: (mId) => _toggleMilestone(_goals[i]['_id'] as String, mId),
                        onDeleteMilestone: (mId) => _deleteMilestone(_goals[i]['_id'] as String, mId),
                        onAddMilestone: () => _showAddMilestoneDialog(_goals[i]['_id'] as String),
                        onUploadAttachment: () => _uploadAttachment(_goals[i]['_id'] as String),
                        onDeleteAttachment: (aId) => _deleteAttachment(_goals[i]['_id'] as String, aId),
                      ),
                    ),
            ),
    );
  }
}

// ── Goal card ─────────────────────────────────────────────────────────────────

class _GoalCard extends StatelessWidget {
  final Map<String, dynamic> goal;
  final bool canDelete;
  final VoidCallback onDelete;
  final VoidCallback onToggleGoal;
  final void Function(String milestoneId) onToggle;
  final void Function(String milestoneId) onDeleteMilestone;
  final VoidCallback onAddMilestone;
  final VoidCallback onUploadAttachment;
  final void Function(String attachmentId) onDeleteAttachment;

  const _GoalCard({
    required this.goal,
    required this.canDelete,
    required this.onDelete,
    required this.onToggleGoal,
    required this.onToggle,
    required this.onDeleteMilestone,
    required this.onAddMilestone,
    required this.onUploadAttachment,
    required this.onDeleteAttachment,
  });

  String? _deadlineLabel() {
    final d = goal['deadline'];
    if (d == null) return null;
    try {
      final dt = DateTime.parse(d.toString()).toLocal();
      const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${mo[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) { return null; }
  }

  Color _deadlineColor() {
    final d = goal['deadline'];
    if (d == null) return AppColors.muted;
    try {
      final dt = DateTime.parse(d.toString()).toLocal();
      final diff = dt.difference(DateTime.now());
      if (diff.isNegative) return AppColors.red;
      if (diff.inDays <= 7) return AppColors.amber;
      return AppColors.green2;
    } catch (_) { return AppColors.muted; }
  }

  @override
  Widget build(BuildContext context) {
    final milestones   = List<dynamic>.from(goal['milestones'] ?? []);
    final total        = milestones.length;
    final done         = milestones.where((m) => m['completed'] == true).length;
    final progress     = total == 0 ? 0.0 : done / total;
    final deadlineStr  = _deadlineLabel();
    final dlColor      = _deadlineColor();
    final goalDone     = goal['completed'] as bool? ?? false;
    final milestoneDone = total > 0 && done == total;
    final allDone      = goalDone || milestoneDone;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: allDone ? AppColors.greenMid : AppColors.border, width: allDone ? 1.5 : 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Goal-level checkbox
            GestureDetector(
              onTap: onToggleGoal,
              child: Padding(
                padding: const EdgeInsets.only(top: 1, right: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22, height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: goalDone
                        ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2])
                        : null,
                    color: goalDone ? null : Colors.transparent,
                    border: goalDone ? null : Border.all(color: AppColors.border, width: 1.8),
                  ),
                  child: goalDone
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                      : null,
                ),
              ),
            ),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(goal['title'] as String? ?? '',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: allDone ? AppColors.green2 : AppColors.text,
                      decoration: allDone ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.green2)),
              if (deadlineStr != null) ...[
                const SizedBox(height: 5),
                Row(children: [
                  Icon(Icons.calendar_today_outlined, size: 11, color: dlColor),
                  const SizedBox(width: 4),
                  Text(deadlineStr, style: GoogleFonts.dmSans(fontSize: 11, color: dlColor, fontWeight: FontWeight.w600)),
                ]),
              ],
            ])),
            if (canDelete)
              GestureDetector(
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.muted),
                ),
              ),
          ]),
        ),

        // Progress bar
        if (total > 0) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Progress', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600)),
                Text('$done / $total', style: GoogleFonts.dmSans(fontSize: 11, color: allDone ? AppColors.green2 : AppColors.muted, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(allDone ? AppColors.green2 : AppColors.green1),
                  minHeight: 6,
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
        ],

        // Milestones
        if (milestones.isNotEmpty)
          ...milestones.map((m) {
            final id        = m['_id'] as String? ?? '';
            final text      = m['text'] as String? ?? '';
            final completed = m['completed'] as bool? ?? false;
            return _MilestoneRow(
              id: id,
              text: text,
              completed: completed,
              onToggle: () => onToggle(id),
              onDelete: () => onDeleteMilestone(id),
            );
          }),

        // Add milestone button
        GestureDetector(
          onTap: onAddMilestone,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
            child: Row(children: [
              const Icon(Icons.add_circle_outline_rounded, size: 16, color: AppColors.green1),
              const SizedBox(width: 6),
              Text('Add milestone', style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.green2, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),

        // Attachments section
        _AttachmentsSection(
          attachments: List<dynamic>.from(goal['attachments'] ?? []),
          goalId: goal['_id'] as String? ?? '',
          onUpload: onUploadAttachment,
          onDelete: onDeleteAttachment,
        ),
      ]),
    );
  }
}

// ── Attachments section ───────────────────────────────────────────────────────

class _AttachmentsSection extends StatelessWidget {
  final List<dynamic> attachments;
  final String goalId;
  final VoidCallback onUpload;
  final void Function(String attachmentId) onDelete;

  const _AttachmentsSection({
    required this.attachments,
    required this.goalId,
    required this.onUpload,
    required this.onDelete,
  });

  IconData _iconFor(String? mime) {
    if (mime == null) return Icons.insert_drive_file_outlined;
    if (mime.startsWith('image/')) return Icons.image_outlined;
    if (mime.contains('pdf')) return Icons.picture_as_pdf_outlined;
    if (mime.contains('word') || mime.contains('document')) return Icons.description_outlined;
    if (mime.contains('sheet') || mime.contains('excel')) return Icons.table_chart_outlined;
    if (mime.contains('presentation') || mime.contains('powerpoint')) return Icons.slideshow_outlined;
    return Icons.insert_drive_file_outlined;
  }

  Future<void> _open(String filename) async {
    final url = Uri.parse('$baseUrl/uploads/$filename');
    if (await canLaunchUrl(url)) launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 16, 14),
        child: GestureDetector(
          onTap: onUpload,
          child: Row(children: [
            const Icon(Icons.attach_file_rounded, size: 15, color: AppColors.muted),
            const SizedBox(width: 6),
            Text('Attach document', style: GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.muted, fontWeight: FontWeight.w500)),
          ]),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Divider(height: 1, color: AppColors.border),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Row(children: [
          const Icon(Icons.attach_file_rounded, size: 13, color: AppColors.muted),
          const SizedBox(width: 4),
          Text('Attachments', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w700)),
          const Spacer(),
          GestureDetector(
            onTap: onUpload,
            child: Row(children: [
              const Icon(Icons.add_rounded, size: 13, color: AppColors.green2),
              Text('Add', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.green2, fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
      ),
      ...attachments.map((a) {
        final id       = a['_id'] as String? ?? '';
        final name     = a['name'] as String? ?? 'File';
        final filename = a['filename'] as String? ?? '';
        final mime     = a['mimetype'] as String?;
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
          child: Row(children: [
            Icon(_iconFor(mime), size: 15, color: AppColors.blue2),
            const SizedBox(width: 6),
            Expanded(
              child: GestureDetector(
                onTap: () => _open(filename),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 12.5,
                    color: AppColors.blue2,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.blue2,
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => onDelete(id),
              child: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.close_rounded, size: 14, color: AppColors.muted),
              ),
            ),
          ]),
        );
      }),
      const SizedBox(height: 10),
    ]);
  }
}

// ── Milestone row ─────────────────────────────────────────────────────────────

class _MilestoneRow extends StatelessWidget {
  final String id;
  final String text;
  final bool completed;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _MilestoneRow({
    required this.id,
    required this.text,
    required this.completed,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: completed
                  ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2])
                  : null,
              color: completed ? null : Colors.transparent,
              border: completed ? null : Border.all(color: AppColors.border, width: 1.5),
            ),
            child: completed
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.dmSans(
                fontSize: 13.5,
                color: completed ? AppColors.muted : AppColors.text,
                decoration: completed ? TextDecoration.lineThrough : null,
                decorationColor: AppColors.muted,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(Icons.close_rounded, size: 14, color: AppColors.muted),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Add Goal bottom sheet ─────────────────────────────────────────────────────

class _AddGoalSheet extends StatefulWidget {
  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  final _titleCtrl     = TextEditingController();
  final _milestoneCtrl = TextEditingController();
  final List<String>   _milestones = [];
  DateTime? _deadline;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _milestoneCtrl.dispose();
    super.dispose();
  }

  void _addMilestone() {
    final t = _milestoneCtrl.text.trim();
    if (t.isEmpty || _milestones.contains(t)) return;
    setState(() => _milestones.add(t));
    _milestoneCtrl.clear();
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.green1)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  String _fmtDate(DateTime d) {
    const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${mo[d.month - 1]} ${d.day}, ${d.year}';
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Enter a goal title'), backgroundColor: AppColors.red));
      return;
    }
    Navigator.pop(context, {
      'title':      title,
      'deadline':   _deadline?.toIso8601String(),
      'milestones': _milestones,
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text('New Goal', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.text)),
          const SizedBox(height: 18),

          _lbl('Goal Title *'),
          const SizedBox(height: 6),
          TextField(
            controller: _titleCtrl,
            autofocus: true,
            style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
            decoration: _fieldDeco('e.g. Land an internship by June'),
          ),
          const SizedBox(height: 16),

          _lbl('Deadline (optional)'),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickDeadline,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _deadline != null ? AppColors.green1 : AppColors.border,
                    width: _deadline != null ? 1.5 : 1),
              ),
              child: Row(children: [
                Icon(Icons.calendar_today_outlined, size: 16,
                    color: _deadline != null ? AppColors.green2 : AppColors.muted),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  _deadline != null ? _fmtDate(_deadline!) : 'Pick a deadline',
                  style: GoogleFonts.dmSans(fontSize: 14,
                      color: _deadline != null ? AppColors.text : AppColors.muted),
                )),
                if (_deadline != null)
                  GestureDetector(
                    onTap: () => setState(() => _deadline = null),
                    child: const Icon(Icons.close_rounded, size: 16, color: AppColors.muted),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          _lbl('Milestones (optional)'),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: TextField(
              controller: _milestoneCtrl,
              onSubmitted: (_) => _addMilestone(),
              style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
              decoration: _fieldDeco('e.g. Complete DSA sheet'),
            )),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _addMilestone,
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 18),
              ),
            ),
          ]),
          if (_milestones.isNotEmpty) ...[
            const SizedBox(height: 10),
            ..._milestones.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Container(
                  width: 18, height: 18,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border, width: 1.5)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(e.value, style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.text))),
                GestureDetector(
                  onTap: () => setState(() => _milestones.removeAt(e.key)),
                  child: const Icon(Icons.close_rounded, size: 14, color: AppColors.muted),
                ),
              ]),
            )),
          ],
          const SizedBox(height: 28),

          GestureDetector(
            onTap: _submit,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppColors.green1.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 4))],
              ),
              child: Center(child: Text('Create Goal',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white))),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _lbl(String t) => Text(t,
      style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppColors.muted));

  InputDecoration _fieldDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted),
    filled: true, fillColor: AppColors.bg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
  );
}
