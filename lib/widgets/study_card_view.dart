import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

import '../models/study_card.dart';
import '../themes/card_themes.dart';

class StudyCardView extends StatelessWidget {
  final StudyCard card;
  final CardThemePreset theme;
  final bool isExpanded;
  final VoidCallback? onTap;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleMastered;
  final VoidCallback onChangeCategory;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const StudyCardView({
    super.key,
    required this.card,
    required this.theme,
    this.isExpanded = false,
    this.onTap,
    required this.onToggleImportant,
    required this.onToggleMastered,
    required this.onChangeCategory,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(theme.borderRadius);

    final boxShadow = theme.accentStyle == CardAccentStyle.neonGlow
        ? [
            BoxShadow(
              color: theme.borderColor.withValues(alpha: 0.25),
              blurRadius: 14,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: theme.accentColor.withValues(alpha: 0.14),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ]
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: theme.isDark ? 0.35 : 0.06),
              blurRadius: theme.elevation * 4,
              offset: Offset(0, theme.elevation),
            ),
          ];

    Widget cardBody = Container(
      decoration: BoxDecoration(
        color: theme.cardGradient == null ? theme.cardBackground : null,
        gradient: theme.cardGradient != null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: theme.cardGradient!,
              )
            : null,
        borderRadius: borderRadius,
        border: Border.all(
          color: theme.borderColor,
          width: theme.borderWidth,
        ),
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            if (theme.accentStyle == CardAccentStyle.topStrip)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 4,
                child: ColoredBox(color: theme.accentColor),
              ),
            if (theme.accentStyle == CardAccentStyle.leftBar)
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                width: 5,
                child: ColoredBox(color: theme.accentColor),
              ),
            if (theme.accentStyle == CardAccentStyle.doubleBorder)
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      (theme.borderRadius - 4).clamp(4, 24),
                    ),
                    border: Border.all(
                      color: theme.borderColor.withValues(alpha: 0.65),
                      width: 1,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                theme.accentStyle == CardAccentStyle.leftBar ? 20 : 18,
                theme.accentStyle == CardAccentStyle.topStrip ? 18 : 16,
                16,
                14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 10),
                  Text(
                    card.title,
                    style: TextStyle(
                      color: theme.titleColor,
                      fontSize: isExpanded ? 21 : 17,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(
                    height: 1,
                    color: theme.borderColor.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 12),
                  if (isExpanded)
                    Expanded(
                      child: SingleChildScrollView(
                        child: _buildHtmlContent(),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ClipRect(
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: _buildHtmlContent(),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  _buildFooterActions(),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap != null) {
      cardBody = InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: cardBody,
      );
    }

    return cardBody;
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onChangeCategory,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: theme.badgeBackground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.folder_outlined,
                  size: 13,
                  color: theme.badgeTextColor,
                ),
                const SizedBox(width: 4),
                Text(
                  card.category,
                  style: TextStyle(
                    color: theme.badgeTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (card.isImportant) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: theme.isDark ? 0.25 : 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.amber.shade700.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: Colors.amber.shade700,
                ),
                const SizedBox(width: 3),
                Text(
                  '重点',
                  style: TextStyle(
                    color: theme.isDark
                        ? Colors.amber.shade300
                        : Colors.amber.shade900,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (card.isMastered) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '已归档',
              style: TextStyle(
                color: theme.isDark
                    ? Colors.green.shade300
                    : Colors.green.shade800,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const Spacer(),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_horiz, color: theme.mutedColor, size: 20),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onSelected: (value) {
            switch (value) {
              case 'category':
                onChangeCategory();
                break;
              case 'edit':
                onEdit();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'category',
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.drive_file_move_outlined, size: 18),
                title: Text('修改分类'),
              ),
            ),
            PopupMenuItem(
              value: 'edit',
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.edit_outlined, size: 18),
                title: Text('编辑卡片'),
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline, size: 18, color: Colors.red),
                title: Text('删除卡片', style: TextStyle(color: Colors.red)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHtmlContent() {
    final codeBg = theme.colorToHex(theme.codeBackground);
    final quoteBorder = theme.colorToHex(theme.quoteBorderColor);
    final accentHex = theme.colorToHex(theme.accentColor);
    final borderHex = theme.colorToHex(theme.borderColor);
    final titleHex = theme.colorToHex(theme.titleColor);

    return HtmlWidget(
      card.renderableHtml,
      textStyle: TextStyle(
        color: theme.bodyColor,
        fontSize: isExpanded ? 15.5 : 14.5,
        height: 1.6,
      ),
      customStylesBuilder: (element) {
        switch (element.localName) {
          case 'h1':
            return {
              'color': titleHex,
              'font-size': '1.35em',
              'font-weight': 'bold',
              'margin': '8px 0 6px 0',
            };
          case 'h2':
            return {
              'color': titleHex,
              'font-size': '1.2em',
              'font-weight': 'bold',
              'margin': '8px 0 4px 0',
            };
          case 'h3':
            return {
              'color': accentHex,
              'font-size': '1.08em',
              'font-weight': 'bold',
              'margin': '6px 0 4px 0',
            };
          case 'p':
            return {'margin': '0 0 8px 0'};
          case 'blockquote':
            return {
              'margin': '8px 0',
              'padding': '8px 12px',
              'background-color': codeBg,
              'border-left': '4px solid $quoteBorder',
            };
          case 'pre':
            return {
              'margin': '8px 0',
              'padding': '10px 12px',
              'background-color': codeBg,
              'border': '1px solid $borderHex',
              'border-radius': '8px',
              'font-family': 'monospace',
              'font-size': '0.9em',
            };
          case 'code':
            return {
              'background-color': codeBg,
              'padding': '2px 5px',
              'border-radius': '4px',
              'font-family': 'monospace',
              'font-size': '0.92em',
            };
          case 'table':
            return {
              'border-collapse': 'collapse',
              'margin': '8px 0',
              'width': '100%',
            };
          case 'th':
            return {
              'background-color': codeBg,
              'border': '1px solid $borderHex',
              'padding': '6px 8px',
              'font-weight': 'bold',
              'text-align': 'left',
            };
          case 'td':
            return {
              'border': '1px solid $borderHex',
              'padding': '6px 8px',
            };
          case 'a':
            return {
              'color': accentHex,
              'text-decoration': 'underline',
            };
          case 'mark':
            return {
              'background-color': theme.isDark ? '#854D0E' : '#FEF08A',
              'color': theme.isDark ? '#FEF9C3' : '#1F2937',
              'padding': '1px 4px',
            };
        }
        return null;
      },
    );
  }

  Widget _buildFooterActions() {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: onToggleImportant,
          style: OutlinedButton.styleFrom(
            foregroundColor: card.isImportant
                ? Colors.amber.shade700
                : theme.mutedColor,
            side: BorderSide(
              color: card.isImportant
                  ? Colors.amber.shade600
                  : theme.borderColor,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            visualDensity: VisualDensity.compact,
          ),
          icon: Icon(
            card.isImportant ? Icons.star_rounded : Icons.star_border_rounded,
            size: 18,
          ),
          label: Text(
            card.isImportant ? '已标重点' : '标为重点',
            style: const TextStyle(fontSize: 12.5),
          ),
        ),
        const Spacer(),
        FilledButton.tonalIcon(
          onPressed: onToggleMastered,
          style: FilledButton.styleFrom(
            backgroundColor: card.isMastered
                ? theme.badgeBackground
                : theme.accentColor.withValues(alpha: theme.isDark ? 0.25 : 0.14),
            foregroundColor: card.isMastered
                ? theme.badgeTextColor
                : theme.accentColor,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            visualDensity: VisualDensity.compact,
          ),
          icon: Icon(
            card.isMastered
                ? Icons.restore_rounded
                : Icons.check_circle_outline_rounded,
            size: 18,
          ),
          label: Text(
            card.isMastered ? '重新学习' : '记住了',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
