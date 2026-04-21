import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/models.dart';
import 'theme/app_theme.dart';
import 'widgets/shared_widgets.dart';
import 'screens/swipe_screen.dart';
import 'screens/mentor_listing_screen.dart';
import 'screens/chats_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/mentor_dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/team_screen.dart';
import 'screens/mentor_mentees_screen.dart';
import 'screens/session_tracker_screen.dart';
import 'navigation/route_observer.dart';

const String baseUrl = 'http://192.168.0.205:5000';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const TechMatchApp());
}

class TechMatchApp extends StatelessWidget {
  const TechMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TechMatch',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/home') {
          final args = settings.arguments as Map<String, dynamic>? ?? {};
          return MaterialPageRoute(
            builder: (_) => TechMatchHome(
              isMentor: args['isMentor'] as bool? ?? false,
              isAdmin:  args['isAdmin']  as bool? ?? false,
            ),
          );
        }
        return null;
      },
    );
  }
}

enum _Role { student, findMentor, mentor }

class TechMatchHome extends StatefulWidget {
  final bool isMentor;
  final bool isAdmin;
  const TechMatchHome({super.key, this.isMentor = false, this.isAdmin = false});

  @override
  State<TechMatchHome> createState() => _TechMatchHomeState();
}

class _TechMatchHomeState extends State<TechMatchHome> {
  late _Role _role;
  int _tab = 0;
  ChatMatch? _pendingChatMatch;
  final _notifRefresh = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _role = widget.isMentor ? _Role.mentor : _Role.student;
  }

  @override
  void dispose() {
    _notifRefresh.dispose();
    super.dispose();
  }

  void _openChat(ChatMatch m) {
    setState(() {
      _pendingChatMatch = m;
      final idx = _tabs.indexWhere((t) => t.label == 'Chats');
      _tab = idx >= 0 ? idx : _tab;
    });
  }

  List<({String icon, String label, Widget screen})> get _studentTabs => [
    (icon: '🤝', label: 'Find Team',
     screen: SwipeScreen(onOpenChat: _openChat)),
    (icon: '💬', label: 'Chats',
     screen: ChatsScreen(initialMatch: _pendingChatMatch)),
    (icon: '👥', label: 'Teams', screen: const TeamScreen()),
    (icon: '🔔', label: 'Alerts', screen: NotificationsScreen(refreshTrigger: _notifRefresh)),
  ];

  List<({String icon, String label, Widget screen})> get _mentorTabs => [
    (icon: '🖥️', label: 'Dashboard', screen: MentorDashboardScreen(onOpenChat: _openChat)),
    (icon: '🎓', label: 'Mentees', screen: const MentorMenteesScreen()),
    (icon: '💬', label: 'Chats', screen: ChatsScreen(initialMatch: _pendingChatMatch)),
    (icon: '🔔', label: 'Alerts', screen: NotificationsScreen(refreshTrigger: _notifRefresh)),
  ];

  List<({String icon, String label, Widget screen})> get _findMentorTabs => [
    (icon: '🎓', label: 'Find Mentor',
     screen: const Column(children: [
       SectionHeader(title: 'Find a Mentor', subtitle: 'Browse industry experts and send a mentorship request'),
       Expanded(child: MentorListingScreen()),
     ])),
    (icon: '📚', label: 'Sessions', screen: const StudentSessionHistoryScreen()),
    (icon: '💬', label: 'Chats',
     screen: ChatsScreen(initialMatch: _pendingChatMatch)),
    (icon: '🔔', label: 'Alerts', screen: NotificationsScreen(refreshTrigger: _notifRefresh)),
  ];

  List<({String icon, String label, Widget screen})> get _tabs {
    switch (_role) {
      case _Role.mentor:     return _mentorTabs;
      case _Role.findMentor: return _findMentorTabs;
      case _Role.student:    return _studentTabs;
    }
  }

  static const _pageTitles = {
    'Find Team':   'Find a Team',
    'Find Mentor': 'Find a Mentor',
    'Chats':       'Chats',
    'Teams':       'My Teams',
    'Sessions':    'My Sessions',
    'Mentees':     'My Mentees',
    'Alerts':      'Notifications',
    'Dashboard':   'Mentor Dashboard',
  };

  @override
  Widget build(BuildContext context) {
    final tabs     = _tabs;
    final safeTab  = _tab.clamp(0, tabs.length - 1);
    final current  = tabs[safeTab];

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
              gradient: const LinearGradient(colors: [AppColors.green1, AppColors.blue2]),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(child: Text('⚡', style: TextStyle(fontSize: 16))),
          ),
          const SizedBox(width: 10),
          Text(_pageTitles[current.label] ?? current.label,
              style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.text)),
        ]),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: AppColors.bg, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (!widget.isMentor) ...[
                _RoleBtn(label: 'Student',     active: _role == _Role.student,    onTap: () => setState(() { _role = _Role.student;    _tab = 0; })),
                _RoleBtn(label: 'Find Mentor', active: _role == _Role.findMentor, onTap: () => setState(() { _role = _Role.findMentor; _tab = 0; })),
              ] else
                _RoleBtn(label: 'Mentor', active: true, onTap: () {}),
            ]),
          ),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              child: const AppAvatar(initials: 'YO', color: AppColors.green1, size: 34),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.green1, AppColors.blue2]))),
        ),
      ),
      body: Column(children: [
        // Always exactly one child here so IndexedStack stays at position 1
        if (current.label == 'Find Team')
          const SectionHeader(title: 'Find a Team', subtitle: 'Discover students in your domain and swipe to connect')
        else if (current.label == 'Alerts')
          const SectionHeader(title: 'Notifications', subtitle: 'Stay updated on invites, goals, and mentor responses')
        else if (current.label == 'Chats')
          const SectionHeader(title: 'Chats', subtitle: 'Your active conversations with matched teammates')
        else
          const SizedBox.shrink(),
        Expanded(
          child: IndexedStack(
            index: safeTab,
            children: tabs.map((t) => t.screen).toList(),
          ),
        ),
      ]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -2))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: tabs.asMap().entries.map((e) {
                final idx     = e.key;
                final t       = e.value;
                final isActive = safeTab == idx;
                return GestureDetector(
                  onTap: () {
                    setState(() { _tab = idx; _pendingChatMatch = null; });
                    if (t.label == 'Alerts') _notifRefresh.value++;
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.greenBg : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(t.icon, style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 2),
                      Text(t.label, style: GoogleFonts.dmSans(
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 10,
                        color: isActive ? AppColors.green2 : AppColors.muted,
                      )),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _RoleBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: active ? const LinearGradient(colors: [AppColors.green1, AppColors.blue2]) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w700, fontSize: 11,
            color: active ? Colors.white : AppColors.muted)),
      ),
    );
  }
}