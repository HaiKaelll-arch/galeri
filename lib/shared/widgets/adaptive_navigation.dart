import 'package:flutter/material.dart';
import '../../core/constants/app_breakpoints.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/design_tokens.dart';

/// NavDestination: Data class untuk setiap item navigasi
class NavDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// AdaptiveNavigation: Adaptive navigation shell yang secara otomatis
/// menyesuaikan komponen navigasi berdasarkan breakpoint layar:
/// - Mobile  (<600dp)   → NavigationBar (Bottom)
/// - Tablet  (600-1024dp) → NavigationRail (Side)
/// - Desktop (>1024dp) → NavigationDrawer (Sidebar)
class AdaptiveNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestination> destinations;
  final Widget body;
  final Widget? floatingActionButton;

  const AdaptiveNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.body,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (AppBreakpoints.isDesktop(width)) {
      return _DesktopLayout(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: destinations,
        floatingActionButton: floatingActionButton,
        child: body,
      );
    } else if (AppBreakpoints.isTablet(width)) {
      return _TabletLayout(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: destinations,
        floatingActionButton: floatingActionButton,
        child: body,
      );
    } else {
      return _MobileLayout(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: destinations,
        floatingActionButton: floatingActionButton,
        child: body,
      );
    }
  }
}

// ─── Mobile Layout: Bottom Navigation Bar ────────────────────────────────────

class _MobileLayout extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestination> destinations;
  final Widget child;
  final Widget? floatingActionButton;

  const _MobileLayout({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.child,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: AppMotion.medium1,
        switchInCurve: AppMotion.emphasizedDecelerate,
        switchOutCurve: AppMotion.emphasizedAccelerate,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: child,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
            )
            .toList(),
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}

// ─── Tablet Layout: Navigation Rail ──────────────────────────────────────────

class _TabletLayout extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestination> destinations;
  final Widget child;
  final Widget? floatingActionButton;

  const _TabletLayout({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.child,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            groupAlignment: -1.0,
            labelType: NavigationRailLabelType.selected,
            leading: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: floatingActionButton ??
                  FloatingActionButton(
                    onPressed: null,
                    mini: true,
                    backgroundColor: cs.primaryContainer,
                    foregroundColor: cs.onPrimaryContainer,
                    child: const Icon(Icons.add_photo_alternate_rounded, size: 20),
                  ),
            ),
            destinations: destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
                )
                .toList(),
          ),
          VerticalDivider(
            width: 1,
            thickness: 1,
            color: cs.outlineVariant,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.medium1,
              switchInCurve: AppMotion.emphasizedDecelerate,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: child,
              ),
              child: KeyedSubtree(
                key: ValueKey(selectedIndex),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Desktop Layout: Permanent Navigation Drawer / Sidebar ───────────────────

class _DesktopLayout extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestination> destinations;
  final Widget child;
  final Widget? floatingActionButton;

  const _DesktopLayout({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.child,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return Scaffold(
      body: Row(
        children: [
          // Permanent Sidebar
          SizedBox(
            width: 240,
            child: Container(
              color: cs.surfaceContainerLow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App Logo / Title
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.photo_library_rounded,
                            color: cs.onPrimaryContainer,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Galeri Premium',
                          style: tt.titleMedium?.copyWith(color: cs.onSurface),
                        ),
                      ],
                    ),
                  ),

                  if (floatingActionButton != null) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: floatingActionButton!,
                    ),
                  ],

                  // Navigation Items
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: destinations.length,
                      itemBuilder: (context, index) {
                        final d = destinations[index];
                        final isSelected = index == selectedIndex;

                        return AnimatedContainer(
                          duration: AppMotion.short4,
                          margin: const EdgeInsets.only(bottom: 2),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? cs.secondaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: ListTile(
                            leading: Icon(
                              isSelected ? d.selectedIcon : d.icon,
                              color: isSelected
                                  ? cs.onSecondaryContainer
                                  : cs.onSurfaceVariant,
                            ),
                            title: Text(
                              d.label,
                              style: tt.labelLarge?.copyWith(
                                color: isSelected
                                    ? cs.onSecondaryContainer
                                    : cs.onSurfaceVariant,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                            onTap: () => onDestinationSelected(index),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          VerticalDivider(width: 1, thickness: 1, color: cs.outlineVariant),

          // Main Content
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.medium1,
              switchInCurve: AppMotion.emphasizedDecelerate,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: child,
              ),
              child: KeyedSubtree(
                key: ValueKey(selectedIndex),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
