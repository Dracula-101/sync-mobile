import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sync/core/theme/app_colors.dart';

class SyncSliverAppBar extends StatelessWidget {
  final String? title;
  final bool showLogo;
  final List<Widget>? actions;
  final Widget? flexibleSpace;
  final double expandedHeight;
  final bool pinned;
  final bool floating;
  final bool snap;
  final Widget? bottom;
  final double? bottomHeight;

  const SyncSliverAppBar({
    super.key,
    this.title,
    this.showLogo = false,
    this.actions,
    this.flexibleSpace,
    this.expandedHeight = kToolbarHeight + 16,
    this.pinned = true,
    this.floating = false,
    this.snap = false,
    this.bottom,
    this.bottomHeight,
  });

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: pinned,
      floating: floating,
      snap: snap,
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      title: showLogo
          ? Text(
              'Sync',
              style: GoogleFonts.nunito(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            )
          : title != null
              ? Text(
                  title!,
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : null,
      actions: actions,
      flexibleSpace: flexibleSpace ??
          FlexibleSpaceBar(
            background: Container(color: background),
          ),
      bottom: bottom != null
          ? PreferredSize(
              preferredSize: Size.fromHeight(bottomHeight ?? 48),
              child: bottom!,
            )
          : null,
    );
  }
}
