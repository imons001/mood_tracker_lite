//dependency imports
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
//footer
import '../widgets/bottom.dart';

//data models and controllers
import '../controllers/mood_controller.dart';
import '../controllers/sleep_controller.dart';
import '../controllers/trigger_controller.dart';

//routes
import '../routes/routes.dart';

//main widget for profile page

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

//state class for profile page
class _ProfilePageState extends State<ProfilePage> {
  final User? user = FirebaseAuth.instance.currentUser;

  //controllers reused from mood page, needed to build profile stats
  final MoodController _moodController = MoodController();
  final SleepController _sleepController = SleepController();
  final TriggerController _triggerController = TriggerController();

  //background image, same asset used on mood page and insights
  final String _forestBackground = 'assets/images/forest_begin.png';

  //loaded stats, filled in by _loadStats
  int _streak = 0;
  int _totalLogs = 0;
  String _topMoodEmoji = '—';
  String _topMoodLabel = 'No moods yet';
  String _topSleepEmoji = '—';
  String _topSleepLabel = 'No sleep logs yet';
  String _topTriggerEmoji = '—';
  String _topTriggerLabel = 'No triggers yet';
  List<Color> _recentMoodColors = [];
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  //pulls everything needed for the stat cards and streak badge
  Future<void> _loadStats() async {
    final moods = await _moodController.loadMoodLogs();
    final sleep = await _sleepController.loadSleepLogs();
    final triggers = await _triggerController.loadTriggerLogs();

    final topMood = _topEntry(moods.map((m) => (m.label, m.emoji)).toList());
    final topSleep = _topEntry(sleep.map((s) => (s.label, s.emoji)).toList());
    final topTrigger =
        _topEntry(triggers.map((t) => (t.label, t.emoji)).toList());

    //union of every day that has at least one mood, sleep, or trigger log
    final loggedDateKeys = <String>{
      ...moods.map((m) => DateFormat('yyyy-MM-dd').format(m.timestamp)),
      ...sleep.map((s) => DateFormat('yyyy-MM-dd').format(s.timestamp)),
      ...triggers.map((t) => DateFormat('yyyy-MM-dd').format(t.timestamp)),
    };

    //just the most recent mood color for a solid single-color halo
    final recentColors = moods.reversed
        .take(1)
        .map((m) => _moodController.getMoodColor(m.emoji))
        .toList();

    if (!mounted) return;
    setState(() {
      _streak = _calculateStreak(loggedDateKeys);
      _totalLogs = moods.length + sleep.length + triggers.length;
      _topMoodLabel = topMood.$1;
      _topMoodEmoji = topMood.$2;
      _topSleepLabel = topSleep.$1;
      _topSleepEmoji = topSleep.$2;
      _topTriggerLabel = topTrigger.$1;
      _topTriggerEmoji = topTrigger.$2;
      _recentMoodColors = recentColors;
      _loadingStats = false;
    });
  }

  //generic "most frequent label" helper, shared by mood and sleep stats
  (String, String) _topEntry(List<(String, String)> entries) {
    if (entries.isEmpty) return ('No logs yet', '—');

    final counts = <String, int>{};
    final emojis = <String, String>{};

    for (final e in entries) {
      counts[e.$1] = (counts[e.$1] ?? 0) + 1;
      emojis[e.$1] = e.$2;
    }

    final topLabel =
        counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

    return (topLabel, emojis[topLabel] ?? '—');
  }

  //counts consecutive days (including today) that have a daily log
  int _calculateStreak(Set<String> loggedDateKeys) {
    if (loggedDateKeys.isEmpty) return 0;

    int streak = 0;
    DateTime day = DateTime.now();

    while (loggedDateKeys.contains(DateFormat('yyyy-MM-dd').format(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }

    return streak;
  }

  //simple placeholder for settings rows that don't have a page yet
  void _comingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is coming soon')),
    );
  }

  //first name pulled from email address, capitalized
  String get _name {
    final email = user?.email ?? '';
    final namePart = email.split('@').first;
    final firstName = namePart.split(RegExp(r'[._]')).first;
    if (firstName.isEmpty) return firstName;
    return firstName[0].toUpperCase() + firstName.substring(1);
  }

  //initials pulled from email, used for the avatar circle
  String get _initials {
    final email = user?.email;
    if (email == null || email.isEmpty) return '?';
    final namePart = email.split('@').first;
    final parts = namePart.split(RegExp(r'[._]'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return namePart.substring(0, namePart.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar:
          true, // allows background image to go under app bar

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ), // end of app bar

      //main body layout
      body: Stack(
        children: [
          //background image
          Positioned.fill(
            child: Image.asset(
              _forestBackground,
              fit: BoxFit.cover,
            ),
          ), //pos fill

          //translucent gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.45),
                    Colors.black.withOpacity(0.65),
                  ],
                ),
              ),
            ),
          ), // end overlay Positioned.fill

          // scrollable profile content
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 110, 24, 100),
            children: [
              // avatar + email + streak badge
              Center(
                child: Column(
                  children: [
                    SizedBox(
                      width: 92,
                      height: 92,
                      child: CustomPaint(
                        painter: _EmotionHalo(colors: _recentMoodColors),
                        child: Center(
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.15),
                              border: Border.all(color: Colors.white30),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initials,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Hi, $_name',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        _loadingStats
                            ? 'Loading streak…'
                            : '🔥 $_streak day streak',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // stat cards: top mood, top sleep, top trigger, total logs
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.5,
                children: [
                  _StatCard(
                    label: 'Top mood',
                    value: _loadingStats ? '—' : _topMoodEmoji,
                    caption: _loadingStats ? '' : _topMoodLabel,
                  ),
                  _StatCard(
                    label: 'Top sleep',
                    value: _loadingStats ? '—' : _topSleepEmoji,
                    caption: _loadingStats ? '' : _topSleepLabel,
                  ),
                  _StatCard(
                    label: 'Top trigger',
                    value: _loadingStats ? '—' : _topTriggerEmoji,
                    caption: _loadingStats ? '' : _topTriggerLabel,
                  ),
                  _StatCard(
                    label: 'Total logs',
                    value: _loadingStats ? '—' : '$_totalLogs',
                    caption: '',
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // settings grid, tiles instead of a stretched list
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.4,
                children: [
                  _SettingsTile(
                    icon: Icons.person_outline,
                    label: 'Edit profile',
                    onTap: () => _comingSoon('Edit profile'),
                  ),
                  _SettingsTile(
                    icon: Icons.notifications_none,
                    label: 'Reminders',
                    onTap: () => _comingSoon('Reminders'),
                  ),
                  _SettingsTile(
                    icon: Icons.palette_outlined,
                    label: 'Theme and appearance',
                    onTap: () => _comingSoon('Theme and appearance'),
                  ),
                  _SettingsTile(
                    icon: Icons.lock_outline,
                    label: 'Privacy and data',
                    onTap: () => _comingSoon('Privacy and data'),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // sign out button, kept visually separate as a destructive action
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    if (!context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                        context, Routes.moodPage, (route) => false);
                  },
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  label: const Text(
                    'Sign out',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ), // end of stack
      bottomNavigationBar: BottomMenu(
        currentIndex: 3,
        onItemTapped: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, Routes.insights);
              break;
            case 1:
              Navigator.pushNamed(context, Routes.moodPage);
              break;
            case 2:
              Navigator.pushNamed(context, Routes.logsPage);
              break;
            case 3: //current
              Navigator.pushNamed(context, Routes.profilePage);
              break;
          }
        },
      ),
    );
  }
}

//small stat card used in the row above the settings list
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String caption;

  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
          if (caption.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              caption,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white38, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

//paints a solid ring around the avatar in the color of the most recent mood
class _EmotionHalo extends CustomPainter {
  final List<Color> colors;

  _EmotionHalo({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 6) / 2;

    final paint = Paint()
      ..color = colors.isEmpty ? Colors.white24 : colors.first
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _EmotionHalo oldDelegate) =>
      oldDelegate.colors != colors;
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
