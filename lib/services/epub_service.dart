
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_epub_viewer/flutter_epub_viewer.dart' as epub_viewer;
import 'package:path_provider/path_provider.dart';
import '../models/epub_book.dart';

class EpubService {
  static Future<EpubBook> parseEpubFile(String filePath, {Function(double, String)? onProgress}) async {
    try {
      // 检查文件大小
      final file = File(filePath);
      final fileSize = await file.length();
      print('解析EPUB文件: $filePath, 大小: ${fileSize ~/ 1024}KB');
      
      // 通知开始加载
      onProgress?.call(0.1, '检查文件大小...');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 生成唯一ID
      onProgress?.call(0.2, '生成书籍ID...');
      final bookId = _generateBookId(filePath);
      await Future.delayed(Duration(milliseconds: 100));
      
      // 读取EPUB文件数据
      onProgress?.call(0.3, '读取文件数据...');
      final epubData = await file.readAsBytes();
      print('文件读取完成，大小: ${epubData.length} 字节');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 提取元数据（这里使用文件名作为标题）
      onProgress?.call(0.4, '提取元数据...');
      final fileName = file.path.split(Platform.pathSeparator).last;
      final title = fileName.replaceAll('.epub', '').replaceAll('_', ' ');
      print('提取的书名: $title');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 创建基本的元数据
      onProgress?.call(0.5, '创建书籍信息...');
      final metadata = EpubMetadata(
        title: title,
        author: '未知作者',
        publisher: '',
        description: '',
        language: '',
        identifier: '',
        coverId: '',
        epubVersion: '3.0',
        subjects: [],
        creators: [],
        publicationDate: DateTime.now(),
      );
      await Future.delayed(Duration(milliseconds: 100));
      
      // 解析章节列表
      onProgress?.call(0.6, '解析章节列表...');
      final chapters = await _extractChapters(filePath, epubData);
      print('章节列表解析完成，共 ${chapters.length} 章');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 提取封面
      onProgress?.call(0.8, '提取封面...');
      final coverPath = await _extractCover(filePath, epubData);
      print('封面提取完成: $coverPath');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 通知加载完成
      onProgress?.call(1.0, '加载完成...');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 创建EpubBook对象
      return EpubBook(
        id: bookId,
        title: title,
        author: '未知作者',
        coverPath: coverPath,
        filePath: filePath,
        chapters: chapters,
        metadata: metadata,
      );
    } catch (e) {
      print('解析EPUB文件失败: $e');
      onProgress?.call(-1, '加载失败...');
      throw Exception('解析EPUB文件失败');
    }
  }

  static Future<EpubBook> parseEpubAsset(String assetPath, {Function(double, String)? onProgress}) async {
    try {
      // 通知开始加载
      onProgress?.call(0.1, '加载资源文件...');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 从assets读取EPUB文件
      onProgress?.call(0.2, '读取文件数据...');
      final epubData = await _loadAssetBytes(assetPath);
      print('资源文件读取完成，大小: ${epubData.length} 字节');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 生成唯一ID
      onProgress?.call(0.3, '生成书籍ID...');
      final bookId = _generateBookId(assetPath);
      await Future.delayed(Duration(milliseconds: 100));
      
      // 提取元数据（这里使用文件名作为标题）
      onProgress?.call(0.4, '提取元数据...');
      final fileName = assetPath.split('/').last;
      final title = fileName.replaceAll('.epub', '');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 创建基本的元数据
      onProgress?.call(0.5, '创建书籍信息...');
      final metadata = EpubMetadata(
        title: title,
        author: '未知作者',
        publisher: '',
        description: '',
        language: '',
        identifier: '',
        coverId: '',
        epubVersion: '3.0',
        subjects: [],
        creators: [],
        publicationDate: DateTime.now(),
      );
      await Future.delayed(Duration(milliseconds: 100));
      
      // 解析章节列表
      onProgress?.call(0.6, '解析章节列表...');
      final chapters = await _extractChapters(assetPath, epubData);
      print('章节列表解析完成，共 ${chapters.length} 章');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 提取封面
      onProgress?.call(0.8, '提取封面...');
      final coverPath = await _extractCover(assetPath, epubData);
      print('封面提取完成: $coverPath');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 通知加载完成
      onProgress?.call(1.0, '加载完成...');
      await Future.delayed(Duration(milliseconds: 100));
      
      // 创建EpubBook对象
      return EpubBook(
        id: bookId,
        title: title,
        author: '未知作者',
        coverPath: coverPath.isNotEmpty ? coverPath : 'assets/images/cover_placeholder.png',
        filePath: assetPath,
        chapters: chapters,
        metadata: metadata,
      );
    } catch (e) {
      print('解析EPUB资源失败: $e');
      onProgress?.call(-1, '加载失败...');
      throw Exception('解析EPUB资源失败');
    }
  }

  // 注意：使用flutter_epub_viewer时，不再需要这些解析方法
  // flutter_epub_viewer主要用于阅读，不提供详细的解析API

  static Future<Uint8List> _loadAssetBytes(String assetPath) async {
    try {
      // 从assets加载EPUB文件
      final bytes = await rootBundle.load(assetPath);
      return bytes.buffer.asUint8List();
    } catch (e) {
      print('加载assets文件失败: $e');
      throw Exception('加载assets文件失败');
    }
  }

  static String _generateBookId(String filePath) {
    // 使用文件路径和修改时间生成唯一ID
    final file = File(filePath);
    final lastModified = file.lastModifiedSync().millisecondsSinceEpoch;
    final hash = '$filePath$lastModified'.hashCode;
    return 'book_${hash.abs()}';
  }

  static Future<List<EpubChapter>> _extractChapters(String filePath, Uint8List epubData) async {
    try {
      // 这里实现章节提取逻辑
      // 由于flutter_epub_viewer不提供详细的解析API，我们创建基本的章节结构
      // 在实际应用中，可能需要使用更专业的EPUB解析库
      final chapters = [
        EpubChapter(
          id: 'chapter_0',
          title: '正文',
          contentPath: '',
        ),
      ];
      return chapters;
    } catch (e) {
      print('提取章节失败: $e');
      // 返回默认章节
      return [
        EpubChapter(
          id: 'chapter_0',
          title: '正文',
          contentPath: '',
        ),
      ];
    }
  }

  static Future<String> _extractCover(String filePath, Uint8List epubData) async {
    try {
      // 这里实现封面提取逻辑
      // 由于flutter_epub_viewer不提供详细的解析API，我们使用默认封面
      // 在实际应用中，可能需要使用更专业的EPUB解析库
      return '';
    } catch (e) {
      print('提取封面失败: $e');
      return '';
    }
  }

  static Future<String> getChapterContent(EpubBook epubBook, int chapterIndex) async {
    try {
      if (chapterIndex < 0 || chapterIndex >= epubBook.chapters.length) {
        throw Exception('章节索引超出范围');
      }
      
      // 使用flutter_epub_viewer的API
      // 注意：flutter_epub_viewer主要用于阅读，不提供提取章节内容的API
      // 这里我们返回一个基本的内容
      return '这是书籍内容示例。\n\n由于flutter_epub_viewer不提供详细的章节内容提取API，\n我们无法显示实际的书籍内容。\n\n您可以使用其他EPUB解析库来获取更详细的内容。';
    } catch (e) {
      print('获取章节内容失败: $e');
      return '章节内容加载失败';
    }
  }

  static Future<List<EpubBook>> loadBuiltInEpubs({Function(double, String)? onProgress}) async {
    try {
      // 加载内置的EPUB资源
      final builtInEpubs = <EpubBook>[];
      
      // 这里需要手动指定内置的EPUB文件路径
      // 因为Flutter无法直接列出assets目录中的文件
      final builtInEpubPaths = [
        'assets/epub/sample.epub',
      ];
      
      if (builtInEpubPaths.isEmpty) {
        onProgress?.call(1.0, '无内置书籍...');
        return [];
      }
      
      for (int i = 0; i < builtInEpubPaths.length; i++) {
        final assetPath = builtInEpubPaths[i];
        try {
          onProgress?.call(0.2 + (i / builtInEpubPaths.length) * 0.7, '加载内置书籍 ${i + 1}/${builtInEpubPaths.length}...');
          // 检查文件是否存在
          await rootBundle.load(assetPath);
          // 解析EPUB文件
          final book = await parseEpubAsset(assetPath, onProgress: (progress, status) {
            final overallProgress = 0.2 + (i / builtInEpubPaths.length) * 0.7 + progress * 0.7 / builtInEpubPaths.length;
            onProgress?.call(overallProgress, status);
          });
          builtInEpubs.add(book);
        } catch (e) {
          print('加载内置EPUB文件失败: $assetPath - $e');
        }
      }
      
      onProgress?.call(1.0, '加载完成...');
      return builtInEpubs;
    } catch (e) {
      print('加载内置EPUB失败: $e');
      onProgress?.call(-1, '加载失败...');
      return [];
    }
  }

  static bool isEpubFile(String filePath) {
    return filePath.toLowerCase().endsWith('.epub');
  }

  static Future<int> getEpubFileSize(String filePath) async {
    final file = File(filePath);
    return await file.length();
  }

  static Future<bool> validateEpubFile(String filePath) async {
    try {
      // 使用flutter_epub_viewer的API验证EPUB文件
      // 注意：flutter_epub_viewer主要用于阅读，不提供详细的验证API
      // 这里我们只检查文件是否存在且是EPUB文件
      final file = File(filePath);
      return await file.exists() && isEpubFile(filePath);
    } catch (e) {
      return false;
    }
  }

  // 创建EpubController实例
  static epub_viewer.EpubController createEpubController() {
    return epub_viewer.EpubController();
  }

  // 获取EPUB来源
  static epub_viewer.EpubSource getEpubSource(String path, {bool isAsset = false}) {
    try {
      print('获取EPUB来源: path=$path, isAsset=$isAsset');
      if (isAsset) {
        print('使用资产来源: $path');
        return epub_viewer.EpubSource.fromAsset(path);
      } else {
        // 检查文件是否存在
        final file = File(path);
        if (file.existsSync()) {
          print('使用文件来源: ${file.path}');
          return epub_viewer.EpubSource.fromFile(file);
        } else {
          print('文件不存在: $path');
          // 如果文件不存在，尝试从assets加载
          print('尝试从assets加载: $path');
          return epub_viewer.EpubSource.fromAsset(path);
        }
      }
    } catch (e) {
      print('获取EPUB来源失败: $e');
      // 出错时返回一个默认的资产来源，避免应用崩溃
      return epub_viewer.EpubSource.fromAsset('assets/epub/sample.epub');
    }
  }

  // 获取EPUB来源（从URL）
  static epub_viewer.EpubSource getEpubSourceFromUrl(String url) {
    return epub_viewer.EpubSource.fromUrl(url);
  }
}

