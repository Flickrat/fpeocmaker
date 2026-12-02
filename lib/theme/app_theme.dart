import 'package:flutter/material.dart';

class AppColors {
  static const Color bgCream = Color(0xFFFFFAF1);
  static const Color primaryOrange = Color(0xFFDF6A30);
  static const Color darkBorder = Color(0xFF141414);
  static const Color lightOrange = Color(0xFFFFEDE2);
  static const Color cardWhite = Colors.white;
  static const Color textDark = Color(0xFF1F1F1F);
  static const Color textMuted = Color(0xFF757575);
  static const Color divider = Color(0xFFE8E0D5);
  static const Color danger = Color(0xFFE53935);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgCream,
      fontFamily: 'PoppinsMedium',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryOrange,
        primary: AppColors.primaryOrange,
        surface: AppColors.bgCream,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textDark,
      ),
    );
  }
}

/// Neo-brutalist cartoon button matching `bg_btn_orange.xml` (#DF6A30 with #141414 2dp offset shadow).
class CartoonButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color textColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Widget? leading;

  const CartoonButton({
    super.key,
    required this.label,
    this.onTap,
    this.backgroundColor = AppColors.primaryOrange,
    this.textColor = Colors.white,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.darkBorder, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: AppColors.darkBorder,
              offset: Offset(2, 3),
              blurRadius: 0,
            ),
          ],
        ),
        padding: padding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined cartoon text matching `GradientStrokeTextView`.
class OutlinedStrokeText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;
  final TextAlign textAlign;

  const OutlinedStrokeText({
    super.key,
    required this.text,
    this.fontSize = 22,
    this.fillColor = Colors.white,
    this.strokeColor = AppColors.primaryOrange,
    this.strokeWidth = 4,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..color = strokeColor,
          ),
        ),
        Text(
          text,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: fillColor,
          ),
        ),
      ],
    );
  }
}
