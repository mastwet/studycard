import 'package:flutter/material.dart';

import '../state/study_card_controller.dart';
import '../widgets/card_dialogs.dart';
import '../widgets/study_card_view.dart';
import '../widgets/theme_picker_sheet.dart';

class CardDetailScreen extends StatefulWidget {
  final StudyCardController controller;
  final String initialCardId;

  const CardDetailScreen({
    super.key,
    required this.controller,
    required this.initialCardId,
  });

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final cards = widget.controller.visibleCards;
    final idx = cards.indexWhere((c) => c.id == widget.initialCardId);
    _currentIndex = idx >= 0 ? idx : 0;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = widget.controller.currentTheme;
        final cards = widget.controller.visibleCards;

        if (cards.isEmpty) {
          return Scaffold(
            backgroundColor: theme.scaffoldBackground,
            appBar: AppBar(
              title: Text(widget.controller.currentViewTitle),
              backgroundColor: theme.scaffoldBackground,
              foregroundColor: theme.titleColor,
              elevation: 0,
            ),
            body: Center(
              child: Text(
                '当前列表已全部学习完成',
                style: TextStyle(color: theme.mutedColor, fontSize: 16),
              ),
            ),
          );
        }

        final safeIndex = _currentIndex.clamp(0, cards.length - 1);

        return Scaffold(
          backgroundColor: theme.scaffoldBackground,
          appBar: AppBar(
            backgroundColor: theme.scaffoldBackground,
            foregroundColor: theme.titleColor,
            elevation: 0,
            title: Text(
              '${widget.controller.currentViewTitle} (${safeIndex + 1}/${cards.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                tooltip: '切换卡片样式',
                icon: const Icon(Icons.palette_outlined),
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => ThemePickerSheet(
                      selectedThemeId: widget.controller.currentThemeId,
                      onSelectTheme: widget.controller.setTheme,
                    ),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: cards.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: StudyCardView(
                        card: card,
                        theme: theme,
                        isExpanded: true,
                        onToggleImportant: () {
                          widget.controller.toggleImportant(card.id);
                        },
                        onToggleMastered: () async {
                          final nextState = !card.isMastered;
                          await widget.controller.setMastered(card.id, nextState);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  nextState ? '已记住了并移至底部归档' : '已移出归档，重新开始学习',
                                ),
                                action: SnackBarAction(
                                  label: '撤销',
                                  onPressed: () {
                                    widget.controller.setMastered(
                                      card.id,
                                      !nextState,
                                    );
                                  },
                                ),
                              ),
                            );
                        },
                        onChangeCategory: () async {
                          final newCat = await showPickCategoryDialog(
                            context,
                            categories: widget.controller.categories,
                            currentCategory: card.category,
                          );
                          if (newCat != null && newCat.isNotEmpty) {
                            await widget.controller.setCardCategory(
                              card.id,
                              newCat,
                            );
                          }
                        },
                        onEdit: () async {
                          final result = await showCardEditorDialog(
                            context,
                            existing: card,
                            categories: widget.controller.categories,
                            defaultCategory: card.category,
                          );
                          if (result != null) {
                            await widget.controller.updateCard(
                              card.copyWith(
                                title: result.title,
                                content: result.content,
                                category: result.category,
                                isImportant: result.isImportant,
                              ),
                            );
                          }
                        },
                        onDelete: () async {
                          await widget.controller.deleteCard(card.id);
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: safeIndex > 0
                          ? () => _pageController.previousPage(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOut,
                              )
                          : null,
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('上一张'),
                    ),
                    Text(
                      '左右滑动翻卡',
                      style: TextStyle(color: theme.mutedColor, fontSize: 12),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: safeIndex < cards.length - 1
                          ? () => _pageController.nextPage(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOut,
                              )
                          : null,
                      icon: const Icon(Icons.chevron_right),
                      label: const Text('下一张'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
