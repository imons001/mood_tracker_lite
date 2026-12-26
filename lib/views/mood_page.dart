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

// main widget for mood tracking page — today's logging, split into three tabs
// (Mood, Triggers, Sleep) so only one shows at a time.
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

  // names on the top bar, and the title shown above it for each one
  static const List<String> _tabs = ['Mood', 'Triggers', 'Sleep'];
  static const List<String> _titles = [
    'Log a Mood',
    'Trigger Trackers',
    'Sleep',
  ];

  // which tab is showing (0 = Mood, 1 = Triggers, 2 = Sleep)
  int _tab = 0;

  void _goToTab(int tab) {
    if (tab < 0 || tab >= _tabs.length) return;
    setState(() => _tab = tab);
  }

  // opens the journal environment for a mood, then saves what comes back
  Future<void> _openMood(Map<String, dynamic> item) async {
    final newLog = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            getEnvironmentWidget(item['label'], item['emoji']),
      ),
    );

    // save mood if user returns a new log
    if (newLog != null && mounted) {
      await _controller.addLog(newLog);
    }
  }

  void _openTrigger(Map<String, dynamic> item) {
    showTriggerSheet(
      context: context,
      controller: _triggerController,
      preselectedEmoji: item['emoji'],
      onSaved: () async {},
    );
  }

  void _openSleep(Map<String, dynamic> item) {
    showSleepSheet(
      context: context,
      controller: _sleepController,
      preselectedEmoji: item['emoji'],
      onSaved: () async {},
    );
  }

  // circles for the tab that is showing
  Widget _buildCircles() {
    switch (_tab) {
      case 1:
        return _CircleGrid(
          key: const ValueKey('triggers'),
          items: triggers,
          columns: 4,
          labelLines: 2,
          onTap: _openTrigger,
        );
      case 2:
        return _CircleGrid(
          key: const ValueKey('sleep'),
          items: sleepers,
          columns: 3,
          labelLines: 1,
          maxCircle: 88,
          onTap: _openSleep,
        );
      default:
        return _CircleGrid(
          key: const ValueKey('mood'),
          items: mood,
          columns: 5,
          labelLines: 1,
          onTap: _openMood,
        );
    }
  }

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
                    Colors.black.withOpacity(0.45), //lighter at top
                    Colors.black.withOpacity(0.45), //mid gradient
                    Colors.black.withOpacity(0.6), //darker at bottom
                  ],
                ),
              ),
            ),
          ), // end overlay Positioned.fill
          // title, tab bar, circles, then Back and Next
          SafeArea(
            bottom: false, // footer already covers the bottom edge
            child: Center(
              child: ConstrainedBox(
                // stay phone-width on tablets and in a browser
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      _titles[_tab],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        shadows: _textShadow,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _TabBarPill(tabs: _tabs, current: _tab, onTap: _goToTab),
                    Expanded(child: _buildCircles()),
                    _BackNextButtons(
                      onBack: _tab > 0 ? () => _goToTab(_tab - 1) : null,
                      onNext: _tab < _tabs.length - 1
                          ? () => _goToTab(_tab + 1)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ), // end SafeArea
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

// light and dark forest greens used by the tab bar and the Next button
const Color _paleGreen = Color(0xFFCFE8C9);
const Color _deepGreen = Color(0xFF123018);

// keeps white text readable over the bright parts of the forest
const List<Shadow> _textShadow = [
  Shadow(color: Colors.black87, blurRadius: 3, offset: Offset(0, 1)),
];

// rounded Mood / Triggers / Sleep bar at the top of the page
class _TabBarPill extends StatelessWidget {
  final List<String> tabs;
  final int current;
  final ValueChanged<int> onTap;

  const _TabBarPill({
    required this.tabs,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          for (int i = 0; i < tabs.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == current,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == current ? _paleGreen : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      tabs[i],
                      style: TextStyle(
                        color: i == current ? _deepGreen : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
} // end of _TabBarPill class

// grid of emoji circles with a label under each. circles shrink so everything
// fits without scrolling; on very small screens they stop at a tappable size
// and the grid scrolls instead.
class _CircleGrid extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final int columns;
  final int labelLines;
  final double maxCircle;
  final ValueChanged<Map<String, dynamic>> onTap;

  static const double _minCircle = 44;
  static const double _labelGap = 3; // between circle and label
  static const double _minRowGap = 4;
  static const double _maxRowGap = 16;
  static const double _padding = 12; // above and below the grid
  static const double _labelSize = 12;
  static const double _labelLineHeight = 1.15;

  const _CircleGrid({
    super.key,
    required this.items,
    required this.columns,
    required this.labelLines,
    required this.onTap,
    this.maxCircle = 60,
  });

  @override
  Widget build(BuildContext context) {
    final labelHeight =
        (MediaQuery.textScalerOf(context).scale(_labelSize) *
                _labelLineHeight *
                labelLines)
            .ceilToDouble();
    final rows = (items.length / columns).ceil();

    return LayoutBuilder(
      builder: (context, constraints) {
        // share the height between rows: size the circle first, then the gap
        final rowSpace = (constraints.maxHeight - _padding * 2) / rows;
        final fixed = labelHeight + _labelGap;
        final circle = (rowSpace - fixed - _minRowGap).clamp(
          _minCircle,
          maxCircle,
        );
        final rowHeight = rowSpace.clamp(
          circle + fixed + _minRowGap,
          circle + fixed + _maxRowGap,
        );

        return GridView.builder(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: _padding,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 2,
            mainAxisExtent: rowHeight,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(item),
                child: Column(
                  children: [
                    _EmojiCircle(
                      emoji: item['emoji'],
                      color: item['color'],
                      size: circle.toDouble(),
                    ),
                    const SizedBox(height: _labelGap),
                    SizedBox(height: labelHeight, child: _label(item['label'])),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _label(String label) {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: labelLines,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Colors.white,
        fontSize: _labelSize,
        height: _labelLineHeight,
        shadows: _textShadow,
      ),
    );
    // labels that can't wrap shrink a little instead of being cut off
    return labelLines == 1 || !label.contains(' ')
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: text,
          )
        : text;
  }
} // end of _CircleGrid class

// one emoji inside a tinted circle
class _EmojiCircle extends StatelessWidget {
  final String emoji;
  final Color color;
  final double size;

  const _EmojiCircle({
    required this.emoji,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.25), // subtle background tint
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        emoji,
        textScaler: TextScaler.noScaling, // sized to the circle instead
        style: TextStyle(fontSize: size * 0.52),
      ),
    );
  }
} // end of _EmojiCircle class

// Back and Next, for moving between the tabs in order. a button with nowhere
// to go is hidden but keeps its space, so the other one doesn't jump.
class _BackNextButtons extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  const _BackNextButtons({required this.onBack, required this.onNext});

  Widget _keepSpace({required bool visible, required Widget child}) {
    return Expanded(
      child: Visibility(
        visible: visible,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const size = Size.fromHeight(48);
    const textStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      child: Row(
        children: [
          _keepSpace(
            visible: onBack != null,
            child: OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                minimumSize: size,
                foregroundColor: Colors.white,
                backgroundColor: Colors.black38,
                side: const BorderSide(color: Colors.white60, width: 1.5),
              ),
              child: const Text('Back', style: textStyle),
            ),
          ),
          const SizedBox(width: 12),
          _keepSpace(
            visible: onNext != null,
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                minimumSize: size,
                foregroundColor: _deepGreen,
                backgroundColor: _paleGreen,
              ),
              child: const Text('Next', style: textStyle),
            ),
          ),
        ],
      ),
    );
  }
} // end of _BackNextButtons class
