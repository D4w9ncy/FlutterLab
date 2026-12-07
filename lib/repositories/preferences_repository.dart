import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/data/mock_data.dart';

/// Репозиторій для роботи з локальним сховищем пристрою через SharedPreferences (ЛР5)
class PreferencesRepository {
  static const String _keyTasks = 'user_tasks_cache_v1';
  static const String _keyCategories = 'user_categories_cache_v1';
  static const String _keyNotifications = 'settings_notifications_enabled';
  static const String _keyDarkMode = 'settings_dark_mode_enabled';
  static const String _keyDefaultCategory = 'settings_default_category';
  static const String _keyLastFilter = 'settings_last_filter';
  static const String _keySortOption = 'settings_sort_option';

  SharedPreferences? _prefs;

  PreferencesRepository([this._prefs]);

  static final PreferencesRepository instance = PreferencesRepository();

  Future<SharedPreferences> get _instance async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  // ===================== Збереження та завантаження завдань =====================

  /// Збереження списку завдань у форматі JSON
  Future<bool> saveTasks(List<TaskItem> tasks) async {
    try {
      final prefs = await _instance;
      final jsonList = tasks.map((t) => t.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await prefs.setString(_keyTasks, jsonString);
    } catch (_) {
      return false;
    }
  }

  /// Завантаження списку завдань із SharedPreferences
  Future<List<TaskItem>?> loadTasks() async {
    try {
      final prefs = await _instance;
      final jsonString = prefs.getString(_keyTasks);
      if (jsonString == null || jsonString.isEmpty) return null;

      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded.map((item) => TaskItem.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  // ===================== Збереження та завантаження категорій =====================

  /// Збереження списку категорій у форматі JSON
  Future<bool> saveCategories(List<CategoryItem> categories) async {
    try {
      final prefs = await _instance;
      final jsonList = categories.map((c) => c.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await prefs.setString(_keyCategories, jsonString);
    } catch (_) {
      return false;
    }
  }

  /// Завантаження списку категорій із SharedPreferences
  Future<List<CategoryItem>?> loadCategories() async {
    try {
      final prefs = await _instance;
      final jsonString = prefs.getString(_keyCategories);
      if (jsonString == null || jsonString.isEmpty) return null;

      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded.map((item) => CategoryItem.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  // ===================== Налаштування користувача =====================

  Future<bool> getNotificationsEnabled() async {
    final prefs = await _instance;
    return prefs.getBool(_keyNotifications) ?? true;
  }

  Future<bool> setNotificationsEnabled(bool value) async {
    final prefs = await _instance;
    return await prefs.setBool(_keyNotifications, value);
  }

  Future<bool> getDarkModeEnabled() async {
    final prefs = await _instance;
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<bool> setDarkModeEnabled(bool value) async {
    final prefs = await _instance;
    return await prefs.setBool(_keyDarkMode, value);
  }

  Future<String> getDefaultCategory() async {
    final prefs = await _instance;
    return prefs.getString(_keyDefaultCategory) ?? 'Прибирання';
  }

  Future<bool> setDefaultCategory(String category) async {
    final prefs = await _instance;
    return await prefs.setString(_keyDefaultCategory, category);
  }

  Future<String> getLastFilter() async {
    final prefs = await _instance;
    return prefs.getString(_keyLastFilter) ?? 'Усі';
  }

  Future<bool> setLastFilter(String filter) async {
    final prefs = await _instance;
    return await prefs.setString(_keyLastFilter, filter);
  }

  Future<String> getSortOption() async {
    final prefs = await _instance;
    return prefs.getString(_keySortOption) ?? TaskSortOption.deadline.name;
  }

  Future<bool> setSortOption(String sortOptionName) async {
    final prefs = await _instance;
    return await prefs.setString(_keySortOption, sortOptionName);
  }

  /// Очищення кешу локального сховища
  Future<bool> clearAll() async {
    final prefs = await _instance;
    return await prefs.clear();
  }
}
