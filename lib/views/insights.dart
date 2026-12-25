//dependency imports
import 'package:flutter/material.dart';
//charts and graphs
import 'package:fl_chart/fl_chart.dart';
//footer for now will be moved to a separate file later
import '../widgets/bottom.dart';

//data models and controllers
import '../controllers/mood_controller.dart';
import '../models/mood_log.dart';
//routes
import '../routes/routes.dart';

//main wiget for insights page

class Insights extends StatefulWidget {
  const Insights({super.key});

  @override
  State<Insights> createState() => _InsightsState();
} // end of Insights class

// state class manages data and UI updates
class _InsightsState extends State<Insights> {
  final MoodController _controller = MoodController(); // controller instance
  List<MoodLog> moodHistory = []; // list to store past moods if needed later

  // background image used for this page
  final String forestBackground = 'assets/images/forest_begin.png';

  @override
  void initState() {
    super.initState();
    _loadMoods(); // load moods when the page starts (if you want to reuse later)
  } // end of initState

  // async function to load mood logs
  Future<void> _loadMoods() async {
    final logs = await _controller.loadMoodLogs(); // get logs from controller
    setState(() => moodHistory = logs); // update UI with loaded logs
  } // end of _loadMoods

  //shared card: title, donut chart with plain colored slices (no in-slice
  //text), and a side legend listing each label with its percentage
  Widget _buildOverviewCard({
    required String title,
    required Future<List<Map<String, dynamic>>> future,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white24),
        ),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'No data available',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                final summaryData = snapshot.data!;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // donut chart — plain colored slices, no in-slice text
                    SizedBox(
                      height: 170,
                      width: 170,
                      child: PieChart(
                        PieChartData(
                          sections: summaryData.map((data) {
                            return PieChartSectionData(
                              color: data['color'],
                              value: data['percentage'],
                              showTitle: false, // colors only, no labels
                              radius: 45,
                            );
                          }).toList(),
                          sectionsSpace: 2, // space between sections
                          centerSpaceRadius: 40, // donut hole size
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // side legend — color swatch, label, percentage
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: summaryData.map((data) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: data['color'],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    data['label'],
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(data['percentage'] as double).toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar:
          true, // allows background image to go under appbar

      appBar: AppBar(
        backgroundColor: Colors.transparent, // transparent app bar
        elevation: 0, // no shadow
        title: const Text(
          "Insights",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ), // end of AppBar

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
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.45),
                    Colors.black.withOpacity(0.65),
                  ],
                ),
              ),
            ),
          ), // end overlay Positioned.fill

          // main scrollable content area
          ListView(
            padding: const EdgeInsets.only(top: 100, bottom: 80),
            children: [
              // Weekly overview card
              // currently calls _controller.summarizeLogs()
              // later you can switch this to a weekly-only method
              _buildOverviewCard(
                title: "This week's overview",
                future: _controller.summarizeLogs(),
              ),

              const SizedBox(height: 30), // spacing between charts

              // Monthly overview card
              // currently calls _controller.summarizeLogs()
              // later you can switch this to a monthly-only method
              _buildOverviewCard(
                title: "This month's overview",
                future: _controller.summarizeLogs(),
              ),
            ],
          ), // end ListView
        ], // end Stack children
      ), // end Stack

      // shared footer navigation, same pattern as MoodPage
      bottomNavigationBar: BottomMenu(
        currentIndex: 0,
        onItemTapped: (index) {
          switch (index) {
            case 0: // Insights
              Navigator.pushNamed(context, Routes.insights);
              break;
            case 1: // Home (MoodPage)
              Navigator.pushNamed(context, Routes.moodPage);
              break;
            case 2: // Logs
              Navigator.pushNamed(context, Routes.logsPage);
              break;
            case 3: // Profile
              Navigator.pushNamed(context, Routes.profilePage);
              break;
          }
        },
      ),
    ); // end Scaffold
  } // end build
} // end _InsightsState
