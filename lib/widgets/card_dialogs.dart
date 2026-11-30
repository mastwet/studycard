import 'package:flutter/material.dart';

import '../models/study_card.dart';

Future<String?> showCategoryNameDialog(
  BuildContext context, {
  required String title,
  String initialValue = '',
}) async {
  final controller = TextEditingController(text: initialValue);
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: '输入分类名称，例如：算法、英语、历史',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(controller.text.trim()),
          child: const Text('确定'),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}

Future<String?> showPickCategoryDialog(
  BuildContext context, {
  required List<String> categories,
  required String currentCategory,
}) async {
  final customController = TextEditingController();
  final selected = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('选择或新建分类'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isCurrent = cat == currentCategory;
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      isCurrent ? Icons.check_circle : Icons.folder_outlined,
                      color: isCurrent
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(cat),
                    onTap: () => Navigator.of(context).pop(cat),
                  );
                },
              ),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: customController,
                    decoration: const InputDecoration(
                      hintText: '或输入新分类名',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    final text = customController.text.trim();
                    if (text.isNotEmpty) {
                      Navigator.of(context).pop(text);
                    }
                  },
                  child: const Text('使用'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
      ],
    ),
  );
  customController.dispose();
  return selected;
}

class CardEditorResult {
  final String title;
  final String content;
  final String category;
  final bool isImportant;

  const CardEditorResult({
    required this.title,
    required this.content,
    required this.category,
    required this.isImportant,
  });
}

Future<CardEditorResult?> showCardEditorDialog(
  BuildContext context, {
  StudyCard? existing,
  required List<String> categories,
  required String defaultCategory,
}) async {
  final titleController = TextEditingController(text: existing?.title ?? '');
  final contentController =
      TextEditingController(text: existing?.content ?? '');
  final categoryController = TextEditingController(
    text: existing?.category ?? defaultCategory,
  );
  bool isImportant = existing?.isImportant ?? false;

  final result = await showDialog<CardEditorResult>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(existing == null ? '新建学习卡片' : '编辑学习卡片'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: '卡片标题',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: categoryController,
                  decoration: InputDecoration(
                    labelText: '所属分类',
                    border: const OutlineInputBorder(),
                    suffixIcon: PopupMenuButton<String>(
                      icon: const Icon(Icons.arrow_drop_down),
                      onSelected: (val) => categoryController.text = val,
                      itemBuilder: (context) => categories
                          .map(
                            (c) => PopupMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentController,
                  maxLines: 7,
                  decoration: const InputDecoration(
                    labelText: '卡片内容（支持纯文本或 HTML 标签）',
                    hintText: '例如：<p>重点内容：<b>粗体</b>、<code>代码</code>、表格等</p>',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('标为重点卡片'),
                  subtitle: const Text('将在左侧菜单最顶层「重点窗口」显示'),
                  value: isImportant,
                  onChanged: (v) => setState(() => isImportant = v),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              Navigator.of(context).pop(
                CardEditorResult(
                  title: title,
                  content: contentController.text,
                  category: categoryController.text.trim().isEmpty
                      ? '默认分类'
                      : categoryController.text.trim(),
                  isImportant: isImportant,
                ),
              );
            },
            child: const Text('保存'),
          ),
        ],
      ),
    ),
  );

  titleController.dispose();
  contentController.dispose();
  categoryController.dispose();
  return result;
}

class PasteJsonResult {
  final String jsonString;
  final String defaultCategory;

  const PasteJsonResult({
    required this.jsonString,
    required this.defaultCategory,
  });
}

Future<PasteJsonResult?> showPasteJsonDialog(
  BuildContext context, {
  required String defaultCategory,
}) async {
  final jsonController = TextEditingController();
  final categoryController = TextEditingController(text: defaultCategory);

  final result = await showDialog<PasteJsonResult>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('粘贴 JSON 导入卡片'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: '默认分类（当 JSON 中未指定 category 时使用）',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: jsonController,
                maxLines: 9,
                decoration: const InputDecoration(
                  labelText: 'JSON 内容',
                  hintText:
                      '[{"title": "标题", "content": "<p>支持 <b>HTML</b> 内容</p>", "category": "默认分类"}]',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final text = jsonController.text.trim();
            if (text.isEmpty) return;
            Navigator.of(context).pop(
              PasteJsonResult(
                jsonString: text,
                defaultCategory: categoryController.text.trim().isEmpty
                    ? '默认分类'
                    : categoryController.text.trim(),
              ),
            );
          },
          child: const Text('导入'),
        ),
      ],
    ),
  );

  jsonController.dispose();
  categoryController.dispose();
  return result;
}
