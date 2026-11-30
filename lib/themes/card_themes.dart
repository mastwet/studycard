import 'package:flutter/material.dart';

enum CardAccentStyle {
  none,
  leftBar,
  topStrip,
  doubleBorder,
  neonGlow,
}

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
  static const List<CardThemePreset> presets = [
    // 1. 极简白瓷
    CardThemePreset(
      id: 'minimal_porcelain',
      name: '极简白瓷',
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
    ),

    // 2. 暖纸书签
    CardThemePreset(
      id: 'warm_parchment',
      name: '暖纸书签',
      subtitle: '米黄纸张，护眼温润',
      isDark: false,
      scaffoldBackground: Color(0xFFF3ECE0),
      cardBackground: Color(0xFFFDF8EE),
      titleColor: Color(0xFF3E2723),
      bodyColor: Color(0xFF5D4037),
      mutedColor: Color(0xFF8D6E63),
      accentColor: Color(0xFFC25934),
      badgeBackground: Color(0xFFF8E6DC),
      badgeTextColor: Color(0xFF9A3412),
      borderColor: Color(0xFFE6D7C3),
      borderRadius: 14,
      elevation: 1.5,
      codeBackground: Color(0xFFF4EAD8),
      quoteBorderColor: Color(0xFFC25934),
      accentStyle: CardAccentStyle.leftBar,
    ),

    // 3. 深夜护眼
    CardThemePreset(
      id: 'midnight_slate',
      name: '深夜护眼',
      subtitle: '低眩光深色，夜间复习',
      isDark: true,
      scaffoldBackground: Color(0xFF0F172A),
      cardBackground: Color(0xFF1E293B),
      titleColor: Color(0xFFF8FAFC),
      bodyColor: Color(0xFFCBD5E1),
      mutedColor: Color(0xFF94A3B8),
      accentColor: Color(0xFF38BDF8),
      badgeBackground: Color(0xFF0C4A6E),
      badgeTextColor: Color(0xFF7DD3FC),
      borderColor: Color(0xFF334155),
      borderRadius: 16,
      elevation: 3,
      codeBackground: Color(0xFF0F172A),
      quoteBorderColor: Color(0xFF38BDF8),
      accentStyle: CardAccentStyle.leftBar,
    ),

    // 4. 森林抹茶
    CardThemePreset(
      id: 'matcha_forest',
      name: '森林抹茶',
      subtitle: '自然绿意，舒缓记忆',
      isDark: false,
      scaffoldBackground: Color(0xFFEAF3EC),
      cardBackground: Color(0xFFF7FBF8),
      titleColor: Color(0xFF14532D),
      bodyColor: Color(0xFF1F4E33),
      mutedColor: Color(0xFF4D7C5F),
      accentColor: Color(0xFF16A34A),
      badgeBackground: Color(0xFFDCFCE7),
      badgeTextColor: Color(0xFF15803D),
      borderColor: Color(0xFFBBF7D0),
      borderRadius: 18,
      elevation: 1.5,
      codeBackground: Color(0xFFECFDF5),
      quoteBorderColor: Color(0xFF16A34A),
      accentStyle: CardAccentStyle.leftBar,
    ),

    // 5. 樱花手账
    CardThemePreset(
      id: 'sakura_journal',
      name: '樱花手账',
      subtitle: '柔和粉调，轻盈笔记',
      isDark: false,
      scaffoldBackground: Color(0xFFFDF2F6),
      cardBackground: Color(0xFFFFFFFF),
      cardGradient: [Color(0xFFFFFFFF), Color(0xFFFFF5F8)],
      titleColor: Color(0xFF831843),
      bodyColor: Color(0xFF4A2538),
      mutedColor: Color(0xFF9D5C76),
      accentColor: Color(0xFFEC4899),
      badgeBackground: Color(0xFFFCE7F3),
      badgeTextColor: Color(0xFFBE185D),
      borderColor: Color(0xFFFBCFE8),
      borderRadius: 20,
      elevation: 2,
      codeBackground: Color(0xFFFDF2F8),
      quoteBorderColor: Color(0xFFEC4899),
      accentStyle: CardAccentStyle.topStrip,
    ),

    // 6. 海洋微风
    CardThemePreset(
      id: 'ocean_breeze',
      name: '海洋微风',
      subtitle: '清新蓝青渐变，思路通透',
      isDark: false,
      scaffoldBackground: Color(0xFFE8F4F8),
      cardBackground: Color(0xFFF4FBFF),
      cardGradient: [Color(0xFFFFFFFF), Color(0xFFE6F6FE)],
      titleColor: Color(0xFF0C4A6E),
      bodyColor: Color(0xFF1E3A5F),
      mutedColor: Color(0xFF537A96),
      accentColor: Color(0xFF0284C7),
      badgeBackground: Color(0xFFE0F2FE),
      badgeTextColor: Color(0xFF0369A1),
      borderColor: Color(0xFFBAE6FD),
      borderRadius: 18,
      elevation: 2,
      codeBackground: Color(0xFFE0F2FE),
      quoteBorderColor: Color(0xFF0284C7),
      accentStyle: CardAccentStyle.topStrip,
    ),

    // 7. 复古牛皮纸
    CardThemePreset(
      id: 'vintage_kraft',
      name: '复古牛皮纸',
      subtitle: '经典索引卡，质感边框',
      isDark: false,
      scaffoldBackground: Color(0xFFE5D8C0),
      cardBackground: Color(0xFFF2E6D0),
      titleColor: Color(0xFF3B2314),
      bodyColor: Color(0xFF4E342E),
      mutedColor: Color(0xFF795548),
      accentColor: Color(0xFF8D4925),
      badgeBackground: Color(0xFFE4CFAF),
      badgeTextColor: Color(0xFF5D2E14),
      borderColor: Color(0xFFC4A484),
      borderWidth: 1.5,
      borderRadius: 10,
      elevation: 1,
      codeBackground: Color(0xFFE8D7BA),
      quoteBorderColor: Color(0xFF8D4925),
      accentStyle: CardAccentStyle.doubleBorder,
    ),

    // 8. 赛博霓虹
    CardThemePreset(
      id: 'cyber_neon',
      name: '赛博霓虹',
      subtitle: '暗黑科技，代码卡片利器',
      isDark: true,
      scaffoldBackground: Color(0xFF090B14),
      cardBackground: Color(0xFF121629),
      cardGradient: [Color(0xFF141933), Color(0xFF0E1224)],
      titleColor: Color(0xFF22D3EE),
      bodyColor: Color(0xFFE2E8F0),
      mutedColor: Color(0xFF94A3B8),
      accentColor: Color(0xFFE879F9),
      badgeBackground: Color(0xFF2E1065),
      badgeTextColor: Color(0xFFF0ABFC),
      borderColor: Color(0xFF22D3EE),
      borderWidth: 1.2,
      borderRadius: 14,
      elevation: 4,
      codeBackground: Color(0xFF090B14),
      quoteBorderColor: Color(0xFFE879F9),
      accentStyle: CardAccentStyle.neonGlow,
    ),

    // 9. 薰衣草梦境
    CardThemePreset(
      id: 'lavender_mist',
      name: '薰衣草梦境',
      subtitle: '淡紫柔光，优雅记忆卡',
      isDark: false,
      scaffoldBackground: Color(0xFFF2EEFD),
      cardBackground: Color(0xFFFAF8FF),
      cardGradient: [Color(0xFFFFFFFF), Color(0xFFF3EEFF)],
      titleColor: Color(0xFF3B0764),
      bodyColor: Color(0xFF3F2E56),
      mutedColor: Color(0xFF7C6997),
      accentColor: Color(0xFF7C3AED),
      badgeBackground: Color(0xFFEDE9FE),
      badgeTextColor: Color(0xFF6D28D9),
      borderColor: Color(0xFFDDD6FE),
      borderRadius: 18,
      elevation: 2,
      codeBackground: Color(0xFFF3E8FF),
      quoteBorderColor: Color(0xFF7C3AED),
      accentStyle: CardAccentStyle.leftBar,
    ),

    // 10. 落日琥珀
    CardThemePreset(
      id: 'sunset_amber',
      name: '落日琥珀',
      subtitle: '暖橙渐变，高效冲刺卡',
      isDark: false,
      scaffoldBackground: Color(0xFFFFF3E6),
      cardBackground: Color(0xFFFFFBF5),
      cardGradient: [Color(0xFFFFFFFF), Color(0xFFFFF0DB)],
      titleColor: Color(0xFF7C2D12),
      bodyColor: Color(0xFF431407),
      mutedColor: Color(0xFF9A5B3C),
      accentColor: Color(0xFFEA580C),
      badgeBackground: Color(0xFFFFEDD5),
      badgeTextColor: Color(0xFFC2410C),
      borderColor: Color(0xFFFED7AA),
      borderRadius: 16,
      elevation: 2,
      codeBackground: Color(0xFFFFEDD5),
      quoteBorderColor: Color(0xFFEA580C),
      accentStyle: CardAccentStyle.topStrip,
    ),
  ];

  static CardThemePreset byId(String id) {
    return presets.firstWhere(
      (preset) => preset.id == id,
      orElse: () => presets.first,
    );
  }
}
