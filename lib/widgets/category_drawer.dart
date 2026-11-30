import 'package:flutter/material.dart';

import '../state/study_card_controller.dart';
import 'card_dialogs.dart';

class CategoryDrawer extends StatelessWidget {
  final StudyCardController controller;

  const CategoryDrawer({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = controller.currentTheme;
    final categories = controller.categories;

    return Drawer(
      backgroundColor: theme.isDark ? const Color(0xFF111827) : Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // App header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
              decoration: BoxDecoration(
                color: theme.accentColor.withValues(alpha: theme.isDark ? 0.18 : 0.1),
                border: Border(
                  bottom: BorderSide(
                    color: theme.borderColor.withValues(alpha: 0.6),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.style_rounded, color: theme.accentColor, size: 26),
                      const SizedBox(width: 10),
                      Text(
                        '学习卡片',
                        style: TextStyle(
                          color: theme.titleColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '学习中 ${controller.activeCount} 张 · 重点 ${controller.importantCount} 张 · 已归档 ${controller.archivedCount} 张',
                    style: TextStyle(
                      color: theme.mutedColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // TOPMOST SECTION: 重点窗口（分组最顶层）
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
              child: _DrawerNavTile(
                icon: Icons.star_rounded,
                iconColor: Colors.amber.shade700,
                label: '重点窗口',
                count: controller.importantCount,
                selected:
                    controller.filterType == NavigationFilterType.important,
                accentColor: Colors.amber.shade700,
                isDark: theme.isDark,
                onTap: () {
                  controller.selectFilter(NavigationFilterType.important);
                  Navigator.of(context).pop();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: _DrawerNavTile(
                icon: Icons.layers_outlined,
                iconColor: theme.accentColor,
                label: '全部学习卡片',
                count: controller.activeCount,
                selected:
                    controller.filterType == NavigationFilterType.allActive,
                accentColor: theme.accentColor,
                isDark: theme.isDark,
                onTap: () {
                  controller.selectFilter(NavigationFilterType.allActive);
                  Navigator.of(context).pop();
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 4),
              child: Row(
                children: [
                  Text(
                    '主题分类',
                    style: TextStyle(
                      color: theme.mutedColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () async {
                      final name = await showCategoryNameDialog(
                        context,
                        title: '新建分类',
                      );
                      if (name != null && name.trim().isNotEmpty) {
                        await controller.addCategory(name);
                      }
                    },
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: theme.accentColor,
                    ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('新建', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),

            // MIDDLE SECTION: Categories list for quick jump
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected =
                      controller.filterType == NavigationFilterType.category &&
                          controller.selectedCategory == cat;
                  return _DrawerNavTile(
                    icon: Icons.folder_outlined,
                    iconColor: isSelected ? theme.accentColor : theme.mutedColor,
                    label: cat,
                    count: controller.countForCategory(cat),
                    selected: isSelected,
                    accentColor: theme.accentColor,
                    isDark: theme.isDark,
                    onTap: () {
                      controller.selectFilter(
                        NavigationFilterType.category,
                        category: cat,
                      );
                      Navigator.of(context).pop();
                    },
                    onLongPress: () => _showCategoryActions(context, cat),
                  );
                },
              ),
            ),

            // BOTTOM SECTION: 已记住 / 归档（固定在最下面）
            Divider(
              height: 1,
              color: theme.borderColor.withValues(alpha: 0.7),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: _DrawerNavTile(
                icon: Icons.archive_outlined,
                iconColor: Colors.green.shade600,
                label: '已记住 / 归档',
                count: controller.archivedCount,
                selected:
                    controller.filterType == NavigationFilterType.archived,
                accentColor: Colors.green.shade600,
                isDark: theme.isDark,
                onTap: () {
                  controller.selectFilter(NavigationFilterType.archived);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCategoryActions(BuildContext context, String category) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.drive_file_rename_outline),
              title: Text('重命名分类「$category」'),
              onTap: () => Navigator.pop(context, 'rename'),
            ),
            if (category != '默认分类')
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(
                  '删除分类（卡片将移至默认分类）',
                  style: TextStyle(color: Colors.red.shade600),
                ),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;
    if (action == 'rename') {
      final newName = await showCategoryNameDialog(
        context,
        title: '重命名分类',
        initialValue: category,
      );
      if (newName != null && newName.trim().isNotEmpty) {
        await controller.renameCategory(category, newName);
      }
    } else if (action == 'delete') {
      await controller.deleteCategory(category);
    }
  }
}

class _DrawerNavTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;
  final bool selected;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _DrawerNavTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
    required this.selected,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = selected
        ? accentColor
        : (isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF1F2937));

    return Material(
      color: selected
          ? accentColor.withValues(alpha: isDark ? 0.2 : 0.12)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? accentColor.withValues(alpha: 0.2)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.06)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: selected
                        ? accentColor
                        : (isDark ? Colors.white70 : Colors.black54),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
