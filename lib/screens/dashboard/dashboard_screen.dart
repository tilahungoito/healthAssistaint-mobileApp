import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/health_service.dart';
import '../../services/ai_doctor_service.dart';
import '../../services/facilities_service.dart';
import '../../services/malaria_service.dart';
import '../../services/health_history_service_base.dart';
import '../health/health_analysis_screen.dart';
import '../health/health_history_screen.dart';
import '../ai_doctor/ai_doctor_screen.dart';
import '../facilities/facilities_screen.dart';
import '../scanner/body_scanner_screen.dart';
import '../malaria/malaria_detection_screen.dart';
import '../settings/settings_screen.dart';
import '../about/about_screen.dart';

class DashboardScreen extends StatefulWidget {
  final HealthService healthService;
  final AIDoctorService aiDoctorService;
  final FacilitiesService facilitiesService;
  final MalariaService malariaService;
  final HealthHistoryServiceBase healthHistoryService;

  const DashboardScreen({
    super.key,
    required this.healthService,
    required this.aiDoctorService,
    required this.facilitiesService,
    required this.malariaService,
    required this.healthHistoryService,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _screens.addAll([
      HealthAnalysisScreen(healthService: widget.healthService),
      HealthHistoryScreen(healthHistoryService: widget.healthHistoryService),
      AIDoctorScreen(aiDoctorService: widget.aiDoctorService),
      FacilitiesScreen(facilitiesService: widget.facilitiesService),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final t = languageProvider.translate;
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            // Profile Avatar
            GestureDetector(
              onTap: () {
                // Open profile menu
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (context) => _buildProfileSheet(context, authProvider, t),
                );
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: user?.image != null
                    ? ClipOval(
                        child: Image.network(
                          user!.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildAvatarFallback(user),
                        ),
                      )
                    : _buildAvatarFallback(user),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getTitle(_currentIndex, t),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C2C2C),
                    ),
                  ),
                  if (user != null && !authProvider.isGuest)
                    Text(
                      user.name ?? user.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  else if (authProvider.isGuest)
                    Text(
                      'Guest Mode',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF2C2C2C)),
            onSelected: (value) async {
              switch (value) {
                case 'scanner':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          BodyScannerScreen(healthService: widget.healthService),
                    ),
                  );
                  break;
                case 'models':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MalariaDetectionScreen(
                        malariaService: widget.malariaService,
                      ),
                    ),
                  );
                  break;
                case 'settings':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SettingsScreen()),
                  );
                  break;
                case 'about':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AboutScreen()),
                  );
                  break;
                case 'logout':
                  if (authProvider.isGuest) {
                    await authProvider.exitGuest();
                  } else {
                    await authProvider.signOut();
                  }
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'scanner',
                child: ListTile(
                  leading: Icon(Icons.scanner_outlined, color: Color(0xFF4CAF50)),
                  title: Text('Body scanner'),
                ),
              ),
              const PopupMenuItem(
                value: 'models',
                child: ListTile(
                  leading: Icon(Icons.bug_report_outlined, color: Color(0xFF4CAF50)),
                  title: Text('Models'),
                  subtitle: Text('Open malaria detector'),
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: Icon(Icons.settings_outlined, color: Color(0xFF4CAF50)),
                  title: Text('Settings'),
                ),
              ),
              const PopupMenuItem(
                value: 'about',
                child: ListTile(
                  leading: Icon(Icons.info_outline, color: Color(0xFF4CAF50)),
                  title: Text('About'),
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(
                    authProvider.isGuest ? Icons.login : Icons.logout,
                    color: Colors.red,
                  ),
                  title: Text(
                    authProvider.isGuest ? 'Sign In' : 'Logout',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 65,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.medical_services_outlined,
                  selectedIcon: Icons.medical_services,
                  label: t('health_analysis'),
                  index: 0,
                ),
                _buildNavItem(
                  icon: Icons.history_outlined,
                  selectedIcon: Icons.history,
                  label: t('health_history'),
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.chat_bubble_outline,
                  selectedIcon: Icons.chat_bubble,
                  label: t('ai_doctor'),
                  index: 2,
                ),
                _buildNavItem(
                  icon: Icons.location_on_outlined,
                  selectedIcon: Icons.location_on,
                  label: t('health_facilities'),
                  index: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF4CAF50).withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected
                    ? const Color(0xFF4CAF50)
                    : Colors.grey[600],
                size: 22,
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected
                        ? const Color(0xFF4CAF50)
                        : Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarFallback(user) {
    return Center(
      child: Text(
              user?.name?.isNotEmpty == true
                  ? user.name![0].toUpperCase()
                  : user?.email?.isNotEmpty == true
                      ? user.email![0].toUpperCase()
                      : 'G',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProfileSheet(
      BuildContext context, AuthProvider authProvider, Function t) {
    final user = authProvider.user;
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Profile info
          if (user != null && !authProvider.isGuest) ...[
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: user.image != null
                  ? ClipOval(
                      child: Image.network(
                        user.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildAvatarFallback(user),
                      ),
                    )
                  : _buildAvatarFallback(user),
            ),
            const SizedBox(height: 16),
            Text(
              user.name ?? 'User',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            if (user.email.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                user.email,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ] else ...[
            const Icon(
              Icons.person_outline,
              size: 64,
              color: Color(0xFF4CAF50),
            ),
            const SizedBox(height: 16),
            const Text(
              'Guest Mode',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            const SizedBox(height: 24),
          ],
          // Actions
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: Color(0xFF4CAF50)),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Color(0xFF4CAF50)),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AboutScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              authProvider.isGuest ? Icons.login : Icons.logout,
              color: Colors.red,
            ),
            title: Text(
              authProvider.isGuest ? 'Sign In' : t('sign_out'),
              style: const TextStyle(color: Colors.red),
            ),
            onTap: () async {
              Navigator.pop(context);
              if (authProvider.isGuest) {
                await authProvider.exitGuest();
              } else {
                await authProvider.signOut();
              }
            },
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  String _getTitle(int index, String Function(String) t) {
    switch (index) {
      case 0:
        return t('health_analysis');
      case 1:
        return t('health_history');
      case 2:
        return t('ai_doctor');
      case 3:
        return t('health_facilities');
      default:
        return 'AI Health Assistant';
    }
  }
}

