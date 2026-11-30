import 'dart:convert';

class StudyCard {
  final String id;
  final String title;
  final String content;
  final String category;
  final bool isImportant;
  final bool isMastered;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StudyCard({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.isImportant = false,
    this.isMastered = false,
    required this.createdAt,
    required this.updatedAt,
  });

  StudyCard copyWith({
    String? id,
    String? title,
    String? content,
    String? category,
    bool? isImportant,
    bool? isMastered,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudyCard(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      isImportant: isImportant ?? this.isImportant,
      isMastered: isMastered ?? this.isMastered,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'isImportant': isImportant,
      'isMastered': isMastered,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory StudyCard.fromJson(
    Map<String, dynamic> json, {
    String defaultCategory = '默认分类',
    String? fallbackId,
  }) {
    final now = DateTime.now();
    final rawTitle = json['title'] ?? json['标题'] ?? json['name'] ?? '未命名卡片';
    final rawContent =
        json['content'] ?? json['html'] ?? json['body'] ?? json['内容'] ?? '';
    final rawCategory =
        json['category'] ?? json['group'] ?? json['分类'] ?? json['类别'];
    final categoryStr = (rawCategory?.toString().trim().isNotEmpty ?? false)
        ? rawCategory.toString().trim()
        : defaultCategory;

    bool parseBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) {
        final lower = value.trim().toLowerCase();
        return lower == 'true' || lower == '1' || lower == 'yes' || lower == '是';
      }
      return false;
    }

    final important = parseBool(
      json['isImportant'] ??
          json['important'] ??
          json['starred'] ??
          json['重点'],
    );
    final mastered = parseBool(
      json['isMastered'] ??
          json['mastered'] ??
          json['archived'] ??
          json['记住'] ??
          json['归档'],
    );

    DateTime parseDate(dynamic value) {
      if (value is String) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed;
      }
      return now;
    }

    final rawId = json['id']?.toString().trim();
    return StudyCard(
      id: (rawId != null && rawId.isNotEmpty)
          ? rawId
          : (fallbackId ?? '${now.microsecondsSinceEpoch}'),
      title: rawTitle.toString().trim().isEmpty
          ? '未命名卡片'
          : rawTitle.toString().trim(),
      content: rawContent.toString(),
      category: categoryStr,
      isImportant: important,
      isMastered: mastered,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  static List<StudyCard> parseJsonString(
    String jsonString, {
    String defaultCategory = '默认分类',
  }) {
    final decoded = jsonDecode(jsonString);
    final baseMicros = DateTime.now().microsecondsSinceEpoch;
    final List<StudyCard> results = [];

    if (decoded is List) {
      for (var i = 0; i < decoded.length; i++) {
        final item = decoded[i];
        if (item is Map<String, dynamic>) {
          results.add(
            StudyCard.fromJson(
              item,
              defaultCategory: defaultCategory,
              fallbackId: 'card_${baseMicros}_$i',
            ),
          );
        } else if (item is Map) {
          results.add(
            StudyCard.fromJson(
              Map<String, dynamic>.from(item),
              defaultCategory: defaultCategory,
              fallbackId: 'card_${baseMicros}_$i',
            ),
          );
        }
      }
      return results;
    }

    if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      final fileCategory =
          (map['category'] ?? map['分类'] ?? map['类别'])?.toString().trim();
      final effectiveCategory =
          (fileCategory != null && fileCategory.isNotEmpty)
              ? fileCategory
              : defaultCategory;

      final nested = map['cards'] ?? map['items'] ?? map['data'] ?? map['卡片'];
      if (nested is List) {
        for (var i = 0; i < nested.length; i++) {
          final item = nested[i];
          if (item is Map) {
            results.add(
              StudyCard.fromJson(
                Map<String, dynamic>.from(item),
                defaultCategory: effectiveCategory,
                fallbackId: 'card_${baseMicros}_$i',
              ),
            );
          }
        }
        return results;
      }

      if (map.containsKey('title') ||
          map.containsKey('标题') ||
          map.containsKey('content') ||
          map.containsKey('内容')) {
        results.add(
          StudyCard.fromJson(
            map,
            defaultCategory: effectiveCategory,
            fallbackId: 'card_${baseMicros}_0',
          ),
        );
        return results;
      }
    }

    throw const FormatException('无法识别的 JSON 卡片格式，请确保包含 title 和 content 字段。');
  }

  /// Detects whether the content appears to contain HTML markup.
  bool get containsHtml {
    return RegExp(r'<[a-zA-Z][^>]*>').hasMatch(content);
  }

  /// Returns HTML-ready string for rendering. Plain text gets line breaks preserved.
  String get renderableHtml {
    if (containsHtml) {
      return content;
    }
    final escaped = const HtmlEscape().convert(content);
    return '<p>${escaped.replaceAll('\n', '<br/>')}</p>';
  }
}
