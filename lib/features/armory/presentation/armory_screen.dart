import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/arete_colors.dart';
import '../../../core/widgets/arete_brand_header.dart';
import '../../../core/widgets/ornamental_divider.dart';
import '../application/exercise_library_controller.dart';
import '../domain/exercise.dart';
import '../domain/exercise_library.dart';
import 'widgets/custom_exercise_dialog.dart';
import 'widgets/exercise_details_sheet.dart';

class ArmoryScreen extends ConsumerStatefulWidget {
  const ArmoryScreen({super.key});

  @override
  ConsumerState<ArmoryScreen> createState() => _ArmoryScreenState();
}

class _ArmoryScreenState extends ConsumerState<ArmoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _muscleGroup = 'All';
  String _equipment = 'All';
  bool _favouritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createCustom() async {
    final created = await showDialog<Exercise>(
      context: context,
      builder: (_) => const CustomExerciseDialog(),
    );
    if (created == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${created.name}" to your library.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final libraryAsync = ref.watch(exerciseLibraryProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createCustom,
        icon: const Icon(Icons.add),
        label: const Text('Custom'),
      ),
      body: SafeArea(
        bottom: false,
        child: libraryAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Text(
              'Could not load the exercise library.',
              style: text.bodyLarge,
            ),
          ),
          data: (library) => _buildLibrary(context, library),
        ),
      ),
    );
  }

  Widget _buildLibrary(BuildContext context, ExerciseLibraryState library) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final filtered = filterExercises(
      library.allExercises,
      query: _query,
      muscleGroup: _muscleGroup,
      equipment: _equipment,
      favouritesOnly: _favouritesOnly,
      favouriteIds: library.favouriteIds,
    );
    final showQuickSections =
        _query.trim().isEmpty &&
        _muscleGroup == 'All' &&
        _equipment == 'All' &&
        !_favouritesOnly;
    final favourites = library.favouriteExercises;
    final recent = library.recentExercises;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
      children: [
        const AreteBrandHeader(),
        const SizedBox(height: 32),
        Text(
          'ARMORY',
          style: text.labelMedium?.copyWith(
            color: AreteColors.imperialGold,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 8),
        Text('The exercise library', style: text.headlineLarge),
        const SizedBox(height: 16),
        const OrnamentalDivider(),
        const SizedBox(height: 16),
        Text(
          '${library.allExercises.length} movements ready offline. '
          'Filter by muscle group or equipment, save favourites, and add your '
          'own.',
          style: text.bodyMedium?.copyWith(color: AreteColors.mutedMarble),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search exercises',
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            isDense: true,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        _FilterRow(
          options: ['All', ...muscleGroups],
          selected: _muscleGroup,
          onSelected: (value) => setState(() => _muscleGroup = value),
        ),
        const SizedBox(height: 8),
        _FilterRow(
          options: ['All', ...equipmentTypes],
          selected: _equipment,
          onSelected: (value) => setState(() => _equipment = value),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: FilterChip(
            avatar: Icon(
              _favouritesOnly ? Icons.star : Icons.star_border,
              size: 18,
              color: AreteColors.imperialGold,
            ),
            label: const Text('Favourites only'),
            selected: _favouritesOnly,
            onSelected: (value) => setState(() => _favouritesOnly = value),
          ),
        ),
        const SizedBox(height: 20),
        if (showQuickSections && favourites.isNotEmpty) ...[
          _SectionLabel('FAVOURITES'),
          for (final exercise in favourites)
            _ExerciseCard(
              exercise: exercise,
              isFavourite: true,
              onToggleFavourite: () => ref
                  .read(exerciseLibraryProvider.notifier)
                  .toggleFavourite(exercise.id),
              onTap: () => showExerciseDetailsSheet(context, exercise),
            ),
          const SizedBox(height: 16),
        ],
        if (showQuickSections && recent.isNotEmpty) ...[
          _SectionLabel('RECENT'),
          for (final exercise in recent)
            _ExerciseCard(
              exercise: exercise,
              isFavourite: library.favouriteIds.contains(exercise.id),
              onToggleFavourite: () => ref
                  .read(exerciseLibraryProvider.notifier)
                  .toggleFavourite(exercise.id),
              onTap: () => showExerciseDetailsSheet(context, exercise),
            ),
          const SizedBox(height: 16),
        ],
        _SectionLabel(
          showQuickSections
              ? 'ALL EXERCISES'
              : '${filtered.length} '
                    '${filtered.length == 1 ? 'RESULT' : 'RESULTS'}',
        ),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(
              _favouritesOnly
                  ? 'No favourite exercises match these filters. Tap the star '
                        'on an exercise to save it here.'
                  : 'No exercises match these filters.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AreteColors.mutedMarble),
            ),
          )
        else
          for (final exercise in filtered)
            _ExerciseCard(
              exercise: exercise,
              isFavourite: library.favouriteIds.contains(exercise.id),
              onToggleFavourite: () => ref
                  .read(exerciseLibraryProvider.notifier)
                  .toggleFavourite(exercise.id),
              onTap: () => showExerciseDetailsSheet(context, exercise),
            ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AreteColors.imperialGold, letterSpacing: 1.8),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          return ChoiceChip(
            label: Text(option),
            selected: selected == option,
            onSelected: (_) => onSelected(option),
          );
        },
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.isFavourite,
    required this.onToggleFavourite,
    required this.onTap,
  });

  final Exercise exercise;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: AreteColors.highSurface,
            child: Text(
              exercise.name.isEmpty ? '?' : exercise.name[0].toUpperCase(),
              style: text.titleSmall?.copyWith(color: AreteColors.imperialGold),
            ),
          ),
          title: Text(exercise.name, style: text.titleMedium),
          subtitle: Text(
            '${exercise.muscleGroup} · ${exercise.equipment}'
            '${exercise.isCustom ? ' · Custom' : ''}',
            style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
          ),
          trailing: IconButton(
            tooltip: isFavourite
                ? 'Remove from favourites'
                : 'Add to favourites',
            onPressed: onToggleFavourite,
            icon: Icon(
              isFavourite ? Icons.star : Icons.star_border,
              color: isFavourite
                  ? AreteColors.imperialGold
                  : AreteColors.mutedMarble,
            ),
          ),
        ),
      ),
    );
  }
}
