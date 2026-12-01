import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import 'favourites_controller.dart';

class FavouriteButton extends ConsumerWidget {
  const FavouriteButton({super.key, required this.songId, this.size = 30});

  final String songId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavourite = ref.watch(
      favouritesControllerProvider.select((f) => f.contains(songId)),
    );
    return IconButton(
      tooltip: AppLocalizations.of(context).favourite,
      iconSize: size,
      isSelected: isFavourite,
      icon: const Icon(Icons.favorite_border_rounded),
      selectedIcon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
      onPressed: () =>
          ref.read(favouritesControllerProvider.notifier).toggle(songId),
    );
  }
}
