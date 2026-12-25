// import dependencies
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
//footer
import '../widgets/bottom.dart';

// import data models and controllers
import '../models/mood_log.dart';
import '../controllers/mood_controller.dart';
import '../models/trigger_log.dart';
import '../controllers/trigger_controller.dart';
import '../models/sleep_log.dart';
import '../controllers/sleep_controller.dart';

// helpers for environment navigation and sheets
import '../helpers/environment_map.dart';
import '../helpers/sleep_sheet.dart';
import '../helpers/trigger_sheet.dart';
//routes
import '../routes/routes.dart';

// Logs page — full history for mood, triggers, and sleep, each as a
// dated carousel. This is where the carousels moved from the mood page.
class LogsPage extends StatefulWidget {
  const LogsPage({super.key});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  final MoodController _controller = MoodController();
  List<MoodLog> moodHistory = [];

  final TriggerController _triggerController = TriggerController();
  List<TriggerLog> triggerHistory = [];

  final SleepController _sleepController = SleepController();
  List<SleepLog> sleepHistory = [];

  final String forestBackground = 'assets/images/forest_begin.png';

  @override
  void initState() {
    super.initState();
    _loadMoods();
    _loadTriggers();
    _loadSleep();
  }

  Future<void> _loadMoods() async {
    final logs = await _controller.loadMoodLogs();
    setState(() => moodHistory = logs);
  }

  Future<void> _loadTriggers() async {
    final logs = await _triggerController.loadTriggerLogs();
    setState(() => triggerHistory = logs);
  }

  Future<void> _loadSleep() async {
    final logs = await _sleepController.loadSleepLogs();
    setState(() => sleepHistory = logs);
  }

  //shared date format for every log card
  String _formatDate(DateTime timestamp) {
    return DateFormat('MMM d, yyyy').format(timestamp);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Logs",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              forestBackground,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.45),
                  ],
                ),
              ),
            ),
          ),
          ListView(
            padding: const EdgeInsets.only(top: 110, bottom: 100),
            children: [
              // mood logs section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  "Mood Logs",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (moodHistory.isEmpty)
                _emptyState("No moods logged yet")
              else
                SizedBox(
                  height: 165,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.8),
                    itemCount: moodHistory.length,
                    itemBuilder: (context, index) {
                      final mood = moodHistory.reversed.toList()[index];
                      final color = _controller.getMoodColor(mood.emoji);
                      return GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => getEnvironmentWidget(
                                mood.label,
                                mood.emoji,
                                mood,
                              ),
                            ),
                          );
                          await _loadMoods();
                        },
                        child: _LogCard(
                          emoji: mood.emoji,
                          label: mood.label,
                          date: _formatDate(mood.timestamp),
                          color: color,
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 32),

              // trigger logs section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  "Trigger Logs",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (triggerHistory.isEmpty)
                _emptyState("No triggers logged yet")
              else
                SizedBox(
                  height: 165,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.8),
                    itemCount: triggerHistory.length,
                    itemBuilder: (context, index) {
                      final trigger = triggerHistory.reversed.toList()[index];
                      final color =
                          _triggerController.getTriggerColor(trigger.emoji);
                      return GestureDetector(
                        onTap: () async {
                          await showTriggerSheet(
                            context: context,
                            controller: _triggerController,
                            preselectedEmoji: trigger.emoji,
                            onSaved: _loadTriggers,
                          );
                          await _loadTriggers();
                        },
                        child: _LogCard(
                          emoji: trigger.emoji,
                          label: trigger.label,
                          date: _formatDate(trigger.timestamp),
                          color: color,
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 32),

              // sleep logs section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  "Sleep Logs",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (sleepHistory.isEmpty)
                _emptyState("No sleep logged yet")
              else
                SizedBox(
                  height: 165,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.8),
                    itemCount: sleepHistory.length,
                    itemBuilder: (context, index) {
                      final sleep = sleepHistory.reversed.toList()[index];
                      final color = _sleepController.getSleepColor(sleep.emoji);
                      return GestureDetector(
                        onTap: () async {
                          await showSleepSheet(
                            context: context,
                            controller: _sleepController,
                            preselectedEmoji: sleep.emoji,
                            onSaved: _loadSleep,
                          );
                          await _loadSleep();
                        },
                        child: _LogCard(
                          emoji: sleep.emoji,
                          label: sleep.label,
                          date: _formatDate(sleep.timestamp),
                          color: color,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomMenu(
        currentIndex: 2,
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
            case 3:
              Navigator.pushNamed(context, Routes.profilePage);
              break;
          }
        },
      ),
    );
  }

  //shown under a section header when that log type has no entries yet
  Widget _emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          message,
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ),
    );
  }
}

//shared carousel card for mood/trigger/sleep — emoji, label, and date,
//same glass style used across the rest of the app
class _LogCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String date;
  final Color color;

  const _LogCard({
    required this.emoji,
    required this.label,
    required this.date,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10.0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.35),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white30),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
