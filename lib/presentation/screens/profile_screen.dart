import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../data/repositories/user_profile_repository_firebase_impl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserProfileRepositoryFirebaseImpl _repository =
      UserProfileRepositoryFirebaseImpl();
  UserProfile? _userProfile;
  bool _isLoading = true;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await _repository.getUserProfile('current_user');
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
      }
    }
  }

  Future<void> _signOut() async {
    // For now, just show a confirmation dialog
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: Text(
          'Sign Out',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Sign Out',
              style: GoogleFonts.poppins(color: const Color(0xFFFF6B35)),
            ),
          ),
        ],
      ),
    );

    if (shouldSignOut == true) {
      // Navigate to login screen or clear data
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  void _editProfile() {
    // Navigate to profile setup screen for editing
    Navigator.pushNamed(context, '/profile_setup');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A0A0A), Color(0xFF1A1A2E)],
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(color: Color(0xFF00D4FF)),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0A0A), Color(0xFF1A1A2E)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              // Profile Header
              _buildProfileHeader(),
              const SizedBox(height: 32),

              // Stats Cards
              _buildStatsGrid(),
              const SizedBox(height: 32),

              // Goals Section
              _buildGoalsSection(),
              const SizedBox(height: 32),

              // Settings
              _buildSettingsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        // Avatar
        Stack(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00D4FF), Color(0xFF00FF88)],
                ),
                borderRadius: BorderRadius.circular(60),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(Icons.person, size: 60, color: Colors.white),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF0A0A0A), width: 3),
                ),
                child: const Icon(Icons.edit, size: 18, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Name and Level
        Text(
          _userProfile?.name ?? 'User',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00FF88).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Fitness Level: ${_formatActivityLevel(_userProfile?.activityLevel ?? 'moderately_active')}',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF00FF88),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      {
        'label': 'Height',
        'value': '${_userProfile?.height.toStringAsFixed(0) ?? '0'} cm',
        'icon': Icons.height,
      },
      {
        'label': 'Weight',
        'value': '${_userProfile?.weight.toStringAsFixed(1) ?? '0.0'} kg',
        'icon': Icons.monitor_weight,
      },
      {
        'label': 'Age',
        'value': '${_userProfile?.age ?? 0}',
        'icon': Icons.cake,
      },
      {
        'label': 'Goal',
        'value': _formatGoal(_userProfile?.goal ?? 'maintenance'),
        'icon': Icons.fitness_center,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return Card(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(
                      stat['icon'] as IconData,
                      color: const Color(0xFF00D4FF),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      stat['label'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  stat['value'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGoalsSection() {
    final goals = [
      {'title': 'Weekly Workouts', 'current': 4, 'target': 5, 'unit': 'days'},
      {
        'title': 'Monthly Weight Loss',
        'current': 1.2,
        'target': 2.0,
        'unit': 'kg',
      },
      {
        'title': 'Daily Steps',
        'current': 8500,
        'target': 10000,
        'unit': 'steps',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Goals & Achievements',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        ...goals.map((goal) {
          final progress = (goal['current'] as num) / (goal['target'] as num);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        goal['title'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${goal['current']}/${goal['target']} ${goal['unit']}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF00FF88),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).round()}% complete',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSettingsSection() {
    final settings = [
      {
        'title': 'Edit Profile',
        'icon': Icons.edit,
        'color': const Color(0xFF00D4FF),
      },
      {
        'title': 'Notifications',
        'icon': Icons.notifications,
        'color': const Color(0xFF00FF88),
      },
      {
        'title': 'Privacy',
        'icon': Icons.lock,
        'color': const Color(0xFFFF6B35),
      },
      {
        'title': 'Help & Support',
        'icon': Icons.help,
        'color': const Color(0xFF00D4FF),
      },
      {'title': 'About', 'icon': Icons.info, 'color': const Color(0xFF00FF88)},
      {
        'title': 'Sign Out',
        'icon': Icons.logout,
        'color': const Color(0xFFFF6B35),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        ...settings.map((setting) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (setting['color'] as Color).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  setting['icon'] as IconData,
                  color: setting['color'] as Color,
                ),
              ),
              title: Text(
                setting['title'] as String,
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
              ),
              trailing: (setting['title'] as String) == 'Notifications'
                  ? Switch(
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() => _notificationsEnabled = value);
                      },
                      activeTrackColor: const Color(
                        0xFF00FF88,
                      ).withValues(alpha: 0.5),
                      thumbColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return const Color(0xFF00FF88);
                        }
                        return Colors.white;
                      }),
                    )
                  : const Icon(Icons.chevron_right, color: Colors.white54),
              onTap: () {
                final title = setting['title'] as String;
                switch (title) {
                  case 'Edit Profile':
                    _editProfile();
                    break;
                  case 'Notifications':
                    // Toggle handled by switch
                    break;
                  case 'Sign Out':
                    _signOut();
                    break;
                  default:
                    // Handle other settings
                    break;
                }
              },
            ),
          );
        }),
      ],
    );
  }

  String _formatActivityLevel(String level) {
    return level
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatGoal(String goal) {
    switch (goal) {
      case 'weight_loss':
        return 'Weight Loss';
      case 'weight_gain':
        return 'Weight Gain';
      case 'maintenance':
        return 'Maintenance';
      default:
        return goal;
    }
  }
}
