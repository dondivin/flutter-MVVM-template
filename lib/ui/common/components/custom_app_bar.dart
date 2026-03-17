import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:template_project/ui/common/components/app_gradient.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final bool showLogo;
  final List<Widget>? actions;
  final String? logoPath;
  final VoidCallback onOpenDrawer;
  final VoidCallback? onBackTapped;

  const CustomAppBar({
    super.key,
    this.title = '',
    this.showBack = false,
    this.showLogo = false,
    this.actions,
    this.logoPath,
    required this.onOpenDrawer,
    this.onBackTapped,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppGradients.primaryGradientBox(context),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  onPressed: onBackTapped ?? () => Navigator.of(context).pop(),
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowLeft01,
                    color: Colors.white,
                    size: 24,
                  ),
                )
              else
                IconButton(
                  onPressed: onOpenDrawer,
                  icon: const Icon(Icons.menu, color: Colors.white),
                ),
              if (showLogo && logoPath != null)
                Padding(
                  padding: const EdgeInsets.only(left: 4.0),
                  child: Image.asset(
                    logoPath!,
                    height: 32,
                  ),
                ),
              if (title.isNotEmpty)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
              else
                const Spacer(),
              if (actions != null) ...actions!,
            ],
          ),
        ),
      ),
    );
  }
}
