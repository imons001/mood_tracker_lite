import 'package:flutter/material.dart';

import '../controllers/mood_controller.dart';
import '../controllers/trigger_controller.dart';
import '../controllers/sleep_controller.dart';

import '../helpers/mood_data.dart';
import '../helpers/environment_map.dart';
import '../helpers/trigger_data.dart';
import '../helpers/trigger_sheet.dart';
import '../helpers/sleep_data.dart';
import '../helpers/sleep_sheet.dart';

import '../routes/routes.dart';
import '../widgets/bottom.dart';

class MoodPage extends StatefulWidget {
  const MoodPage({super.key});

  @override
  State<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends State<MoodPage> {
  final MoodController _controller = MoodController();
  final TriggerController _triggerController = TriggerController();
  final SleepController _sleepController = SleepController();

  final String forestBackground = 'assets/images/forest_begin.png';

  // 0 = Mood, 1 = Triggers, 2 = Sleep
  int _tab = 0;

  void _goToTab(int index) {
    setState(() {
      _tab = index;
    });
  }

  // Each button knows its own index. _tab tells it which one is selected.
  Widget _tabButton(String name, int index) {
    final bool selected = _tab == index;

    return Expanded(
      child: TextButton(
        onPressed: () => _goToTab(index),
        style: TextButton.styleFrom(
          backgroundColor:
              selected ? const Color(0xFFCFE8C9) : Colors.transparent,
          foregroundColor: selected ? const Color(0xFF123018) : Colors.white,
        ),
        child: Text(name),
      ),
    );
  }

  // The grid reads one item at a time. Each tab supplies its own
  // list, color lookup, and tap action.
  Widget _circleGrid({
    required List<Map<String, dynamic>> items,
    required int columns,
    required double rowHeight,
    required Color Function(Map<String, dynamic> item) colorFor,
    required void Function(String emoji, String label) onTap,
  }) {
    return GridView.builder(
      key: ValueKey(_tab),
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: rowHeight,
        crossAxisSpacing: 4,
        mainAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final String emoji = item['emoji'];
        final String label = item['label'];
        final Color color = colorFor(item);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(emoji, label),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.25),
                  border: Border.all(color: color, width: 1.5),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 26),
                ),
              ),
              const SizedBox(height: 3),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['Log a Mood', 'Trigger Trackers', 'Sleep'];

    return Scaffold(
      body: Stack(
        children: [
          // Forest background
          Positioned.fill(
            child: Image.asset(
              forestBackground,
              fit: BoxFit.cover,
            ),
          ),

          // Darken the forest slightly so the text stays readable.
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

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),

                // The same index chooses both the title and the grid.
                Text(
                  titles[_tab],
                  style: const TextStyle(
                    color: Color(0xFFCFE8C9),
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // Jump directly to any tab.
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    children: [
                      _tabButton('Mood', 0),
                      _tabButton('Triggers', 1),
                      _tabButton('Sleep', 2),
                    ],
                  ),
                ),

                // Tab 0: choose a mood, visit its environment,
                // and save the log returned by that screen.
                if (_tab == 0)
                  Expanded(
                    child: _circleGrid(
                      items: mood,
                      columns: 5,
                      rowHeight: 84,
                      colorFor: (item) =>
                          _controller.getMoodColor(item['emoji']),
                      onTap: (emoji, label) async {
                        final newLog = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                getEnvironmentWidget(label, emoji),
                          ),
                        );

                        if (newLog != null && mounted) {
                          await _controller.addLog(newLog);
                        }
                      },
                    ),
                  ),

                // Tab 1: open the trigger sheet with this emoji selected.
                if (_tab == 1)
                  Expanded(
                    child: _circleGrid(
                      items: triggers,
                      columns: 4,
                      rowHeight: 86,
                      colorFor: (item) => item['color'],
                      onTap: (emoji, label) => showTriggerSheet(
                        context: context,
                        controller: _triggerController,
                        preselectedEmoji: emoji,
                        onSaved: () async {},
                      ),
                    ),
                  ),

                // Tab 2: open the sleep sheet with this emoji selected.
                if (_tab == 2)
                  Expanded(
                    child: _circleGrid(
                      items: sleepers,
                      columns: 3,
                      rowHeight: 90,
                      colorFor: (item) => item['color'],
                      onTap: (emoji, label) => showSleepSheet(
                        context: context,
                        controller: _sleepController,
                        preselectedEmoji: emoji,
                        onSaved: () async {},
                      ),
                    ),
                  ),

                // Back and Next move between the three grids on this page.
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      if (_tab > 0)
                        OutlinedButton(
                          onPressed: () => _goToTab(_tab - 1),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Back'),
                        ),
                      const Spacer(),
                      if (_tab < 2)
                        FilledButton(
                          onPressed: () => _goToTab(_tab + 1),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFCFE8C9),
                            foregroundColor: const Color(0xFF123018),
                          ),
                          child: const Text('Next'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // Shared navigation for the whole app
      bottomNavigationBar: BottomMenu(
        currentIndex: 1,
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
}
