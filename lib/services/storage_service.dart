
import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/epub_book.dart';
import '../constants/app_constants.dart';

class StorageService {
  static SharedPreferences? _prefs;

  // 初始化存储服务
  static Future<SharedPreferences> get _sharedPreferences async {
    if (_prefs == null) {
      _prefs = await SharedPreferences.getInstance();
    }
    return _prefs!;
  }

  // 保存阅读进度
  static Future<void> saveReadingProgress(ReadingProgress progress) async {
    final prefs = await _sharedPreferences;
    final progressMap = progress.toMap();
    final progressJson = json.encode(progressMap);
    await prefs.setString(
      '${AppConstants.storageKeyReadingProgress}_${progress.bookId}',
      progressJson,
    );
  }

  // 读取阅读进度
  static Future<ReadingProgress?> getReadingProgress(String bookId) async {
    final prefs = await _sharedPreferences;
    final progressJson = prefs.getString(
      '${AppConstants.storageKeyReadingProgress}_$bookId',
    );
    if (progressJson != null) {
      final progressMap = json.decode(progressJson);
      return ReadingProgress.fromMap(progressMap);
    }
    return null;
  }

  // 保存书签
  static Future<void> saveBookmark(Bookmark bookmark) async {
    final prefs = await _sharedPreferences;
    final bookmarks = await getBookmarks(bookmark.bookId);
    bookmarks.add(bookmark);
    // 限制书签数量
    if (bookmarks.length > AppConstants.maxBookmarks) {
      bookmarks.removeRange(0, bookmarks.length - AppConstants.maxBookmarks);
    }
    final bookmarksMap = bookmarks.map((b) => b.toMap()).toList();
    final bookmarksJson = json.encode(bookmarksMap);
    await prefs.setString(
      '${AppConstants.storageKeyBookmarks}_${bookmark.bookId}',
      bookmarksJson,
    );
  }

  // 删除书签
  static Future<void> deleteBookmark(String bookId, String bookmarkId) async {
    final prefs = await _sharedPreferences;
    final bookmarks = await getBookmarks(bookId);
    bookmarks.removeWhere((b) => b.id == bookmarkId);
    final bookmarksMap = bookmarks.map((b) => b.toMap()).toList();
    final bookmarksJson = json.encode(bookmarksMap);
    await prefs.setString(
      '${AppConstants.storageKeyBookmarks}_$bookId',
      bookmarksJson,
    );
  }

  // 获取所有书签
  static Future<List<Bookmark>> getBookmarks(String bookId) async {
    final prefs = await _sharedPreferences;
    final bookmarksJson = prefs.getString(
      '${AppConstants.storageKeyBookmarks}_$bookId',
    );
    if (bookmarksJson != null) {
      final bookmarksMap = json.decode(bookmarksJson);
      return (bookmarksMap as List).map((b) => Bookmark.fromMap(b)).toList();
    }
    return [];
  }

  // 保存用户偏好设置
  static Future<void> saveUserPreferences(UserPreferences preferences) async {
    final prefs = await _sharedPreferences;
    final preferencesMap = preferences.toMap();
    final preferencesJson = json.encode(preferencesMap);
    await prefs.setString(AppConstants.storageKeyUserPreferences, preferencesJson);
  }

  // 读取用户偏好设置
  static Future<UserPreferences> getUserPreferences() async {
    final prefs = await _sharedPreferences;
    final preferencesJson = prefs.getString(AppConstants.storageKeyUserPreferences);
    if (preferencesJson != null) {
      final preferencesMap = json.decode(preferencesJson);
      return UserPreferences.fromMap(preferencesMap);
    }
    return UserPreferences();
  }

  // 保存最近阅读的书籍
  static Future<void> saveRecentBook(EpubBook book) async {
    final prefs = await _sharedPreferences;
    final recentBooks = await getRecentBooks();
    // 移除已存在的书籍
    recentBooks.removeWhere((b) => b.id == book.id);
    // 添加到开头
    recentBooks.insert(0, book);
    // 限制数量
    if (recentBooks.length > AppConstants.maxRecentBooks) {
      recentBooks.removeRange(AppConstants.maxRecentBooks, recentBooks.length);
    }
    final recentBooksMap = recentBooks.map((b) => b.toMap()).toList();
    final recentBooksJson = json.encode(recentBooksMap);
    await prefs.setString(AppConstants.storageKeyRecentBooks, recentBooksJson);
  }

  // 获取最近阅读的书籍
  static Future<List<EpubBook>> getRecentBooks() async {
    final prefs = await _sharedPreferences;
    final recentBooksJson = prefs.getString(AppConstants.storageKeyRecentBooks);
    if (recentBooksJson != null) {
      final recentBooksMap = json.decode(recentBooksJson);
      return (recentBooksMap as List).map((b) => EpubBook.fromMap(b)).toList();
    }
    return [];
  }

  // 清除最近阅读记录
  static Future<void> clearRecentBooks() async {
    final prefs = await _sharedPreferences;
    await prefs.remove(AppConstants.storageKeyRecentBooks);
  }

  // 保存书籍到本地存储
  static Future<void> saveBook(EpubBook book) async {
    final prefs = await _sharedPreferences;
    final bookMap = book.toMap();
    final bookJson = json.encode(bookMap);
    await prefs.setString('book_${book.id}', bookJson);
  }

  // 读取书籍
  static Future<EpubBook?> getBook(String bookId) async {
    final prefs = await _sharedPreferences;
    final bookJson = prefs.getString('book_$bookId');
    if (bookJson != null) {
      final bookMap = json.decode(bookJson);
      return EpubBook.fromMap(bookMap);
    }
    return null;
  }

  // 删除书籍记录
  static Future<void> deleteBook(String bookId) async {
    final prefs = await _sharedPreferences;
    // 删除书籍信息
    await prefs.remove('book_$bookId');
    // 删除阅读进度
    await prefs.remove('${AppConstants.storageKeyReadingProgress}_$bookId');
    // 删除书签
    await prefs.remove('${AppConstants.storageKeyBookmarks}_$bookId');
    // 从最近阅读中移除
    final recentBooks = await getRecentBooks();
    recentBooks.removeWhere((b) => b.id == bookId);
    final recentBooksMap = recentBooks.map((b) => b.toMap()).toList();
    final recentBooksJson = json.encode(recentBooksMap);
    await prefs.setString(AppConstants.storageKeyRecentBooks, recentBooksJson);
  }

  // 获取应用数据目录
  static Future<String> getAppDataDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  // 获取临时目录
  static Future<String> getTempDirectory() async {
    final directory = await getTemporaryDirectory();
    return directory.path;
  }

  // 保存文件到本地
  static Future<String> saveFile(String fileName, Uint8List bytes) async {
    final appDir = await getApplicationDocumentsDirectory();
    final file = File('${appDir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  // 读取本地文件
  static Future<Uint8List?> readFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      return await file.readAsBytes();
    }
    return null;
  }

  // 删除本地文件
  static Future<void> deleteFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  // 检查文件是否存在
  static Future<bool> fileExists(String filePath) async {
    final file = File(filePath);
    return await file.exists();
  }

  // 获取目录大小
  static Future<int> getDirectorySize(String directoryPath) async {
    final directory = Directory(directoryPath);
    int size = 0;
    if (await directory.exists()) {
      final files = directory.listSync(recursive: true);
      for (final file in files) {
        if (file is File) {
          size += await file.length();
        }
      }
    }
    return size;
  }

  // 清除缓存
  static Future<void> clearCache() async {
    final tempDir = await getTempDirectory();
    final directory = Directory(tempDir);
    if (await directory.exists()) {
      await directory.delete(recursive: true);
      await directory.create();
    }
  }

  // 获取缓存大小
  static Future<String> getCacheSize() async {
    final tempDir = await getTempDirectory();
    final size = await getDirectorySize(tempDir);
    return _formatFileSize(size);
  }

  // 格式化文件大小
  static String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}
