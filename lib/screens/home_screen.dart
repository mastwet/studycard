import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/study_card.dart';
import '../state/study_card_controller.dart';
import '../widgets/card_dialogs.dart';
import '../widgets/category_drawer.dart';
import '../widgets/study_card_view.dart';
import '../widgets/theme_picker_sheet.dart';
import 'card_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final StudyCardController controller;

  const HomeScreen({
    super.key,
    required this.controller,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSearching = false;
  bool _isDeckMode = false;
  final TextEditingController _searchController = TextEditingController();
  final PageController _deckPageController = PageController(viewportFraction: 0.92);

  @override
  void dispose() {
    _searchController.dispose();
    _deckPageController.dispose();
    super.dispose();
  }

  String get _defaultCategoryForCreation {
    if (widget.controller.filterType == NavigationFilterType.category &&
        widget.controller.selectedCategory != null) {
      return widget.controller.selectedCategory!;
    }
    return '默认分类';
  }

  Future<void> _importJsonFile() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final jsonStr = utf8.decode(bytes);
      final count = await widget.controller.importFromJsonString(
        jsonStr,
        defaultCategory: _defaultCategoryForCreation,
      );

      if (!mounted) return;
      _showSnackBar('成功导入 $count 张学习卡片');
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('导入失败：$e', isError: true);
    }
  }

  Future<void> _importFromPaste() async {
    final result = await showPasteJsonDialog(
      context,
      defaultCategory: _defaultCategoryForCreation,
    );
    if (result == null) return;

    try {
      final count = await widget.controller.importFromJsonString(
        result.jsonString,
        defaultCategory: result.defaultCategory,
      );
      if (!mounted) return;
      _showSnackBar('成功导入 $count 张学习卡片');
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('JSON 解析失败：$e', isError: true);
    }
  }

  Future<void> _exportJsonToClipboard() async {
    final json = widget.controller.exportAllCardsJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    _showSnackBar('已将全部 ${widget.controller.allCards.length} 张卡片的 JSON 复制到剪贴板');
  }

  Future<void> _createNewCard() async {
    final result = await showCardEditorDialog(
      context,
      categories: widget.controller.categories,
      defaultCategory: _defaultCategoryForCreation,
    );
    if (result == null) return;

    await widget.controller.addCard(
      title: result.title,
      content: result.content,
      category: result.category,
      isImportant: result.isImportant,
    );
    if (!mounted) return;
    _showSnackBar('已添加卡片「${result.title}」');
  }

  Future<void> _editCard(StudyCard card) async {
    final result = await showCardEditorDialog(
      context,
      existing: card,
      categories: widget.controller.categories,
      defaultCategory: card.category,
    );
    if (result == null) return;

    await widget.controller.updateCard(
      card.copyWith(
        title: result.title,
        content: result.content,
        category: result.category,
        isImportant: result.isImportant,
      ),
    );
  }

  Future<void> _changeCardCategory(StudyCard card) async {
    final newCat = await showPickCategoryDialog(
      context,
      categories: widget.controller.categories,
      currentCategory: card.category,
    );
    if (newCat != null && newCat.isNotEmpty) {
      await widget.controller.setCardCategory(card.id, newCat);
      if (!mounted) return;
      _showSnackBar('已移动到分类「$newCat」');
    }
  }

  Future<void> _toggleMastered(StudyCard card) async {
    final nextState = !card.isMastered;
    await widget.controller.setMastered(card.id, nextState);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(nextState ? '已记住了并归档到左侧菜单最底部' : '已从归档恢复，继续学习'),
          action: SnackBarAction(
            label: '撤销',
            onPressed: () {
              widget.controller.setMastered(card.id, !nextState);
            },
          ),
        ),
      );
  }

  Future<void> _confirmDelete(StudyCard card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除卡片'),
        content: Text('确定要删除「${card.title}」吗？此操作无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteCard(card.id);
    }
  }

  void _openThemePicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ThemePickerSheet(
        selectedThemeId: widget.controller.currentThemeId,
        onSelectTheme: widget.controller.setTheme,
      ),
    );
  }

  void _openImportMenu() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.file_open_outlined),
              title: const Text('选择本地 JSON 文件导入'),
              subtitle: const Text('支持 title/content 及 HTML 排版内容'),
              onTap: () {
                Navigator.pop(context);
                _importJsonFile();
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_paste_go_outlined),
              title: const Text('粘贴 JSON 文本导入'),
              subtitle: const Text('适合直接粘贴复制的卡片 JSON'),
              onTap: () {
                Navigator.pop(context);
                _importFromPaste();
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_card_outlined),
              title: const Text('手动新建一张卡片'),
              subtitle: const Text('支持输入纯文本或 HTML 代码'),
              onTap: () {
                Navigator.pop(context);
                _createNewCard();
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const Text('导入内置示例卡片'),
              subtitle: const Text('包含表格、代码块、重点高亮等 HTML 样例'),
              onTap: () async {
                Navigator.pop(context);
                final count = await widget.controller.loadSampleCards();
                if (!mounted) return;
                _showSnackBar('已导入 $count 张示例卡片');
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_all_outlined),
              title: const Text('导出全部卡片 JSON（复制到剪贴板）'),
              onTap: () {
                Navigator.pop(context);
                _exportJsonToClipboard();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = widget.controller.currentTheme;
        final cards = widget.controller.visibleCards;

        return Scaffold(
          backgroundColor: theme.scaffoldBackground,
          drawer: CategoryDrawer(controller: widget.controller),
          appBar: AppBar(
            backgroundColor: theme.scaffoldBackground,
            foregroundColor: theme.titleColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: _isSearching
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: TextStyle(color: theme.titleColor),
                    decoration: InputDecoration(
                      hintText: '搜索标题、内容或分类...',
                      hintStyle: TextStyle(color: theme.mutedColor),
                      border: InputBorder.none,
                    ),
                    onChanged: widget.controller.setSearchQuery,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.controller.currentViewTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${cards.length} 张 · ${theme.name}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.mutedColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
            actions: [
              IconButton(
                tooltip: _isSearching ? '关闭搜索' : '搜索卡片',
                icon: Icon(_isSearching ? Icons.close : Icons.search),
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchController.clear();
                      widget.controller.setSearchQuery('');
                    }
                  });
                },
              ),
              IconButton(
                tooltip: _isDeckMode ? '切换列表模式' : '切换翻卡模式',
                icon: Icon(
                  _isDeckMode
                      ? Icons.view_agenda_outlined
                      : Icons.view_carousel_outlined,
                ),
                onPressed: () {
                  setState(() => _isDeckMode = !_isDeckMode);
                },
              ),
              IconButton(
                tooltip: '切换卡片主题（10套）',
                icon: const Icon(Icons.palette_outlined),
                onPressed: _openThemePicker,
              ),
              IconButton(
                tooltip: '导入 / 导出',
                icon: const Icon(Icons.file_upload_outlined),
                onPressed: _openImportMenu,
              ),
            ],
          ),
          body: widget.controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : cards.isEmpty
                  ? _buildEmptyState()
                  : _isDeckMode
                      ? _buildDeckView(cards)
                      : _buildListView(cards),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openImportMenu,
            backgroundColor: theme.accentColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('导入 / 新建'),
          ),
        );
      },
    );
  }

  Widget _buildListView(List<StudyCard> cards) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
      itemCount: cards.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final card = cards[index];
        return StudyCardView(
          card: card,
          theme: widget.controller.currentTheme,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CardDetailScreen(
                  controller: widget.controller,
                  initialCardId: card.id,
                ),
              ),
            );
          },
          onToggleImportant: () => widget.controller.toggleImportant(card.id),
          onToggleMastered: () => _toggleMastered(card),
          onChangeCategory: () => _changeCardCategory(card),
          onEdit: () => _editCard(card),
          onDelete: () => _confirmDelete(card),
        );
      },
    );
  }

  Widget _buildDeckView(List<StudyCard> cards) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 88),
      child: PageView.builder(
        controller: _deckPageController,
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: StudyCardView(
              card: card,
              theme: widget.controller.currentTheme,
              isExpanded: true,
              onToggleImportant: () => widget.controller.toggleImportant(card.id),
              onToggleMastered: () => _toggleMastered(card),
              onChangeCategory: () => _changeCardCategory(card),
              onEdit: () => _editCard(card),
              onDelete: () => _confirmDelete(card),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    String title;
    String subtitle;
    IconData icon;

    switch (widget.controller.filterType) {
      case NavigationFilterType.important:
        icon = Icons.star_outline_rounded;
        title = '重点窗口暂无卡片';
        subtitle = '在任意卡片上点击「标为重点」，即可在此集中复习';
        break;
      case NavigationFilterType.archived:
        icon = Icons.archive_outlined;
        title = '暂无已归档卡片';
        subtitle = '记住卡片后点击「记住了」，卡片会自动归档到这里';
        break;
      case NavigationFilterType.category:
      case NavigationFilterType.allActive:
        icon = Icons.style_outlined;
        title = '当前分类还没有学习卡片';
        subtitle = '点击右下角「导入 / 新建」导入 JSON 文件或添加新卡片';
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: widget.controller.currentTheme.mutedColor),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                color: widget.controller.currentTheme.titleColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: widget.controller.currentTheme.mutedColor,
                fontSize: 14,
              ),
            ),
            if (widget.controller.filterType != NavigationFilterType.archived &&
                widget.controller.filterType != NavigationFilterType.important) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _importJsonFile,
                icon: const Icon(Icons.file_open_outlined),
                label: const Text('导入 JSON 卡片'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
