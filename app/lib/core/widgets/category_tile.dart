import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

const _icons = <String, IconData>{
  'ramen_dining': Icons.ramen_dining,
  'soup_kitchen': Icons.soup_kitchen,
  'eco': Icons.eco,
  'local_cafe': Icons.local_cafe,
  'cookie': Icons.cookie,
  'icecream': Icons.icecream,
  'free_breakfast': Icons.free_breakfast,
  'public': Icons.public,
};

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.label,
    required this.iconName,
    this.onTap,
  });

  final String label;
  final String iconName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.oliveLight,
                child: Icon(
                  _icons[iconName] ?? Icons.restaurant_menu,
                  color: AppColors.oliveDark,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
