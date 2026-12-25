import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GreenPillButton extends StatelessWidget {
  const GreenPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.fullWidth = false,
    this.minimumSize = const Size(0, 32),
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
  }) : _outlined = false;

  const GreenPillButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
  }) : _outlined = true,
       fullWidth = false,
       minimumSize = const Size(0, 28),
       padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4);

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final bool fullWidth;
  final Size minimumSize;
  final EdgeInsetsGeometry padding;
  final bool _outlined;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: _outlined ? AppColors.ink : AppColors.surface,
      disabledForegroundColor: AppColors.surface.withValues(alpha: .8),
      padding: EdgeInsets.zero,
      minimumSize: minimumSize,
      shape: const StadiumBorder(),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Ink(
      decoration: _outlined
          ? ShapeDecoration(
              color: AppColors.mintSearchBg,
              shape: StadiumBorder(
                side: BorderSide(
                  color: AppColors.actionGreenDark.withValues(alpha: .24),
                ),
              ),
            )
          : ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.qrisContactTop.withValues(
                    alpha: onPressed == null ? .42 : 1,
                  ),
                  AppColors.qrisContactBottom.withValues(
                    alpha: onPressed == null ? .42 : 1,
                  ),
                ],
              ),
              shape: const StadiumBorder(),
            ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minimumSize.width,
          minHeight: minimumSize.height,
        ),
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: _outlined ? FontWeight.w600 : FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              if (trailingIcon case final icon?) ...[
                const SizedBox(width: 5),
                Icon(
                  icon,
                  size: _outlined ? 13 : 15,
                  color: _outlined ? AppColors.actionGreenDark : null,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
