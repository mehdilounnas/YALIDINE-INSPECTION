import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/y_theme.dart';
import '../models/user.dart';

// ── YALIDINE LOGO ─────────────────────────────────────────
class YLogo extends StatelessWidget {
  final double height;
  final Color? color;
  const YLogo({super.key, this.height = 32, this.color});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/yalidine_logo.png',
    height: height,
    color: color,
    fit: BoxFit.contain,
  );
}

// ── AVATAR ────────────────────────────────────────────────
class YAvatar extends StatelessWidget {
  final AppUser? user;
  final double size;
  const YAvatar({super.key, this.user, this.size = 44});

  @override
  Widget build(BuildContext context) {
    if (user?.photoPath != null && File(user!.photoPath!).existsSync()) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: FileImage(File(user!.photoPath!)),
      );
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: YTheme.white.withOpacity(0.2),
      child: Text(
        user?.initials ?? 'Y',
        style: GoogleFonts.inter(
          color: YTheme.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

// ── STATUS BADGE ──────────────────────────────────────────
class YStatusBadge extends StatelessWidget {
  final String? statut;
  const YStatusBadge({super.key, this.statut});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    switch (statut) {
      case 'Conforme':
        color = YTheme.success; icon = Icons.check_circle_outline;
        break;
      case 'Sous réserve':
        color = YTheme.warning; icon = Icons.warning_amber_outlined;
        break;
      case 'Non conforme':
        color = YTheme.danger; icon = Icons.cancel_outlined;
        break;
      default:
        color = YTheme.inkFaint; icon = Icons.remove_circle_outline;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        SizedBox(width: 4),
        Text(
          statut ?? 'Non inspecté',
          style: GoogleFonts.inter(
              fontSize: 11, color: color, fontWeight: FontWeight.w600),
        ),
      ]),
    );
  }
}

// ── STAT CARD ─────────────────────────────────────────────
class YStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const YStatCard({super.key, required this.label, required this.value,
      required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        SizedBox(height: 8),
        Text(value, style: GoogleFonts.inter(
            fontSize: 26, fontWeight: FontWeight.w800,
            color: color, height: 1)),
        SizedBox(height: 3),
        Text(label, style: GoogleFonts.inter(
            fontSize: 11, fontWeight: FontWeight.w500,
            color: color.withOpacity(0.75)),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

// ── SECTION HEADER ────────────────────────────────────────
class YSectionHeader extends StatelessWidget {
  final String title;
  final Widget? action;
  const YSectionHeader({super.key, required this.title, this.action});

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: GoogleFonts.inter(
        fontSize: 16, fontWeight: FontWeight.w700,
        color: YTheme.ink, letterSpacing: -0.3))),
    if (action != null) action!,
  ]);
}

// ── CARD ──────────────────────────────────────────────────
class YCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  const YCard({super.key, required this.child, this.padding,
      this.onTap, this.borderColor});

  @override
  Widget build(BuildContext context) => Material(
    color: YTheme.card,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: padding ?? EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor ?? YTheme.divider),
        ),
        child: child,
      ),
    ),
  );
}

// ── INPUT FIELD WRAPPER ───────────────────────────────────
class YField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final int maxLines;
  final String? initialValue;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  const YField({super.key, required this.label, this.hint, this.controller,
      this.keyboardType, this.validator, this.onChanged, this.prefixIcon,
      this.suffixIcon, this.obscureText = false, this.maxLines = 1,
      this.initialValue, this.textCapitalization = TextCapitalization.none,
      this.textInputAction});

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: initialValue,
    keyboardType: keyboardType,
    validator: validator,
    onChanged: onChanged,
    obscureText: obscureText,
    maxLines: maxLines,
    textCapitalization: textCapitalization,
    textInputAction: textInputAction,
    style: GoogleFonts.inter(fontSize: 14, color: YTheme.ink),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    ),
  );
}

// ── DIVIDER ───────────────────────────────────────────────
class YDivider extends StatelessWidget {
  const YDivider({super.key});
  @override
  Widget build(BuildContext context) => Divider(height: 1, color: YTheme.divider);
}

// ── LOADING ───────────────────────────────────────────────
class YLoading extends StatelessWidget {
  const YLoading({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      CircularProgressIndicator(color: YTheme.red, strokeWidth: 2.5),
      SizedBox(height: 14),
      Text('Chargement...', style: GoogleFonts.inter(
          fontSize: 13, color: YTheme.inkSoft)),
    ]),
  );
}

// ── EMPTY STATE ───────────────────────────────────────────
class YEmptyState extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const YEmptyState({super.key, required this.message,
      this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 72, height: 72,
          decoration: BoxDecoration(
              color: YTheme.divider, shape: BoxShape.circle),
          child: Icon(Icons.inbox_outlined, size: 32, color: YTheme.inkFaint),
        ),
        SizedBox(height: 16),
        Text(message, style: GoogleFonts.inter(
            color: YTheme.inkSoft, fontSize: 14),
            textAlign: TextAlign.center),
        if (actionLabel != null) ...[
          SizedBox(height: 20),
          ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ]),
    ),
  );
}

// ── PILL BUTTON ───────────────────────────────────────────
class YPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const YPill({super.key, required this.label, required this.selected,
      required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: Duration(milliseconds: 150),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: selected ? color : YTheme.divider, width: 1.5),
      ),
      child: Text(label, style: GoogleFonts.inter(
          fontSize: 11,
          color: selected ? Colors.white : YTheme.inkSoft,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
    ),
  );
}
