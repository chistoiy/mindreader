
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../services/storage_service.dart';
import '../../constants/app_constants.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppProvider _appProvider;
  String _cacheSize = '0 B';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _appProvider = Provider.of<AppProvider>(context, listen: false);
    _loadCacheSize();
  }

  Future<void> _loadCacheSize() async {
    try {
      final size = await StorageService.getCacheSize();
      setState(() {
        _cacheSize = size;
      });
    } catch (e) {
      print('获取缓存大小失败: $e');
    }
  }

  Future<void> _clearCache() async {
    try {
      setState(() {
        _isLoading = true;
      });

      await StorageService.clearCache();
      await _loadCacheSize();

      setState(() {
        _isLoading = false;
      });

      _showSuccessMessage('缓存已清除');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('清除缓存失败');
      print('清除缓存失败: $e');
    }
  }

  Future<void> _clearRecentBooks() async {
    try {
      setState(() {
        _isLoading = true;
      });

      await StorageService.clearRecentBooks();

      setState(() {
        _isLoading = false;
      });

      _showSuccessMessage('最近阅读记录已清除');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('清除最近阅读记录失败');
      print('清除最近阅读记录失败: $e');
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  // 获取翻页模式的显示文本
  String _getPageTurnModeText(String pageTurnMode) {
    switch (pageTurnMode) {
      case 'vertical':
        return '上下翻页';
      case 'horizontal':
        return '左右翻页';
      case 'scrolled':
        return '上下滚动';
      default:
        return '上下翻页';
    }
  }

  @override
  Widget build(BuildContext context) {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return Scaffold(
      appBar: AppBar(
        title: Text('设置'),
        backgroundColor: isNightMode ? Colors.grey[900] : Colors.blue,
      ),
      body: Container(
        color: isNightMode ? Colors.black : Colors.grey[100],
        child: ListView(
          children: [
            // 阅读设置
            _buildSectionHeader('阅读设置'),
            _buildSettingItem(
              icon: Icons.brightness_medium,
              title: '夜间模式',
              subtitle: isNightMode ? '已开启' : '已关闭',
              trailing: Switch(
                value: isNightMode,
                onChanged: (value) {
                  _appProvider.toggleNightMode();
                },
              ),
            ),
            _buildSettingItem(
              icon: Icons.format_size,
              title: '默认字号',
              subtitle: '${userPreferences.fontSize}px',
              onTap: () {
                // 这里可以打开字号调整对话框
              },
            ),
            _buildSettingItem(
              icon: Icons.format_line_spacing,
              title: '默认行间距',
              subtitle: '${userPreferences.lineHeight.toStringAsFixed(1)}',
              onTap: () {
                // 这里可以打开行间距调整对话框
              },
            ),
            _buildSettingItem(
              icon: Icons.pageview,
              title: '默认翻页模式',
              subtitle: _getPageTurnModeText(userPreferences.pageTurnMode),
              onTap: () {
                _appProvider.togglePageTurnMode();
              },
            ),

            // 存储设置
            _buildSectionHeader('存储设置'),
            _buildSettingItem(
              icon: Icons.storage,
              title: '缓存大小',
              subtitle: _cacheSize,
              onTap: _clearCache,
            ),
            _buildSettingItem(
              icon: Icons.history,
              title: '最近阅读记录',
              subtitle: '点击清除',
              onTap: _clearRecentBooks,
            ),

            // 关于应用
            _buildSectionHeader('关于应用'),
            _buildSettingItem(
              icon: Icons.info,
              title: '应用版本',
              subtitle: AppConstants.appVersion,
              onTap: null,
            ),
            _buildSettingItem(
              icon: Icons.book,
              title: '应用名称',
              subtitle: '${AppConstants.appName} (${AppConstants.appNameEn})',
              onTap: null,
            ),
            _buildSettingItem(
              icon: Icons.email,
              title: '联系我们',
              subtitle: 'support@mindreader.com',
              onTap: null,
            ),
            _buildSettingItem(
              icon: Icons.description,
              title: '隐私政策',
              subtitle: '查看隐私政策',
              onTap: null,
            ),
            _buildSettingItem(
              icon: Icons.assignment,
              title: '用户协议',
              subtitle: '查看用户协议',
              onTap: null,
            ),

            // 底部空间
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isNightMode ? Colors.grey[400] : Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final userPreferences = _appProvider.userPreferences;
    final isNightMode = userPreferences.nightMode;

    return Container(
      color: isNightMode ? Colors.grey[900] : Colors.white,
      child: ListTile(
        leading: Icon(
          icon,
          color: isNightMode ? Colors.grey[400] : Colors.blue,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: isNightMode ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: isNightMode ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        trailing: trailing ??
            (onTap != null
                ? Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: isNightMode ? Colors.grey[400] : Colors.grey[400],
                  )
                : null),
        onTap: onTap,
      ),
    );
  }
}
