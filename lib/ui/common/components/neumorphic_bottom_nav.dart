import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';

class NeumorphicNavItem {
  final IconData icon;
  final String label;

  const NeumorphicNavItem({
    required this.icon,
    required this.label,
  });
}

class NeumorphicBottomNavBar extends StatelessWidget {
  final List<NeumorphicNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const NeumorphicBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!isNeumorphicStyle) {
      return _buildMaterialNav(context);
    }
    return _buildNeumorphicNav(context);
  }

  Widget _buildMaterialNav(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: items
          .map((item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.label,
              ))
          .toList(),
    );
  }

  Widget _buildNeumorphicNav(BuildContext context) {
    final theme = NeumorphicTheme.currentTheme(context);
    final accentColor = NeumorphicTheme.accentColor(context);
    final textColor = theme.defaultTextColor ??
        Theme.of(context).textTheme.bodyLarge?.color ??
        Colors.black;

    return Neumorphic(
      style: NeumorphicStyle(
        depth: 6,
        intensity: 0.65,
        boxShape: NeumorphicBoxShape.roundRect(
          const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        color: theme.baseColor,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = currentIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Neumorphic(
                          style: NeumorphicStyle(
                            depth: isSelected ? -3 : 0,
                            intensity: isSelected ? 0.6 : 0,
                            boxShape: const NeumorphicBoxShape.circle(),
                            color: isSelected
                                ? accentColor.withOpacity(0.1)
                                : Colors.transparent,
                          ),
                          padding: const EdgeInsets.all(10),
                          child: Icon(
                            item.icon,
                            size: 24,
                            color: isSelected
                                ? accentColor
                                : textColor.withOpacity(0.5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 250),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? accentColor
                                : textColor.withOpacity(0.5),
                          ),
                          child: Text(item.label),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class NeumorphicFAB extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;

  const NeumorphicFAB({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = color ?? Theme.of(context).colorScheme.primary;

    if (!isNeumorphicStyle) {
      return FloatingActionButton(
        onPressed: onPressed,
        backgroundColor: accentColor,
        child: Icon(icon, size: size * 0.43, color: Colors.white),
      );
    }

    return NeumorphicButton(
      onPressed: onPressed ?? () {},
      style: NeumorphicStyle(
        depth: 6,
        intensity: 0.7,
        boxShape: const NeumorphicBoxShape.circle(),
        color: accentColor,
      ),
      padding: EdgeInsets.all(size * 0.28),
      child: Icon(icon, size: size * 0.43, color: Colors.white),
    );
  }
}

class NeumorphicScaffold extends StatefulWidget {
  final List<NeumorphicNavItem> items;
  final List<Widget> views;
  final int initialIndex;
  final NeumorphicFAB? floatingActionButton;
  final ValueChanged<int>? onTabChanged;

  const NeumorphicScaffold({
    super.key,
    required this.items,
    required this.views,
    this.initialIndex = 0,
    this.floatingActionButton,
    this.onTabChanged,
  }) : assert(items.length == views.length, 'items and views must have equal length');

  @override
  State<NeumorphicScaffold> createState() => _NeumorphicScaffoldState();
}

class _NeumorphicScaffoldState extends State<NeumorphicScaffold> {
  late int _currentIndex;
  late PageController _pageController;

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

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    widget.onTabChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
          widget.onTabChanged?.call(index);
        },
        children: widget.views,
      ),
      bottomNavigationBar: NeumorphicBottomNavBar(
        items: widget.items,
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
      floatingActionButton: widget.floatingActionButton,
    );
  }
}
