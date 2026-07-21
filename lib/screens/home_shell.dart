import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hospital_ops_mobile/config/app_router.dart';
import 'package:hospital_ops_mobile/providers/auth_provider.dart';
import 'package:hospital_ops_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:hospital_ops_mobile/screens/patients/patient_list_screen.dart';
import 'package:hospital_ops_mobile/screens/claims/claim_list_screen.dart';
import 'package:hospital_ops_mobile/screens/analytics/analytics_screen.dart';
import 'package:hospital_ops_mobile/screens/notifications/notification_screen.dart';
import 'package:hospital_ops_mobile/screens/profile/profile_screen.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';
import 'package:hospital_ops_mobile/utils/constants.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _currentIndex;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _pages = const [
    DashboardScreen(),
    PatientListScreen(),
    ClaimListScreen(),
    AnalyticsScreen(),
    NotificationScreen(),
    ProfileScreen(),
  ];

  final List<String> _pageTitles = [
    'Dashboard',
    'Patients',
    'Claims',
    'AI Analytics',
    'Alerts',
    'Profile',
  ];

  final List<IconData> _pageIcons = [
    Icons.dashboard,
    Icons.people,
    Icons.receipt_long,
    Icons.auto_awesome,
    Icons.notifications,
    Icons.person,
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _selectPage(int index) {
    setState(() => _currentIndex = index);
    Navigator.of(context).maybePop();
  }

  Future<bool> _confirmSignOut() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Confirm Sign Out'),
              content: const Text('Are you sure you want to sign out?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Sign Out'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1000;
    final contentPadding = isDesktop ? 24.0 : 16.0;
    final maxBodyWidth = isDesktop ? 1240.0 : double.infinity;

    final navigationContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(
                        'assets/images/logo_circle.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: const TextStyle(
                            fontFamily: 'Akt',
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Admin',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: const [
                  Icon(Icons.circle, color: Color(0xFF3EDC81), size: 10),
                  SizedBox(width: 8),
                  Text('Active', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ],
          ),
        ),
        const Divider(color: Colors.white24, height: 1),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: _pageTitles.length,
            itemBuilder: (context, index) {
              final selected = _currentIndex == index;
              bool hovering = false;
              return StatefulBuilder(
                builder: (context, setState) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? Colors.white12 : hovering ? Colors.white10 : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: hovering
                          ? [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 18, offset: const Offset(0, 8))]
                          : null,
                    ),
                    child: MouseRegion(
                      onEnter: (_) => setState(() => hovering = true),
                      onExit: (_) => setState(() => hovering = false),
                      cursor: SystemMouseCursors.click,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          splashColor: Colors.white24,
                          highlightColor: Colors.white12,
                          onTap: () => _selectPage(index),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: selected ? AppTheme.secondaryColor.withValues(alpha: 0.14) : Colors.white12,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(_pageIcons[index], color: selected ? AppTheme.secondaryColor : Colors.white70, size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    _pageTitles[index],
                                    style: GoogleFonts.merriweather(
                                      color: selected ? Colors.white : Colors.white70,
                                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 4,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: selected ? AppTheme.secondaryColor : Colors.transparent,
                                    borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const Divider(color: Colors.white24, height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Material(
            color: Colors.transparent,
            child: ListTile(
              hoverColor: Colors.white12,
              mouseCursor: SystemMouseCursors.click,
              leading: const Icon(Icons.logout, color: Colors.white70),
              title: Text(
                'Sign Out',
                style: GoogleFonts.merriweather(color: Colors.white70),
              ),
              onTap: () async {
                if (!await _confirmSignOut()) return;
                await context.read<AuthProvider>().signOut();
                if (!mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
              },
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      key: _scaffoldKey,
      // Expose the Drawer on all sizes so the hamburger icon (upper-left)
      // always opens the side navigation like the reference UI.
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF0D2612),
          child: SafeArea(child: navigationContent),
        ),
      ),
      appBar: AppBar(
        title: Text(_pageTitles[_currentIndex]),
        elevation: 1,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF5F7FA), Color(0xFFFFFFFF)],
              stops: [0.0, 1.0],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: contentPadding, vertical: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxBodyWidth),
                child: _pages[_currentIndex],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
