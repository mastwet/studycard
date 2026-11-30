import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/study_card.dart';
import '../themes/card_themes.dart';

enum NavigationFilterType {
  important,
  allActive,
  category,
  archived,
}

class StudyCardController extends ChangeNotifier {
  static const _cardsStorageKey = 'study_cards_v1';
  static const _categoriesStorageKey = 'study_categories_v1';
  static const _themeStorageKey = 'study_theme_id_v1';
  static const _initializedKey = 'study_initialized_v1';

  List<StudyCard> _cards = [];
  List<String> _customCategories = [];
  String _themeId = CardThemes.presets.first.id;
  NavigationFilterType _filterType = NavigationFilterType.allActive;
  String? _selectedCategory;
  String _searchQuery = '';
  bool _isLoading = true;

  List<StudyCard> get allCards => List.unmodifiable(_cards);
  CardThemePreset get currentTheme => CardThemes.byId(_themeId);
  String get currentThemeId => _themeId;
  NavigationFilterType get filterType => _filterType;
  String? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  /// All categories merged from custom categories + existing cards, sorted alphabetically.
  List<String> get categories {
    final set = <String>{..._customCategories};
    for (final card in _cards) {
      if (card.category.trim().isNotEmpty) {
        set.add(card.category.trim());
      }
    }
    if (set.isEmpty) {
      set.add('默认分类');
    }
    final list = set.toList()..sort();
    return list;
  }

  int get importantCount =>
      _cards.where((c) => c.isImportant && !c.isMastered).length;

  int get activeCount => _cards.where((c) => !c.isMastered).length;

  int get archivedCount => _cards.where((c) => c.isMastered).length;

  int countForCategory(String category) {
    return _cards
        .where((c) => !c.isMastered && c.category == category)
        .length;
  }

  String get currentViewTitle {
    switch (_filterType) {
      case NavigationFilterType.important:
        return '重点窗口';
      case NavigationFilterType.allActive:
        return '全部卡片';
      case NavigationFilterType.category:
        return _selectedCategory ?? '默认分类';
      case NavigationFilterType.archived:
        return '已记住 / 归档';
    }
  }

  List<StudyCard> get visibleCards {
    Iterable<StudyCard> filtered;
    switch (_filterType) {
      case NavigationFilterType.important:
        filtered = _cards.where((c) => c.isImportant && !c.isMastered);
        break;
      case NavigationFilterType.allActive:
        filtered = _cards.where((c) => !c.isMastered);
        break;
      case NavigationFilterType.category:
        filtered = _cards.where(
          (c) => !c.isMastered && c.category == _selectedCategory,
        );
        break;
      case NavigationFilterType.archived:
        filtered = _cards.where((c) => c.isMastered);
        break;
    }

    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((c) {
        return c.title.toLowerCase().contains(query) ||
            c.content.toLowerCase().contains(query) ||
            c.category.toLowerCase().contains(query);
      });
    }

    final list = filtered.toList();
    // Sort: important cards always float to top, then newest updated first.
    list.sort((a, b) {
      if (a.isImportant != b.isImportant) {
        return a.isImportant ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _themeId = prefs.getString(_themeStorageKey) ?? CardThemes.presets.first.id;
      _customCategories =
          prefs.getStringList(_categoriesStorageKey) ?? <String>[];

      final savedCardsJson = prefs.getString(_cardsStorageKey);
      final initialized = prefs.getBool(_initializedKey) ?? false;

      if (savedCardsJson != null && savedCardsJson.isNotEmpty) {
        final decoded = jsonDecode(savedCardsJson) as List<dynamic>;
        _cards = decoded
            .map((e) => StudyCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else if (!initialized) {
        await loadSampleCards(persist: true);
        await prefs.setBool(_initializedKey, true);
      }
    } catch (e) {
      debugPrint('Failed to load stored cards: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> loadSampleCards({bool persist = true}) async {
    final raw = await rootBundle.loadString('assets/sample_cards.json');
    final parsed = StudyCard.parseJsonString(raw);
    _cards = [...parsed, ..._cards];
    if (persist) {
      await _saveCards();
    }
    notifyListeners();
    return parsed.length;
  }

  Future<void> _saveCards() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_cards.map((c) => c.toJson()).toList());
    await prefs.setString(_cardsStorageKey, encoded);
  }

  Future<void> _saveCategories() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_categoriesStorageKey, _customCategories);
  }

  Future<void> setTheme(String themeId) async {
    _themeId = themeId;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeStorageKey, themeId);
  }

  void selectFilter(NavigationFilterType type, {String? category}) {
    _filterType = type;
    _selectedCategory = type == NavigationFilterType.category ? category : null;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<int> importFromJsonString(
    String jsonString, {
    String defaultCategory = '默认分类',
    bool replaceExisting = false,
  }) async {
    final imported = StudyCard.parseJsonString(
      jsonString,
      defaultCategory: defaultCategory,
    );
    if (imported.isEmpty) {
      throw const FormatException('JSON 文件中没有找到有效的卡片数据。');
    }

    if (replaceExisting) {
      _cards = imported;
    } else {
      _cards = [...imported, ..._cards];
    }

    for (final card in imported) {
      if (!_customCategories.contains(card.category)) {
        _customCategories.add(card.category);
      }
    }

    await _saveCards();
    await _saveCategories();
    notifyListeners();
    return imported.length;
  }

  String exportAllCardsJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(_cards.map((c) => c.toJson()).toList());
  }

  Future<void> addCard({
    required String title,
    required String content,
    required String category,
    bool isImportant = false,
  }) async {
    final now = DateTime.now();
    final normalizedCategory =
        category.trim().isEmpty ? '默认分类' : category.trim();
    final card = StudyCard(
      id: 'card_${now.microsecondsSinceEpoch}',
      title: title.trim(),
      content: content,
      category: normalizedCategory,
      isImportant: isImportant,
      isMastered: false,
      createdAt: now,
      updatedAt: now,
    );
    _cards.insert(0, card);
    if (!_customCategories.contains(normalizedCategory)) {
      _customCategories.add(normalizedCategory);
      await _saveCategories();
    }
    await _saveCards();
    notifyListeners();
  }

  Future<void> updateCard(StudyCard updated) async {
    final index = _cards.indexWhere((c) => c.id == updated.id);
    if (index == -1) return;
    final normalizedCategory =
        updated.category.trim().isEmpty ? '默认分类' : updated.category.trim();
    _cards[index] = updated.copyWith(
      category: normalizedCategory,
      updatedAt: DateTime.now(),
    );
    if (!_customCategories.contains(normalizedCategory)) {
      _customCategories.add(normalizedCategory);
      await _saveCategories();
    }
    await _saveCards();
    notifyListeners();
  }

  Future<void> deleteCard(String id) async {
    _cards.removeWhere((c) => c.id == id);
    await _saveCards();
    notifyListeners();
  }

  Future<void> toggleImportant(String id) async {
    final index = _cards.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final current = _cards[index];
    _cards[index] = current.copyWith(
      isImportant: !current.isImportant,
      updatedAt: DateTime.now(),
    );
    await _saveCards();
    notifyListeners();
  }

  Future<void> setMastered(String id, bool mastered) async {
    final index = _cards.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final current = _cards[index];
    _cards[index] = current.copyWith(
      isMastered: mastered,
      updatedAt: DateTime.now(),
    );
    await _saveCards();
    notifyListeners();
  }

  Future<void> setCardCategory(String id, String newCategory) async {
    final index = _cards.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final normalized = newCategory.trim().isEmpty ? '默认分类' : newCategory.trim();
    _cards[index] = _cards[index].copyWith(
      category: normalized,
      updatedAt: DateTime.now(),
    );
    if (!_customCategories.contains(normalized)) {
      _customCategories.add(normalized);
      await _saveCategories();
    }
    await _saveCards();
    notifyListeners();
  }

  Future<void> addCategory(String name) async {
    final normalized = name.trim();
    if (normalized.isEmpty) return;
    if (!_customCategories.contains(normalized)) {
      _customCategories.add(normalized);
      await _saveCategories();
      notifyListeners();
    }
  }

  Future<void> renameCategory(String oldName, String newName) async {
    final normalized = newName.trim();
    if (normalized.isEmpty || normalized == oldName) return;

    _customCategories.remove(oldName);
    if (!_customCategories.contains(normalized)) {
      _customCategories.add(normalized);
    }

    _cards = _cards.map((c) {
      if (c.category == oldName) {
        return c.copyWith(category: normalized, updatedAt: DateTime.now());
      }
      return c;
    }).toList();

    if (_filterType == NavigationFilterType.category &&
        _selectedCategory == oldName) {
      _selectedCategory = normalized;
    }

    await _saveCards();
    await _saveCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String name) async {
    _customCategories.remove(name);
    _cards = _cards.map((c) {
      if (c.category == name) {
        return c.copyWith(category: '默认分类', updatedAt: DateTime.now());
      }
      return c;
    }).toList();

    if (_filterType == NavigationFilterType.category &&
        _selectedCategory == name) {
      _filterType = NavigationFilterType.allActive;
      _selectedCategory = null;
    }

    await _saveCards();
    await _saveCategories();
    notifyListeners();
  }
}
