// import dependencies
import 'package:flutter/material.dart';
//footer
import '../widgets/bottom.dart';

// import data models and controllers
import '../controllers/mood_controller.dart';
import '../controllers/trigger_controller.dart';
import '../controllers/sleep_controller.dart';

// import helper files (for colors, data, and mapping to environments)
import '../helpers/mood_data.dart';
import '../helpers/environment_map.dart';
import '../helpers/trigger_data.dart';
import '../helpers/sleep_data.dart';
import '../helpers/sleep_sheet.dart';
import '../helpers/trigger_sheet.dart';
//routes
import '../routes/routes.dart';

// main widget for mood tracking page — just today's logging grids now.
// history carousels live on the Logs page.
class MoodPage extends StatefulWidget {
  const MoodPage({super.key});

  @override
  State<MoodPage> createState() => _MoodPageState();
} // end of MoodPage widget class

// state class manages data and UI updates
class _MoodPageState extends State<MoodPage> {
  final MoodController _controller = MoodController();
  final TriggerController _triggerController = TriggerController();
  final SleepController _sleepController = SleepController();

  // background image used for this page
  final String forestBackground = 'assets/images/forest_begin.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //removed app bar meh
      // main body layout
      body: Stack(
        children: [
          // background image fills screen
          Positioned.fill(
            child: Image.asset(
              forestBackground, // image path
              fit: BoxFit.cover, // scale to cover full background
            ),
          ), // end background Positioned.fill

          // translucent gradient overlay for readability
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.25), //lighter at top
                    Colors.black.withOpacity(0.25), //mid gradient
                    Colors.black.withOpacity(0.45), //darker at bottom
                  ],
                ),
              ),
            ),
          ), // end overlay Positioned.fill

          // main scrollable content area and footer
          ListView(
            padding: const EdgeInsets.only(
                top: 100, bottom: 80), // spacing for app bar and footer
            children: [
              const Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 24.0), // title padding
                child: Center(
                  child: Text(
                    "Log a Mood",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ), // text style
                  ), // text widget
                ), // center
              ),
              const SizedBox(height: 35), // spacing below title

              // grid of selectable moods
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.builder(
                  shrinkWrap: true, // lets grid fit inside scroll view
                  physics:
                      const NeverScrollableScrollPhysics(), // disables scroll inside grid
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, // 4 columns
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10.0,
                  ),
                  itemCount: mood.length, // total moods
                  itemBuilder: (context, index) {
                    final moodItem = mood[index];
                    final emoji = moodItem['emoji']!;
                    final label = moodItem['label']!;
                    final color = _controller.getMoodColor(emoji);

                    // each mood button navigates to environment
                    return GestureDetector(
                      onTap: () async {
                        final newLog = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                getEnvironmentWidget(label, emoji),
                          ),
                        );

                        // save mood if user returns a new log
                        if (newLog != null && mounted) {
                          await _controller.addLog(newLog);
                        }
                      }, // end onTap

                      // mood grid button visuals
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              color.withOpacity(0.25), // subtle background tint
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: color, width: 1.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ), // end Column
                      ), // end Container
                    ); // end GestureDetector
                  },
                ), // end GridView.builder
              ), // end Padding

//trigger trackers section header
              const SizedBox(height: 20), //above title spacing
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Center(
                  child: Text(
                    "Trigger Trackers",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ), // text style
                  ), // text widget
                ), // center
              ),
//grid for trigger trackers
              const SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GridView.builder(
                  shrinkWrap: true, // lets grid fit inside scroll view
                  physics:
                      const NeverScrollableScrollPhysics(), // disables scroll inside grid
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, // 4 columns
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10.0, // spacing between items
                  ),
                  itemCount: triggers.length, // total trackers
                  itemBuilder: (context, index) {
                    final triggerItem = triggers[index];
                    final emoji = triggerItem['emoji']!;
                    final label = triggerItem['label']!;
                    final color = triggerItem['color']!;

                    // each tracker button
                    return GestureDetector(
                      onTap: () => showTriggerSheet(
                        context: context,
                        controller: _triggerController,
                        preselectedEmoji: emoji,
                        onSaved: () async {},
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              color.withOpacity(0.25), // subtle background tint
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: color, width: 1.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ), // end GridView.builder
              ), // padding
//sleep trackers section header
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Center(
                  child: Text(
                    "Sleep",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ), // text style
                  ), // text widget
                ), // center
              ),
//grid for sleep trackers
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GridView.builder(
                  shrinkWrap: true, // lets grid fit inside scroll view
                  physics:
                      const NeverScrollableScrollPhysics(), // disables scroll inside grid
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, // 4 columns
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10.0, // spacing between items
                  ),
                  itemCount: sleepers.length, // total trackers
                  itemBuilder: (context, index) {
                    final sleepItem = sleepers[index];
                    final emoji = sleepItem['emoji']!;
                    final label = sleepItem['label']!;
                    final color = sleepItem['color']!;

                    return GestureDetector(
                      onTap: () => showSleepSheet(
                        context: context,
                        controller: _sleepController,
                        preselectedEmoji: emoji,
                        onSaved: () async {},
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              color.withOpacity(0.25), // subtle background tint
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: color, width: 1.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ), // end GridView.builder
              ), // end Padding
            ],
          ), // end ListView
        ],
      ), // end Stack

// shared footer navigation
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
    ); // end Scaffold
  } // end build method
} // end of _MoodPageState class