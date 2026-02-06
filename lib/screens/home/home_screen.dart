
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/app_provider.dart';
import '../../services/epub_service.dart';
import '../../services/permission_service.dart';
import '../../services/storage_service.dart';
import '../../models/epub_book.dart';
import '../../constants/app_constants.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late AppProvider _appProvider;
  bool _isLoading = false;
  double _loadingProgress = 0.0;
  String _loadingStatus = '';
  List<EpubBook> _books = [];

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
      _loadingStatus = '正在初始化...';
    });
    
    _appProvider = Provider.of<AppProvider>(context, listen: false);
    
    // 并行执行初始化操作
    final initializeFuture = _appProvider.initialize();
    final loadBooksFuture = _loadBooks();
    
    await Future.wait([initializeFuture, loadBooksFuture]);
    
    setState(() {
      _isLoading = false;
      _loadingStatus = '';
    });
  }

  Future<void> _loadBooks() async {
    try {
      // 从存储中加载最近阅读的书籍
      final recentBooks = await StorageService.getRecentBooks();
      setState(() {
        _books = recentBooks;
      });
    } catch (e) {
      print('加载书籍失败: $e');
      setState(() {
        _books = [];
      });
    }
  }

  Future<void> _pickEpubFile() async {
    EpubBook? initialBook;
    try {
      // 检查存储权限
      final hasPermission = await PermissionService.checkStoragePermission();
      if (!hasPermission) {
        final granted = await PermissionService.requestStoragePermission();
        if (!granted) {
          _showPermissionError();
          return;
        }
      }

      // 选择EPUB文件
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['epub'],
        dialogTitle: '选择EPUB文件',
      );

      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files[0].path!;
        final fileName = filePath.split(Platform.pathSeparator).last;
        final title = fileName.replaceAll('.epub', '').replaceAll('_', ' ');

        // 检查是否已经导入过该文件
        // 1. 检查当前列表
        final existingBook = _books.firstWhere(
          (book) => book.filePath == filePath,
          orElse: () => EpubBook(id: '', title: '', author: '', coverPath: '', filePath: '', chapters: [], metadata: EpubMetadata(title: '', author: '', publicationDate: DateTime.now())),
        );

        if (existingBook.id.isNotEmpty) {
          _showError('该书籍已经导入过了');
          return;
        }

        // 2. 检查存储中是否已经存在该书籍
        final recentBooks = await StorageService.getRecentBooks();
        final storedBook = recentBooks.firstWhere(
          (book) => book.filePath == filePath,
          orElse: () => EpubBook(id: '', title: '', author: '', coverPath: '', filePath: '', chapters: [], metadata: EpubMetadata(title: '', author: '', publicationDate: DateTime.now())),
        );

        if (storedBook.id.isNotEmpty) {
          _showError('该书籍已经导入过了');
          return;
        }

        // 3. 检查文件名是否相同（处理路径不同但文件相同的情况）
        final sameNameBook = _books.firstWhere(
          (book) => book.filePath.split(Platform.pathSeparator).last == fileName,
          orElse: () => EpubBook(id: '', title: '', author: '', coverPath: '', filePath: '', chapters: [], metadata: EpubMetadata(title: '', author: '', publicationDate: DateTime.now())),
        );

        if (sameNameBook.id.isNotEmpty) {
          _showError('该书籍已经导入过了');
          return;
        }

        // 4. 检查存储中是否有相同文件名的书籍
        final sameNameStoredBook = recentBooks.firstWhere(
          (book) => book.filePath.split(Platform.pathSeparator).last == fileName,
          orElse: () => EpubBook(id: '', title: '', author: '', coverPath: '', filePath: '', chapters: [], metadata: EpubMetadata(title: '', author: '', publicationDate: DateTime.now())),
        );

        if (sameNameStoredBook.id.isNotEmpty) {
          _showError('该书籍已经导入过了');
          return;
        }

        // 移除全局加载状态，使用书籍对象的isLoading属性

        // 创建初始书籍对象，设置为加载中
        initialBook = EpubBook(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          author: '未知作者',
          coverPath: '',
          filePath: filePath,
          chapters: [],
          metadata: EpubMetadata(
            title: title,
            author: '未知作者',
            publicationDate: DateTime.now(),
          ),
          isLoading: true,
          loadingProgress: 0.0,
        );
        print('创建初始书籍对象，书名: $title');

        // 添加到书籍列表
        setState(() {
          _books.add(initialBook!);
        });

        // 解析EPUB文件
        final book = await EpubService.parseEpubFile(
          filePath,
          onProgress: (progress, status) {
            setState(() {
              // 只更新书籍的加载进度，不更新全局状态
              initialBook!.loadingProgress = progress;
            });
          },
        );

        // 更新书籍状态为加载完成
        initialBook.isLoading = false;
        initialBook.loadingProgress = 1.0;

        // 设置为当前书籍
        await _appProvider.setCurrentBook(book);

        // 替换临时书籍对象
        setState(() {
          final index = _books.indexOf(initialBook!);
          if (index != -1) {
            _books[index] = book;
          }
        });

        setState(() {
          _isLoading = false;
          _loadingProgress = 0.0;
          _loadingStatus = '';
        });

        // 导入完成，不自动打开图书
        _showSuccessMessage('图书导入成功');
        print('图书导入完成，书名: ${book.title}');
        print('导入的书籍数量: ${_books.length}');
      }
    } catch (e) {
      // 移除全局加载状态的设置
      _showError('解析EPUB文件失败');
      print('解析EPUB文件失败: $e');
      // 从列表中移除临时书籍对象
      if (initialBook != null) {
        setState(() {
          _books.remove(initialBook);
        });
      }
    }
  }

  Future<void> _loadBuiltInEpubs() async {
    try {
      setState(() {
        _isLoading = true;
        _loadingProgress = 0.0;
        _loadingStatus = '开始加载内置书籍...';
      });

      // 加载内置EPUB资源
      final builtInBooks = await EpubService.loadBuiltInEpubs(
        onProgress: (progress, status) {
          setState(() {
            _loadingProgress = progress;
            _loadingStatus = status;
          });
        },
      );
      if (builtInBooks.isNotEmpty) {
        // 添加到书籍列表
        setState(() {
          _books.addAll(builtInBooks);
        });
      }

      setState(() {
        _isLoading = false;
        _loadingProgress = 0.0;
        _loadingStatus = '';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadingProgress = 0.0;
        _loadingStatus = '';
      });
      _showError('加载内置EPUB资源失败');
      print('加载内置EPUB资源失败: $e');
    }
  }

  void _navigateToReader(EpubBook book) {
    // 检查书籍是否正在加载
    if (book.isLoading) {
      _showError('书籍正在导入中，请稍后再试');
      return;
    }
    
    // 确保书籍已经保存到存储中
    StorageService.saveRecentBook(book).then((_) {
      Navigator.pushNamed(
        context,
        '/reader',
        arguments: book,
      ).then((_) {
        // 从阅读器返回时，重新加载书籍列表
        _loadBooks();
      });
    }).catchError((e) {
      print('保存书籍失败: $e');
    });
  }

  void _navigateToSettings() {
    Navigator.pushNamed(context, '/settings');
  }

  void _showPermissionError() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('权限错误'),
        content: Text('需要存储权限才能读取EPUB文件'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await PermissionService.openAppSettings();
            },
            child: Text('去设置'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('错误'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('确定'),
          ),
        ],
      ),
    );
  }

  // 显示删除确认对话框
  void _showDeleteDialog(EpubBook book) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('删除书籍'),
        content: Text('您确定要删除 "${book.title}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _removeFromHome(book);
            },
            child: Text('仅移除主页'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteBook(book);
            },
            child: Text('删除本地图书', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // 仅从主页移除书籍
  Future<void> _removeFromHome(EpubBook book) async {
    try {
      // 从书籍列表中移除
      setState(() {
        _books.remove(book);
      });

      // 从存储中移除
      await StorageService.deleteBook(book.id);

      // 清理对应缓存
      await StorageService.clearCache();

      _showSuccessMessage('书籍已从主页移除');
    } catch (e) {
      print('移除书籍失败: $e');
      _showError('移除书籍失败');
    }
  }

  // 删除本地图书
  Future<void> _deleteBook(EpubBook book) async {
    try {
      // 从书籍列表中移除
      setState(() {
        _books.remove(book);
      });

      // 删除本地文件
      if (book.filePath.isNotEmpty) {
        final file = File(book.filePath);
        if (await file.exists()) {
          await file.delete();
        }
      }

      // 清理对应缓存
      await StorageService.clearCache();

      // 从存储中移除
      await StorageService.deleteBook(book.id);

      _showSuccessMessage('书籍已删除');
    } catch (e) {
      print('删除书籍失败: $e');
      _showError('删除书籍失败');
    }
  }

  // 显示成功消息
  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appName),
            Text(
              AppConstants.appNameEn,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _navigateToSettings,
            icon: Icon(Icons.settings),
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Container(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _loadingStatus,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24),
                    LinearProgressIndicator(
                      value: _loadingProgress,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      minHeight: 12,
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${(_loadingProgress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    SizedBox(height: 32),
                    CircularProgressIndicator(),
                  ],
                ),
              ),
            )
          : _buildBookList(),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _loadBuiltInEpubs,
            heroTag: 'load_built_in',
            child: Icon(Icons.book),
            tooltip: '加载内置书籍',
            backgroundColor: Colors.blue.shade700,
          ),
          SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _pickEpubFile,
            heroTag: 'pick_file',
            child: Icon(Icons.add),
            tooltip: '添加本地书籍',
          ),
        ],
      ),
    );
  }

  Widget _buildBookList() {
    if (_books.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              '暂无书籍',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '点击右下角按钮添加书籍',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        return _buildBookItem(book);
      },
    );
  }

  Widget _buildBookItem(EpubBook book) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: book.isLoading ? null : () => _navigateToReader(book),
        child: Container(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              _buildBookCover(book),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title.isNotEmpty ? book.title : '未知书名',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      '作者: ${book.author}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    if (book.isLoading) ...[
                      Text(
                        '加载进度: ${(book.loadingProgress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      LinearProgressIndicator(
                        value: book.loadingProgress,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    ] else if (book.readingProgress > 0) ...[
                      Text(
                        '阅读进度: ${(book.readingProgress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      LinearProgressIndicator(
                        value: book.readingProgress,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 12),
              book.isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      children: [
                        IconButton(
                          onPressed: () => _navigateToReader(book),
                          icon: Icon(Icons.arrow_forward_ios),
                          color: null,
                        ),
                        IconButton(
                          onPressed: () => _showDeleteDialog(book),
                          icon: Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookCover(EpubBook book) {
    return Container(
      width: 60,
      height: 90,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: Colors.blue[100],
        image: book.coverPath.isNotEmpty
            ? DecorationImage(
                image: AssetImage(book.coverPath),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: book.coverPath.isEmpty
          ? Center(
              child: Icon(
                Icons.book,
                size: 32,
                color: Colors.blue,
              ),
            )
          : null,
    );
  }
}
