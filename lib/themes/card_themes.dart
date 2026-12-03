import 'package:flutter/material.dart';

/// 卡片强调装饰的样式，供卡片视图按需渲染。
enum CardAccentStyle {
  none,
  leftBar,
  topStrip,
  doubleBorder,
  neonGlow,
}

/// 卡片外观定义。
///
/// 应用只内置一套默认皮肤（[CardThemes.defaultTheme]），不提供运行时切换。
/// 字段保留完整描述能力，便于将来调整配色时不必改动渲染层。
class CardThemePreset {
  final String id;
  final String name;
  final String subtitle;
  final bool isDark;
  final Color scaffoldBackground;
  final Color cardBackground;
  final List<Color>? cardGradient;
  final Color titleColor;
  final Color bodyColor;
  final Color mutedColor;
  final Color accentColor;
  final Color badgeBackground;
  final Color badgeTextColor;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final double elevation;
  final Color codeBackground;
  final Color quoteBorderColor;
  final CardAccentStyle accentStyle;

  const CardThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.isDark,
    required this.scaffoldBackground,
    required this.cardBackground,
    this.cardGradient,
    required this.titleColor,
    required this.bodyColor,
    required this.mutedColor,
    required this.accentColor,
    required this.badgeBackground,
    required this.badgeTextColor,
    required this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius = 16.0,
    this.elevation = 2.0,
    required this.codeBackground,
    required this.quoteBorderColor,
    this.accentStyle = CardAccentStyle.none,
  });

  String colorToHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }
}

class CardThemes {
  /// 唯一的默认皮肤：极简白瓷。
  static const CardThemePreset defaultTheme = CardThemePreset(
    id: 'default_porcelain',
    name: '默认皮肤',
    subtitle: '清爽留白，专注阅读',
    isDark: false,
    scaffoldBackground: Color(0xFFF4F6FA),
    cardBackground: Color(0xFFFFFFFF),
    titleColor: Color(0xFF111827),
    bodyColor: Color(0xFF374151),
    mutedColor: Color(0xFF6B7280),
    accentColor: Color(0xFF3B82F6),
    badgeBackground: Color(0xFFEFF6FF),
    badgeTextColor: Color(0xFF1D4ED8),
    borderColor: Color(0xFFE5E7EB),
    borderRadius: 16,
    elevation: 2,
    codeBackground: Color(0xFFF3F4F6),
    quoteBorderColor: Color(0xFF3B82F6),
    accentStyle: CardAccentStyle.topStrip,
  );
}
