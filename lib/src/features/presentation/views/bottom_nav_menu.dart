import 'package:flutter/material.dart';

import 'package:lazervault/core/config/locale_gating.dart';
import 'package:lazervault/src/features/presentation/views/dashboard/dashboard_tabs.dart';

/// The app's bottom navigation.
///
/// WHY THIS IS A FLAT BAR AND NOT MotionTabBar.
/// MotionTabBar floated the SELECTED tab's icon UP in a circle that protruded
/// ABOVE the bar — and that protrusion sat over whatever was just above the
/// nav, including a focused text field / message composer on the assistant
/// screens. Reported as "the selection covers the text fields; use a
/// downward-facing selection instead". So selection now stays INSIDE the bar:
/// a flat pill behind the selected icon, nothing rising over the content.
///
/// The public API (initialIndex / onTabChange / barColor / foregroundColor) is
/// unchanged, so the dashboard that mounts this needs no edit.
class BottomNavMenu extends StatefulWidget {
  final int initialIndex;
  final void Function(int) onTabChange;

  /// THE BAR'S GROUND, so one nav can serve a light page and a dark one. The
  /// dark assistant pages pass #1E1E1E; everything else gets the default white.
  final Color? barColor;

  /// Label/idle-icon colour. Defaults suit a white bar; the dark pages pass
  /// their own so the labels do not vanish into the ground.
  final Color? foregroundColor;

  const BottomNavMenu({
    super.key,
    required this.initialIndex,
    required this.onTabChange,
    this.barColor,
    this.foregroundColor,
  });

  @override
  State<BottomNavMenu> createState() => _BottomNavMenuState();
}

class _BottomNavMenuState extends State<BottomNavMenu> {
  late int _selectedIndex;

  static const Color _selectedColor = Colors.indigo;

  static final List<String> _labels =
      kDashboardTabs.map((t) => t.label).toList(growable: false);

  /// Icons for the CURRENT region: a destination this region cannot use shows
  /// a padlock in place of its glyph. Read per build because the region
  /// changes at runtime when the user switches account. The entry is REPLACED,
  /// never removed — the nav is addressed by index (deep links / receipt
  /// returns pass `initialTab`), so dropping one would retarget those links.
  List<IconData> get _icons => [
        for (final t in kDashboardTabs)
          LocaleGating.navAllowed(t.label)
              ? t.icon
              : Icons.lock_outline_rounded,
      ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant BottomNavMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex &&
        _selectedIndex != widget.initialIndex) {
      setState(() => _selectedIndex = widget.initialIndex);
    }
  }

  void _onTabItemSelected(int value) {
    // Do NOT move the highlight for a destination we are about to refuse.
    // The parent blocks the navigation and explains why; moving the indicator
    // onto a tab that never opened reads as a broken nav rather than a withheld
    // feature.
    if (!LocaleGating.navAllowed(dashboardTabLabel(value))) {
      widget.onTabChange(value); // parent shows the region message
      return;
    }
    setState(() => _selectedIndex = value);
    widget.onTabChange(value);
  }

  @override
  Widget build(BuildContext context) {
    final Color barColor = widget.barColor ?? Colors.white;
    final Color idleColor =
        widget.foregroundColor?.withValues(alpha: 0.65) ?? Colors.grey.shade400;
    final Color labelColor = widget.foregroundColor ?? Colors.black;
    final List<IconData> icons = _icons;

    return Material(
      color: barColor,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (int i = 0; i < _labels.length; i++)
                _NavItem(
                  icon: icons[i],
                  label: _labels[i],
                  selected: _selectedIndex == i,
                  selectedColor: _selectedColor,
                  idleColor: idleColor,
                  labelColor: labelColor,
                  onTap: () => _onTabItemSelected(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tab: icon in a flat pill (highlighted when selected) above its label.
/// Everything stays within the bar's bounds — the selected state sinks in with
/// a tinted pill rather than floating up over the page.
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color selectedColor;
  final Color idleColor;
  final Color labelColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.idleColor,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: selectedColor.withValues(alpha: 0.12),
        highlightColor: selectedColor.withValues(alpha: 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Selected item: a raised circular icon with a CURVED-BOTTOM
            // highlight (echoing the old curved nav), drawn entirely INSIDE the
            // bar so it never protrudes over the chat composer — the reason the
            // old floating/notched bar was removed.
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: selected ? 46 : 40,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? selectedColor.withValues(alpha: 0.16)
                    : Colors.transparent,
                // Gently curved top, strongly curved bottom = the "curved
                // bottom on the selected item" look.
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                  bottomLeft: Radius.circular(26),
                  bottomRight: Radius.circular(26),
                ),
                border: selected
                    ? Border.all(
                        color: selectedColor.withValues(alpha: 0.45),
                        width: 1)
                    : null,
              ),
              child: Icon(
                icon,
                size: selected ? 26 : 24,
                color: selected ? selectedColor : idleColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: selected
                    ? selectedColor
                    : labelColor.withValues(alpha: 0.8),
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
