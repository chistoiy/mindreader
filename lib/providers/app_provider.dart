
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/epub_book.dart';
import '../services/storage_service.dart';

class AppProvider with ChangeNotifier {
  // 当前阅读的书籍
  EpubBook? _currentBook;
  // 用户偏好设置
  UserPreferences _userPreferences = UserPreferences();
  // 加载状态
  bool _isLoading = false;
  // 错误信息
  String? _errorMessage;

  // 获取当前书籍
  EpubBook? get currentBook => _currentBook;

  // 获取用户偏好设置
  UserPreferences get userPreferences => _userPreferences;

  // 获取加载状态
  bool get isLoading => _isLoading;

  // 获取错误信息
  String? get errorMessage => _errorMessage;

  // 初始化应用状态
  Future<void> initialize() async {
    try {
      _isLoading = true;
      notifyListeners();

      // 只加载用户偏好设置，书籍加载由 HomeScreen 负责
      _userPreferences = await StorageService.getUserPreferences();

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = '初始化应用状态失败';
      print('初始化应用状态失败: $e');
      notifyListeners();
    }
  }

  // 设置当前书籍
  Future<void> setCurrentBook(EpubBook book) async {
    try {
      _isLoading = true;
      notifyListeners();

      _currentBook = book;

      // 保存到最近阅读
      await StorageService.saveRecentBook(book);

      // 加载阅读进度
      final progress = await StorageService.getReadingProgress(book.id);
      if (progress != null) {
        book.currentChapterIndex = progress.chapterIndex;
        book.currentChapterProgress = progress.chapterProgress;
        book.readingProgress = progress.overallProgress;
      }

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = '设置当前书籍失败';
      print('设置当前书籍失败: $e');
      notifyListeners();
    }
  }

  // 更新阅读进度
  Future<void> updateReadingProgress(
    String bookId,
    int chapterIndex,
    double chapterProgress,
    double overallProgress,
  ) async {
    try {
      if (_currentBook != null && _currentBook!.id == bookId) {
        _currentBook!.currentChapterIndex = chapterIndex;
        _currentBook!.currentChapterProgress = chapterProgress;
        _currentBook!.readingProgress = overallProgress;
        _currentBook!.lastRead = DateTime.now();
        notifyListeners();

        // 保存阅读进度
        final progress = ReadingProgress(
          bookId: bookId,
          chapterIndex: chapterIndex,
          chapterProgress: chapterProgress,
          overallProgress: overallProgress,
        );
        await StorageService.saveReadingProgress(progress);

        // 保存书籍信息
        await StorageService.saveRecentBook(_currentBook!);
      }
    } catch (e) {
      print('更新阅读进度失败: $e');
    }
  }

  // 更新用户偏好设置
  Future<void> updateUserPreferences(UserPreferences preferences) async {
    try {
      _userPreferences = preferences;
      notifyListeners();

      // 保存偏好设置
      await StorageService.saveUserPreferences(preferences);
    } catch (e) {
      print('更新用户偏好设置失败: $e');
    }
  }

  // 切换夜间模式
  Future<void> toggleNightMode() async {
    final newPreferences = UserPreferences.fromMap(_userPreferences.toMap());
    newPreferences.nightMode = !newPreferences.nightMode;
    await updateUserPreferences(newPreferences);
  }

  // 调整字体大小
  Future<void> adjustFontSize(double delta) async {
    final newPreferences = UserPreferences.fromMap(_userPreferences.toMap());
    newPreferences.fontSize = newPreferences.fontSize + delta;
    // 限制字体大小范围
    if (newPreferences.fontSize < 12) newPreferences.fontSize = 12;
    if (newPreferences.fontSize > 32) newPreferences.fontSize = 32;
    await updateUserPreferences(newPreferences);
  }

  // 调整行间距
  Future<void> adjustLineHeight(double delta) async {
    final newPreferences = UserPreferences.fromMap(_userPreferences.toMap());
    newPreferences.lineHeight = newPreferences.lineHeight + delta;
    // 限制行间距范围
    if (newPreferences.lineHeight < 1.0) newPreferences.lineHeight = 1.0;
    if (newPreferences.lineHeight > 3.0) newPreferences.lineHeight = 3.0;
    await updateUserPreferences(newPreferences);
  }

  // 调整页边距
  Future<void> adjustMargin(double delta) async {
    final newPreferences = UserPreferences.fromMap(_userPreferences.toMap());
    newPreferences.margin = newPreferences.margin + delta;
    // 限制页边距范围
    if (newPreferences.margin < 10) newPreferences.margin = 10;
    if (newPreferences.margin > 50) newPreferences.margin = 50;
    await updateUserPreferences(newPreferences);
  }

  // 切换翻页模式
  Future<void> togglePageTurnMode() async {
    final newPreferences = UserPreferences.fromMap(_userPreferences.toMap());
    // 在 vertical、horizontal 和 scrolled 之间循环切换
    if (newPreferences.pageTurnMode == 'vertical') {
      newPreferences.pageTurnMode = 'horizontal';
    } else if (newPreferences.pageTurnMode == 'horizontal') {
      newPreferences.pageTurnMode = 'scrolled';
    } else {
      newPreferences.pageTurnMode = 'vertical';
    }
    await updateUserPreferences(newPreferences);
  }

  // 设置字体
  Future<void> setFont(String font) async {
    final newPreferences = UserPreferences.fromMap(_userPreferences.toMap());
    newPreferences.font = font;
    await updateUserPreferences(newPreferences);
  }

  // 清除错误信息
  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }

  // 重置应用状态
  Future<void> resetState() async {
    try {
      _currentBook = null;
      _userPreferences = UserPreferences();
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();

      // 清除所有存储数据
      await StorageService.clearRecentBooks();
    } catch (e) {
      print('重置应用状态失败: $e');
    }
  }
}
