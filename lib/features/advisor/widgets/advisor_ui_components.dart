import 'package:flutter/material.dart';

class AdvisorColors {
  AdvisorColors._();

  static const canvas = Color(0xFFFCFBF9);
  static const ink = Color(0xFF30221E);
  static const secondary = Color(0xFF817672);
  static const accent = Color(0xFFC45E3D);
  static const accentSoft = Color(0xFFFBE9E1);
  static const border = Color(0xFFEAE5E2);
  static const success = Color(0xFF60754A);
  static const successSoft = Color(0xFFEEF2E7);
}

class AdvisorAvatar extends StatelessWidget {
  const AdvisorAvatar({
    super.key,
    required this.name,
    this.radius = 24,
    this.imageUrl,
  });

  final String name;
  final double radius;
  final String? imageUrl;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    return parts.length == 1
        ? parts.first.substring(0, 1).toUpperCase()
        : '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFF1E8E3),
      foregroundImage: imageUrl == null ? null : NetworkImage(imageUrl!),
      child: imageUrl == null
          ? Text(
              _initials,
              style: TextStyle(
                color: AdvisorColors.accent,
                fontSize: radius * 0.72,
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
    );
  }
}

class AdvisorSurfaceCard extends StatelessWidget {
  const AdvisorSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdvisorColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AdvisorColors.ink.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AdvisorSectionHeader extends StatelessWidget {
  const AdvisorSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AdvisorColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AdvisorColors.accent,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

class AdvisorBottomNavigation extends StatelessWidget {
  const AdvisorBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_outlined, 'Inicio'),
    (Icons.calendar_month_outlined, 'Agenda'),
    (Icons.people_outline, 'Clientes'),
    (Icons.person_outline, 'Perfil'),
    (Icons.chat_bubble_outline_rounded, 'Chat'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        9,
        12,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AdvisorColors.border)),
        boxShadow: [
          BoxShadow(
            color: AdvisorColors.ink.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (index) {
          final selected = currentIndex == index;
          final (icon, label) = _items[index];
          final color = selected ? AdvisorColors.accent : AdvisorColors.ink;
          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 23, color: color),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class AdvisorPrimaryButton extends StatelessWidget {
  const AdvisorPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AdvisorColors.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}

class AdvisorFormSection extends StatelessWidget {
  const AdvisorFormSection({
    super.key,
    required this.title,
    required this.child,
    this.helper,
  });

  final String title;
  final Widget child;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AdvisorColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          child,
          if (helper != null) ...[
            const SizedBox(height: 9),
            Text(
              helper!,
              style: const TextStyle(
                color: AdvisorColors.secondary,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AdvisorChoiceChip extends StatelessWidget {
  const AdvisorChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AdvisorColors.accent,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? AdvisorColors.accent : AdvisorColors.border,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AdvisorColors.ink,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
