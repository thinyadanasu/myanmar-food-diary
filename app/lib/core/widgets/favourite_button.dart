import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

class FavouriteButton extends StatelessWidget {
  const FavouriteButton({
    super.key,
    required this.isFavourite,
    required this.onPressed,
  });

  final bool isFavourite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: isFavourite ? l10n.removeFavourite : l10n.addFavourite,
      style: IconButton.styleFrom(backgroundColor: AppColors.surface),
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_border,
        color: isFavourite ? AppColors.favourite : AppColors.inkMuted,
        size: 20,
      ),
    );
  }
}
