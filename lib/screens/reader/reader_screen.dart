import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_epub_viewer/flutter_epub_viewer.dart';
import '../../providers/app_provider.dart';
import '../../models/epub_book.dart' as epub_model;
import '../../services/storage_service.dart';

class ReaderScreen extends StatefulWidget {
  final epub_model.EpubBook book;

  const ReaderScreen({Key? key, required this.book}) : super(key: key);

  @override
  _ReaderScreenState createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late AppProvider _appProvider;
  late epub_model.EpubBook _book;
  late EpubController epubController;
  bool _showMenu = false;
  bool _showChapters = false;
  List<EpubChapter> _chapters = [];
  double _currentProgress = 0.0;
  String _currentChapterTitle = '';

  @override
  void initState() {
    super.initState();
    _appProvider = Provider.of<AppProvider>(context, listen: false);
    _book = widget.book;
    epubController = EpubController();
    
    // 检查书籍是否正在加载
    if (_book.isLoading) {
      print('ReaderScreen初始化失败: 书籍正在加载中');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('书籍正在导入中，请稍后再试'), backgroundColor: Colors.red),
        );
      });
      return;
    }
    
    print('ReaderScreen初始化: bookId=${_book.id}, title=${_book.title}');
  }

  Future<void> _updateReadingProgress(double progress) async {
    await _appProvider.updateReadingProgress(
      _book.id,
      0, // 使用章节索引0，实际章节信息从WebView获取
      progress,
      progress,
    );
  }

  void _toggleMenu() {
    setState(() {
      _showMenu = !_showMenu;
      if (_showMenu) {
        _showChapters = false;
      }
    });
  }

  void _toggleChapters() {
    setState(() {
      _showChapters = !_showChapters;
      if (_showChapters) {
        _showMenu = false;
      }
    });
  }

  void _toggleNightMode() {
    _appProvider.toggleNightMode();
    // EpubViewer会自动处理夜间模式切换
  }

  void _adjustFontSize(double delta) {
    _appProvider.adjustFontSize(delta);
    // EpubViewer会自动处理字体大小调整
  }

  void _adjustLineHeight(double delta) {
    _appProvider.adjustLineHeight(delta);
    // EpubViewer会自动处理行高调整
  }

  void _adjustMargin(double delta) {
    _appProvider.adjustMargin(delta);
    // EpubViewer会自动处理边距调整
  }

  void _togglePageTurnMode() {
    _appProvider.togglePageTurnMode();
    // EpubViewer会自动处理翻页模式切换
  }

  // 添加书签
  Future<void> _addBookmark() async {
    try {
      final bookmark = epub_model.Bookmark(
        id: 'bookmark_${DateTime.now().millisecondsSinceEpoch}',
        bookId: _book.id,
        chapterId: 'current_chapter',
        chapterTitle: _currentChapterTitle,
        content: '当前位置',
        position: (_currentProgress * 100).toInt(),
      );

      await StorageService.saveBookmark(bookmark);
      _showSuccessMessage('书签已添加');
    } catch (e) {
      print('添加书签失败: $e');
      _showErrorMessage('添加书签失败');
    }
  }

  // 显示书签列表
  Future<void> _showBookmarks() async {
    try {
      final bookmarks = await StorageService.getBookmarks(_book.id);
      if (bookmarks.isEmpty) {
        _showSuccessMessage('暂无书签');
        return;
      }

      showModalBottomSheet(
        context: context,
        builder: (context) {
          final userPreferences = _appProvider.userPreferences;
          final isNightMode = userPreferences.nightMode;

          return Container(
            color: isNightMode ? Colors.grey[900] : Colors.white,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '书签列表',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isNightMode ? Colors.white : Colors.black,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          color: isNightMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: bookmarks.length,
                    itemBuilder: (context, index) {
                      final bookmark = bookmarks[index];
                      return ListTile(
                        title: Text(
                          bookmark.chapterTitle,
                          style: TextStyle(
                            color: isNightMode ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          bookmark.content,
                          style: TextStyle(
                            fontSize: 14,
                            color: isNightMode ? Colors.grey[400] : Colors.grey,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          onPressed: () async {
                            await StorageService.deleteBookmark(
                              _book.id,
                              bookmark.id,
                            );
                            Navigator.pop(context);
                            _showBookmarks();
                          },
                          icon: Icon(Icons.delete, color: Colors.red),
                        ),
                        onTap: () {
                          // 跳转到书签位置
                          Navigator.pop(context);
                          // 使用EpubController跳转到对应的阅读进度
                          epubController.toProgressPercentage(bookmark.position / 100);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      print('获取书签列表失败: $e');
      _showErrorMessage('获取书签列表失败');
    }
  }

  // 显示搜索框
  void _showSearch() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final userPreferences = _appProvider.userPreferences;
        final isNightMode = userPreferences.nightMode;
        final TextEditingController _searchController = TextEditingController();

        return Container(
          color: isNightMode ? Colors.grey[900] : Colors.white,
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: '搜索内容',
                          hintStyle: TextStyle(
                            color: isNightMode ? Colors.grey[400] : Colors.grey,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.blue),
                          ),
                        ),
                        style: TextStyle(
                          color: isNightMode ? Colors.white : Colors.black,
                        ),
                        autofocus: true,
                        onSubmitted: (query) {
                          _performSearch(query);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    IconButton(
                      onPressed: () {
                        _performSearch(_searchController.text);
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.search,
                        color: isNightMode ? Colors.white : Colors.black,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close,
                        color: isNightMode ? Colors.white : Colors.black,
                      ),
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

  // 执行搜索
  void _performSearch(String query) {
    if (query.isEmpty) return;
    // 使用EpubController执行搜索
    epubController.search(query: query);
  }

  // 显示成功消息
  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  // 显示错误消息
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return Scaffold(
      body: Container(
        color: isNightMode ? Colors.black : Colors.white,
        child: Column(
          children: [
            // 阅读内容
            Expanded(
              child: Stack(
                children: [
                  _buildEpubViewer(),
                  // 透明的GestureDetector，用于捕获点击事件
                  GestureDetector(
                    onTapUp: (TapUpDetails details) {
                      // 计算点击位置是否在中间区域（距离上下左右10%）
                      final RenderBox renderBox =
                          context.findRenderObject() as RenderBox;
                      final size = renderBox.size;
                      final offset = renderBox.globalToLocal(
                        details.globalPosition,
                      );

                      final double margin = 0.1; // 10% margin
                      final bool isInMiddleArea =
                          offset.dx >= size.width * margin &&
                          offset.dx <= size.width * (1 - margin) &&
                          offset.dy >= size.height * margin &&
                          offset.dy <= size.height * (1 - margin);

                      if (isInMiddleArea) {
                        _toggleMenu();
                      }
                    },
                    behavior: HitTestBehavior.translucent,
                  ),
                ],
              ),
            ),

            // 顶部菜单
            if (_showMenu) _buildTopMenu(),

            // 底部菜单
            if (_showMenu) _buildBottomMenu(),

            // 章节列表
            if (_showChapters) _buildChaptersList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEpubViewer() {
    final userPreferences = _appProvider.userPreferences;
    final isAsset = _book.filePath.startsWith('assets/');
    final isNightMode = userPreferences.nightMode;

    print('开始构建EpubViewer，bookId=${_book.id}, title=${_book.title}, filePath=${_book.filePath}');

    // 确定EPUB源
    late EpubSource epubSource;
    if (isAsset) {
      epubSource = EpubSource.fromAsset(_book.filePath);
    } else {
      epubSource = EpubSource.fromFile(File(_book.filePath));
    }

    // 配置显示设置
    final displaySettings = EpubDisplaySettings(
      flow: userPreferences.pageTurnMode == 'scrolled' ? EpubFlow.scrolled : EpubFlow.paginated,
      snap: true,
    );

    return EpubViewer(
      epubController: epubController,
      epubSource: epubSource,
      displaySettings: displaySettings,
      onChaptersLoaded: (chapters) {
        print('章节加载完成: $chapters');
        if (mounted) {
          setState(() {
            _chapters = chapters;
            if (chapters.isNotEmpty) {
              _currentChapterTitle = chapters[0].title;
              print('当前章节: ${_currentChapterTitle}');
            }
          });
        }
      },
      onEpubLoaded: () async {
        print('EPUB加载完成');
        // 加载保存的阅读进度
        try {
          final progress = await StorageService.getReadingProgress(_book.id);
          if (progress != null && mounted) {
            setState(() {
              _currentProgress = progress.overallProgress;
            });
            // 跳转到保存的阅读位置
            epubController.toProgressPercentage(progress.overallProgress);
          }
        } catch (e) {
          print('加载阅读进度失败: $e');
        }
      },
      onRelocated: (value) {
        print('位置变化: $value');
        if (mounted) {
          setState(() {
            _currentProgress = 0.0; // 暂时设置为0.0，需要根据实际API获取
          });
          _updateReadingProgress(0.0);
        }
      },
      onTextSelected: (epubTextSelection) {
        print('文本选择: $epubTextSelection');
        // 处理文本选择
      },
      onAnnotationClicked: (annotation, data) {
        print('注释点击: $annotation, $data');
        // 处理注释点击
      },
    );
  }



  Widget _buildTopMenu() {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return Container(
      color: isNightMode ? Colors.grey[900] : Colors.white,
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back),
            color: isNightMode ? Colors.white : Colors.black,
          ),
          Column(
            children: [
              Text(
                _book.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isNightMode ? Colors.white : Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                _currentChapterTitle.isNotEmpty
                    ? _currentChapterTitle
                    : '加载中...',
                style: TextStyle(
                  fontSize: 14,
                  color: isNightMode ? Colors.grey[400] : Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          IconButton(
            onPressed: _toggleChapters,
            icon: Icon(Icons.list),
            color: isNightMode ? Colors.white : Colors.black,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomMenu() {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return Container(
      color: isNightMode ? Colors.grey[900] : Colors.white,
      padding: EdgeInsets.fromLTRB(16, 16, 16, 48),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // 阅读进度
            Container(
              margin: EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '阅读进度',
                        style: TextStyle(
                          fontSize: 14,
                          color: isNightMode ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        '${(_currentProgress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 14,
                          color: isNightMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Slider(
                    value: _currentProgress,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (value) {
                      setState(() {
                        _currentProgress = value;
                      });
                    },
                    onChangeEnd: (value) {
                      // 拖动结束时，跳转到对应的阅读位置
                      epubController.toProgressPercentage(value);
                      _updateReadingProgress(value);
                    },
                    activeColor: isNightMode ? Colors.blue : Colors.blue,
                    inactiveColor: isNightMode
                        ? Colors.grey[700]
                        : Colors.grey[200],
                  ),
                  // 页数显示
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '第 ${(1).toString()} 页 / 共 ${(1).toString()} 页',
                        style: TextStyle(
                          fontSize: 12,
                          color: isNightMode
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 字体大小调整
            Container(
              margin: EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '字体大小',
                        style: TextStyle(
                          fontSize: 14,
                          color: isNightMode ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        '${userPreferences.fontSize}px',
                        style: TextStyle(
                          fontSize: 14,
                          color: isNightMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.text_decrease),
                        color: isNightMode ? Colors.white : Colors.black,
                        onPressed: () => _adjustFontSize(-1),
                      ),
                      Expanded(
                        child: Slider(
                          value: userPreferences.fontSize.toDouble(),
                          min: 12.0,
                          max: 24.0,
                          divisions: 12,
                          onChanged: (value) {
                            final newPreferences = epub_model.UserPreferences.fromMap(
                              userPreferences.toMap(),
                            );
                            newPreferences.fontSize = value;
                            _appProvider.updateUserPreferences(newPreferences);
                          },
                          activeColor: isNightMode ? Colors.blue : Colors.blue,
                          inactiveColor: isNightMode
                              ? Colors.grey[700]
                              : Colors.grey[200],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.text_increase),
                        color: isNightMode ? Colors.white : Colors.black,
                        onPressed: () => _adjustFontSize(1),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 阅读设置
            Container(
              width: double.infinity,
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _buildSettingButton(
                    icon: Icons.bookmark,
                    label: '书签',
                    onPressed: _showBookmarks,
                  ),
                  _buildSettingButton(
                    icon: Icons.search,
                    label: '搜索',
                    onPressed: _showSearch,
                  ),
                  _buildSettingButton(
                    icon: Icons.list,
                    label: '目录',
                    onPressed: _toggleChapters,
                  ),
                  _buildSettingButton(
                    icon: Icons.brightness_medium,
                    label: isNightMode ? '日间' : '夜间',
                    onPressed: _toggleNightMode,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return GestureDetector(
      onTap: onPressed,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isNightMode ? Colors.grey[800] : Colors.grey[100],
            ),
            child: Icon(
              icon,
              size: 24,
              color: isNightMode ? Colors.white : Colors.black,
            ),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isNightMode ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChaptersList() {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return Container(
      width: double.infinity,
      height: 300,
      color: isNightMode ? Colors.grey[900] : Colors.white,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '章节列表',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isNightMode ? Colors.white : Colors.black,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showChapters = false;
                    });
                  },
                  icon: Icon(Icons.close),
                  color: isNightMode ? Colors.white : Colors.black,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _chapters.length,
              itemBuilder: (context, index) {
                final chapter = _chapters[index];
                return ListTile(
                  title: Text(
                    chapter.title,
                    style: TextStyle(
                      fontSize: 14,
                      color: isNightMode ? Colors.white : Colors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    // 跳转到章节
                    epubController.display(cfi: chapter.href);
                    setState(() {
                      _showChapters = false;
                      _currentChapterTitle = chapter.title;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // 清空缓存数据
    _chapters.clear();
    super.dispose();
  }
}
