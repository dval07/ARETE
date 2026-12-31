import 'package:material_ui/material_ui.dart';

import '../theme/arete_colors.dart';
import '../theme/arete_tokens.dart';
import '../theme/arete_typography.dart';

class AreteDestination {
  const AreteDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Order must match the branches in [createAreteRouter].
const List<AreteDestination> areteDestinations = [
  AreteDestination(
    label: 'Pantheon',
    icon: Icons.account_balance_outlined,
    activeIcon: Icons.account_balance,
  ),
  AreteDestination(
    label: 'Arena',
    icon: Icons.fitness_center_outlined,
    activeIcon: Icons.fitness_center,
  ),
  AreteDestination(
    label: 'Armory',
    icon: Icons.shield_outlined,
    activeIcon: Icons.shield,
  ),
  AreteDestination(
    label: 'Chronicles',
    icon: Icons.insights_outlined,
    activeIcon: Icons.insights,
  ),
  AreteDestination(
    label: 'Legacy',
    icon: Icons.military_tech_outlined,
    activeIcon: Icons.military_tech,
  ),
];

/// Custom bottom navigation with a restrained gold active state.
class AreteBottomBar extends StatelessWidget {
  const AreteBottomBar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<AreteTokens>() ?? AreteTokens.standard;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final motion = reduceMotion ? Duration.zero : AreteMotion.fast;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AreteColors.obsidian,
        border: Border(
          top: BorderSide(
            color: AreteColors.bronzeLine,
            width: tokens.hairline,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < areteDestinations.length; i++)
                Expanded(
                  child: _NavItem(
                    destination: areteDestinations[i],
                    selected: i == currentIndex,
                    motion: motion,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.motion,
    required this.onTap,
  });

  final AreteDestination destination;
  final bool selected;
  final Duration motion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = selected
        ? AreteColors.imperialGold
        : AreteColors.mutedMarble;

    return Semantics(
      button: true,
      selected: selected,
      label: '${destination.label} tab',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          excludeFromSemantics: true,
          child: Column(
            children: [
              AnimatedContainer(
                duration: motion,
                curve: Curves.easeOutCubic,
                height: 2,
                width: selected ? 28 : 0,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: AreteColors.imperialGold,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected ? destination.activeIcon : destination.icon,
                      size: 22,
                      color: iconColor,
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: AnimatedDefaultTextStyle(
                        duration: motion,
                        curve: Curves.easeOutCubic,
                        style: TextStyle(
                          fontFamily: AreteTypography.bodyFamily,
                          fontSize: 10,
                          height: 1.1,
                          letterSpacing: 0.3,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: iconColor,
                        ),
                        child: Text(
                          destination.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
