import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';

class NeumorphicTabBar extends StatefulWidget {
  final List<String> tabs;
  final int initialIndex;
  final ValueChanged<int>? onTabChanged;

  const NeumorphicTabBar({
    super.key,
    required this.tabs,
    this.initialIndex = 0,
    this.onTabChanged,
  });

  @override
  State<NeumorphicTabBar> createState() => _NeumorphicTabBarState();
}

class _NeumorphicTabBarState extends State<NeumorphicTabBar> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.currentTheme(context);
    final textColor = theme.defaultTextColor ??
        Theme.of(context).textTheme.bodyLarge?.color ??
        Colors.black;
    final accentColor = NeumorphicTheme.accentColor(context);

    return Neumorphic(
      style: NeumorphicStyle(
        depth: -3,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
        color: theme.baseColor,
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: List.generate(widget.tabs.length, (index) {
          final isSelected = _currentIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _currentIndex = index);
                widget.onTabChanged?.call(index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                child: Neumorphic(
                  style: NeumorphicStyle(
                    depth: isSelected ? 4 : 0,
                    intensity: isSelected ? 0.7 : 0,
                    boxShape: NeumorphicBoxShape.roundRect(
                      BorderRadius.circular(12),
                    ),
                    color: isSelected ? theme.baseColor : Colors.transparent,
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: TextStyle(
                        color: isSelected ? accentColor : textColor.withOpacity(0.6),
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 14,
                      ),
                      child: Text(
                        widget.tabs[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class NeumorphicTabBarView extends StatefulWidget {
  final List<String> tabs;
  final List<Widget> views;
  final int initialIndex;
  final ValueChanged<int>? onTabChanged;

  const NeumorphicTabBarView({
    super.key,
    required this.tabs,
    required this.views,
    this.initialIndex = 0,
    this.onTabChanged,
  }) : assert(tabs.length == views.length, 'tabs and views must have equal length');

  @override
  State<NeumorphicTabBarView> createState() => _NeumorphicTabBarViewState();
}

class _NeumorphicTabBarViewState extends State<NeumorphicTabBarView> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    widget.onTabChanged?.call(index);
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    widget.onTabChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        NeumorphicTabBar(
          tabs: widget.tabs,
          initialIndex: _currentIndex,
          onTabChanged: _onTabChanged,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: widget.views,
          ),
        ),
      ],
    );
  }
}
