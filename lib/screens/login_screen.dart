<<<<<<< HEAD
=======
//const String _baseUrl = 'http://desktop-g7r83ta:5000';
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import 'signup_screen.dart';
<<<<<<< HEAD
import 'admin_dashboard_screen.dart';
import '../main.dart' show baseUrl;
=======

// Change to your server IP when running on a real device
// For emulator use 10.0.2.2, for real device use your PC's local IP
const String _baseUrl = 'http://desktop-g7r83ta:5000';
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

// ── Role selection page ──
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _candidateExpanded;

  void _goToCredentials(BuildContext ctx, {required bool isMentor, required bool isAdmin}) {
    Navigator.push(ctx, MaterialPageRoute(
      builder: (_) => SignInScreen(isMentor: isMentor, isAdmin: isAdmin),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 32),

            // Logo
            Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(child: Text('⚡', style: TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('TechMatch', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 28, color: AppColors.text)),
                Text('Find. Connect. Build.', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
              ]),
            ]),
            const SizedBox(height: 40),

            // Hero banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.greenBg, AppColors.blueBg],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.greenMid),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Welcome back 👋', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.text)),
                const SizedBox(height: 6),
                Text('Choose your role to continue', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(height: 32),

            Text('I am a…', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
            const SizedBox(height: 16),

            // Admin
            _RoleCard(
              icon: '🛡️',
              title: 'Admin',
              subtitle: 'Manage platform, users & settings',
              color: const Color(0xFF6366F1),
              onTap: () => _goToCredentials(context, isMentor: false, isAdmin: true),
            ),
            const SizedBox(height: 12),

            // Candidate expandable
            _ExpandableRoleCard(
              icon: '🎓',
              title: 'Candidate',
              subtitle: 'Participant or Mentor',
              color: AppColors.green1,
              isExpanded: _candidateExpanded == 'candidate',
              onTap: () => setState(() =>
                  _candidateExpanded = _candidateExpanded == 'candidate' ? null : 'candidate'),
              children: [
                _SubRoleBtn(
                  icon: '🤝',
                  label: 'Participant',
                  subtitle: 'Find teammates & mentors',
                  onTap: () => _goToCredentials(context, isMentor: false, isAdmin: false),
                ),
                const SizedBox(height: 10),
                _SubRoleBtn(
                  icon: '🌟',
                  label: 'Mentor',
                  subtitle: 'Guide students & discover talent',
                  onTap: () => _goToCredentials(context, isMentor: true, isAdmin: false),
                ),
              ],
            ),

            const SizedBox(height: 40),
            Row(children: [
              const Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
              ),
              const Expanded(child: Divider(color: AppColors.border)),
            ]),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen(isMentor: false))),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: Text(
                  'Create a new account →',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.text),
                )),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Sign in page ──
class SignInScreen extends StatefulWidget {
  final bool isMentor;
  final bool isAdmin;
  const SignInScreen({super.key, required this.isMentor, required this.isAdmin});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email    = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  String get _roleLabel => widget.isAdmin ? 'Admin' : widget.isMentor ? 'Mentor' : 'Participant';
  String get _roleIcon  => widget.isAdmin ? '🛡️'   : widget.isMentor ? '🌟'    : '🤝';

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final role = widget.isAdmin ? 'admin' : widget.isMentor ? 'mentor' : 'participant';
<<<<<<< HEAD
      print('>>> Attempting login to: $baseUrl/login');
print('>>> Email: ${_email.text.trim()}');
print('>>> Role: $role');
      final res = await http.post(
        Uri.parse('$baseUrl/login'),
=======
      final res = await http.post(
        Uri.parse('$_baseUrl/login'),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _email.text.trim(), 'password': _password.text, 'role': role}),
      );
      final body = jsonDecode(res.body);
      if (!mounted) return;
      if (res.statusCode == 200) {
<<<<<<< HEAD
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', body['token']);
        await prefs.setString('userId', body['user']['id']);
        await prefs.setString('userRole', body['user']['role']);
        await prefs.setString('firstName', body['user']['firstName'] ?? '');
        await prefs.setString('lastName', body['user']['lastName'] ?? '');
        await prefs.setString('email', body['user']['email'] ?? '');
        if (!mounted) return;
        if (widget.isAdmin) {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => AdminDashboardScreen()));
        } else {
          Navigator.pushReplacementNamed(context, '/home',
              arguments: {'isMentor': widget.isMentor, 'isAdmin': widget.isAdmin});
        }
=======
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('token', body['token']);
  await prefs.setString('userId', body['user']['id']);
  await prefs.setString('userRole', body['user']['role']);
  await prefs.setString('firstName', body['user']['firstName'] ?? '');
  await prefs.setString('lastName', body['user']['lastName'] ?? '');
  await prefs.setString('email', body['user']['email'] ?? '');
  print('>>> Token saved: ${body['token']}');
  if (!mounted) return;
  Navigator.pushReplacementNamed(context, '/home',
      arguments: {'isMentor': widget.isMentor, 'isAdmin': widget.isAdmin});
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(body['message'] ?? 'Login failed'),
          backgroundColor: AppColors.red,
        ));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Could not reach server. Check your connection.'),
        backgroundColor: AppColors.red,
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: const BackButton(color: AppColors.text),
        title: Row(children: [
          Text(_roleIcon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Text('Sign in as $_roleLabel',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2]))),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 16),

            // Role badge card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.greenBg, AppColors.blueBg],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.greenMid),
              ),
              child: Row(children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.greenMid),
                  ),
                  child: Center(child: Text(_roleIcon, style: const TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Signing in as', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
                  Text(_roleLabel, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
                ]),
              ]),
            ),
            const SizedBox(height: 32),

            // Email
            _FieldLabel('Email address'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
              decoration: _dec('you@college.edu', Icons.email_outlined),
            ),
            const SizedBox(height: 20),

            // Password
            _FieldLabel('Password'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) return 'At least 6 characters';
                return null;
              },
              decoration: _dec('••••••••', Icons.lock_outline_rounded).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: AppColors.muted, size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Forgot password
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {},
                child: Text('Forgot password?',
                    style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.blue2, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 36),

            // Submit
            GestureDetector(
              onTap: _loading ? null : _submit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(
                      color: AppColors.green1.withOpacity(0.3),
                      blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: Center(
                  child: _loading
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Continue as $_roleLabel',
                          style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Back to role selection
            Center(child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text('← Choose a different role',
                  style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted, fontWeight: FontWeight.w500)),
            )),
            const SizedBox(height: 12),
            Center(child: GestureDetector(
              onTap: () => Navigator.push(context,
<<<<<<< HEAD
                  MaterialPageRoute(builder: (_) => SignupScreen(isMentor: widget.isMentor, isAdmin: widget.isAdmin))),
=======
                  MaterialPageRoute(builder: (_) => SignupScreen(isMentor: widget.isMentor))),
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
              child: Text('No account? Create one →',
                  style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.blue2, fontWeight: FontWeight.w600)),
            )),
          ]),
        ),
      ),
    );
  }

  Widget _FieldLabel(String label) => Text(label,
      style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.text));

  InputDecoration _dec(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.dmSans(fontSize: 14, color: AppColors.muted),
    prefixIcon: Icon(icon, color: AppColors.muted, size: 18),
    filled: true,
    fillColor: AppColors.card,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.green1, width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.red)),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.red, width: 1.5)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  );
}

// ── Shared sub-widgets ──

class _RoleCard extends StatelessWidget {
  final String icon, title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _RoleCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(icon, style: const TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
          Text(subtitle, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
        ])),
        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.muted),
      ]),
    ),
  );
}

class _ExpandableRoleCard extends StatelessWidget {
  final String icon, title, subtitle;
  final Color color;
  final bool isExpanded;
  final VoidCallback onTap;
  final List<Widget> children;

  const _ExpandableRoleCard({
    required this.icon, required this.title, required this.subtitle,
    required this.color, required this.isExpanded, required this.onTap, required this.children,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    decoration: BoxDecoration(
      color: AppColors.card,
      border: Border.all(color: isExpanded ? AppColors.greenMid : AppColors.border, width: isExpanded ? 1.5 : 1),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 2))],
    ),
    child: Column(children: [
      GestureDetector(
        onTap: onTap,
        child: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text(icon, style: const TextStyle(fontSize: 22))),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.text)),
              Text(subtitle, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.muted)),
            ])),
            AnimatedRotation(
              turns: isExpanded ? 0.25 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isExpanded ? AppColors.green1 : AppColors.muted),
            ),
          ]),
        ),
      ),
      if (isExpanded) ...[
        Container(height: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(children: children),
        ),
      ],
    ]),
  );
}

class _SubRoleBtn extends StatelessWidget {
  final String icon, label, subtitle;
  final VoidCallback onTap;
  const _SubRoleBtn({required this.icon, required this.label, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.greenBg, AppColors.blueBg]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greenMid),
      ),
      child: Row(children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
          Text(subtitle, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.muted)),
        ])),
        const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.green2),
      ]),
    ),
  );
}