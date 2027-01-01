import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import 'bidi_text.dart';
import '../theme/app_spacing.dart';

/// 40 × 40 rounded square icon button with the optional unread dot.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    required this.icon,
    required this.onPressed,
    this.dot = false,
    this.badgeCount,
    this.tooltip,
    this.size = 40,
    this.iconSize = 20,
    this.iconColor,
    this.semanticLabel,
    this.toggled,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool dot;
  final int? badgeCount;
  final String? tooltip;
  final double size;
  final double iconSize;

  /// Icon colour override, for example the amber filled favourite heart.
  final Color? iconColor;

  /// Screen-reader label; when set it replaces the tooltip semantics.
  final String? semanticLabel;

  /// Toggle state announced with [semanticLabel], when this is a toggle.
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final Widget button = SizedBox(
      width: size,
      height: size,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(size <= 36 ? 10 : 12),
          side: BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Icon(icon, size: iconSize, color: iconColor ?? AppColors.ink),
        ),
      ),
    );

    Widget result;
    if (badgeCount != null && badgeCount! > 0) {
      result = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          button,
          PositionedDirectional(
            top: -4,
            end: -4,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                '$badgeCount',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (!dot) {
      result = tooltip == null
          ? button
          : Tooltip(message: tooltip!, child: button);
    } else {
      result = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          button,
          PositionedDirectional(
            top: 3,
            end: 3,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      );
    }
    if (semanticLabel == null) {
      return result;
    }
    return Semantics(
      button: true,
      toggled: toggled,
      label: semanticLabel,
      child: ExcludeSemantics(child: result),
    );
  }
}

/// Shared 56 pt header row: optional circular back button, title and
/// trailing widgets.
class MarketoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MarketoAppBar({
    this.title,
    this.titleWidget,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.leading,
    this.centerTitle = false,
    super.key,
  });

  final String? title;
  final Widget? titleWidget;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? leading;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.headerHeight);

  @override
  Widget build(BuildContext context) {
    final Widget? titleChild =
        titleWidget ??
        (title == null
            ? null
            : Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ));

    return AppBar(
      toolbarHeight: AppSpacing.headerHeight,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: 60,
      leading: showBack || leading != null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.xl),
              child:
                  leading ??
                  Center(
                    child: CircleIconButton(
                      icon: Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_right
                          : Icons.chevron_left,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed:
                          onBack ??
                          () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/');
                            }
                          },
                    ),
                  ),
            )
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.xl),
              child: leading,
            ),
      titleSpacing: showBack ? 4 : AppSpacing.xl,
      centerTitle: centerTitle,
      title: titleChild,
      actions: <Widget>[
        if (trailing != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xl),
            child: trailing,
          ),
        if (trailing == null) const SizedBox(width: AppSpacing.xl),
      ],
    );
  }
}

/// Section title with an optional accent action at the trailing edge.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          if (actionLabel != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  actionLabel!,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Large page heading (H2 22/800) used under the status bar.
class PageHeading extends StatelessWidget {
  const PageHeading(this.text, {this.subtitle, this.trailing, super.key});

  final String text;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.35,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                      height: 1.7,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: AppSpacing.md),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Rounded pill chip used for category filters and quick filters.
class FilterPill extends StatelessWidget {
  const FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.height = 34,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.card,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? AppColors.tokens.onAmber : AppColors.muted,
                ),
                const SizedBox(width: 4),
              ],
              BidiText(
                label,
                // Long category names widen the pill instead of wrapping
                // onto a second line or being truncated.
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? AppColors.tokens.onAmber
                      : AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form field label used above every input.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// White rounded card with the 1 pt border used across the app.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.selected = false,
    this.radius = AppSpacing.radiusCard,
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool selected;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// Small status pill (24 pt high, radius 999).
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    this.fill,
    this.foreground,
    this.border,
    super.key,
  });

  final String label;
  final Color? fill;
  final Color? foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill ?? AppColors.accentTint,
        borderRadius: BorderRadius.circular(999),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: foreground ?? AppColors.accentInk,
        ),
      ),
    );
  }
}
