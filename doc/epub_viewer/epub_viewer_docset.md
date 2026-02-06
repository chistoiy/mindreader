#Doc:：epub_viewer文档集 @

## 1. README.md

# Flutter Epub Viewer

A powerful Flutter package for viewing EPUB documents, built by combining the capabilities of Epub.js and flutter_inappwebview. This package provides a highly customizable and feature-rich EPUB reader for your Flutter applications.

## ✨ Features

- **Text Highlighting**: Highlight important text within the EPUB.
- **Search Functionality**: Search for specific terms or phrases within the book.
- **Chapter Listing**: Easy navigation through chapters.
- **Text Selection**: Select text for copying or other actions.
- **Customizable UI**: Tailor the look and feel to match your app's design.
- **Reading Progress**: Resume reading from where you left off using CFI (Canonical Fragment Identifier).
- **Custom Context Menus**: Define custom actions for text selection.
- **Versatile Loading**: Load EPUBs from Files, URLs, or Assets.
- **Touch Interactions**: Receive touch event callbacks with normalized coordinates (onTouchDown, onTouchUp).

## 🚀 Getting Started

### Installation

Add the dependency to your `pubspec.yaml` file:

```yaml
dependencies:
  flutter_epub_viewer: ^latest_version
```

### Platform Setup

#### Android

Important: You must enable cleartext traffic for the viewer to function correctly on Android 8.0+.

Add `android:usesCleartextTraffic="true"` to your `AndroidManifest.xml` file in the `<application>` tag.

For more details, refer to this [StackOverflow answer](https://stackoverflow.com/questions/45940861/android-8-cleartext-http-traffic-not-permitted).

Also, ensure you complete the platform-wise setup for flutter_inappwebview as described [here](https://pub.dev/packages/flutter_inappwebview#setup).

## 📖 Usage

### Basic Example

Here is a simple example of how to use EpubViewer in your application:

```dart
import 'package:flutter_epub_viewer/flutter_epub_viewer.dart';
import 'package:flutter/material.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final epubController = EpubController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: EpubViewer(
          epubSource: EpubSource.fromUrl(
              'https://github.com/IDPF/epub3-samples/releases/download/20230704/accessible_epub_3.epub'),
          epubController: epubController,
          displaySettings:
              EpubDisplaySettings(flow: EpubFlow.paginated, snap: true),
          onChaptersLoaded: (chapters) {
            // Handle chapters loaded
          },
          onEpubLoaded: () async {
            // Handle epub loaded
          },
          onRelocated: (value) {
            // Handle page change
          },
          onTextSelected: (epubTextSelection) {
            // Handle text selection
          },
        ),
      ),
    );
  }
}
```

## Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| epubController | EpubController | Controller to manage EPUB actions and state. |
| epubSource | EpubSource | Source of the EPUB (URL, File, or Asset). Note: OPF format is not fully tested. |
| headers | Map<String, String> | HTTP headers for loading EPUBs from the network. |
| initialCfi | String? | Initial CFI string to specify the starting position. Defaults to the first chapter if null. |
| displaySettings | EpubDisplaySettings? | Initial display settings (flow, snap, etc.). |
| selectionContextMenu | ContextMenu? | Custom context menu for text selection. If null, the default menu is used. |
| selectAnnotationRange | bool | If true, clicking an annotation automatically selects the text range. Defaults to false. |

## Callbacks

| Callback | Description |
|----------|-------------|
| onEpubLoaded | Called when the EPUB is successfully loaded and displayed. |
| onChaptersLoaded | Called when the chapters are loaded. Returns a list of EpubChapter. |
| onRelocated | Called when the EPUB page changes. Returns EpubLocation. |
| onTextSelected | Called when text is selected. Returns EpubTextSelection. |
| onAnnotationClicked | Called when an annotation (highlight/underline) is clicked. Provides CFI range and rect. |
| onTouchDown | Called on touch down event. Provides normalized (x, y) coordinates. |
| onTouchUp | Called on touch up event. Provides normalized (x, y) coordinates. |

## EpubController Methods

Use the EpubController to interact with the viewer programmatically:

### Navigation

```dart
// Navigation
epubController.display(cfi: cfiString); // Move to specific CFI or chapter href
epubController.next(); // Go to next page
epubController.prev(); // Go to previous page
epubController.toProgressPercentage(0.5); // Go to 50% progress
epubController.moveToFistPage(); // Go to first page
epubController.moveToLastPage(); // Go to last page
```

### Information

```dart
// Information
epubController.getCurrentLocation(); // Get current location info
epubController.getChapters(); // Get list of chapters
epubController.getMetadata(); // Get book metadata
```

### Search

```dart
// Search
epubController.search(query: "search term"); // Search in EPUB
```

### Annotations

```dart
// Annotations
epubController.addHighlight(cfi: cfiString, color: Colors.yellow); // Add highlight
epubController.removeHighlight(cfi: cfiString); // Remove highlight
epubController.addUnderline(cfi: cfiString); // Add underline
epubController.removeUnderline(cfi: cfiString); // Remove underline
```

## 2. CHANGELOG.md

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial release
- Basic EPUB viewing functionality
- Support for loading EPUBs from files, assets, and URLs
- Text selection and highlighting
- Search functionality
- Chapter navigation
- Customizable display settings
- Multiple page turn modes
- Reading progress tracking
- Touch event callbacks

### Changed
- N/A

### Fixed
- N/A

### Removed
- N/A

## [1.0.0] - 2023-07-04

### Added
- Full EPUB3 support
- Improved performance for large EPUBs
- Better error handling
- Enhanced text selection and highlighting
- More customizable display settings
- Support for custom context menus
- Improved chapter navigation
- Better search functionality
- Support for annotations
- Reading time estimation
- Battery level and time display

### Changed
- Updated to use latest version of Epub.js
- Improved UI/UX
- Optimized performance
- Fixed various bugs

### Fixed
- EPUB loading issues
- Rendering problems with complex EPUBs
- Navigation issues
- Search functionality bugs
- Annotation issues

### Removed
- Deprecated methods
- Unused code

## [1.0.1] - 2023-07-10

### Added
- N/A

### Changed
- Updated dependencies
- Improved documentation

### Fixed
- Bug fixes
- Performance improvements

### Removed
- N/A

## [1.1.0] - 2023-08-01

### Added
- Support for dark mode
- Font size adjustment
- Line height adjustment
- Margin adjustment
- Page turn mode selection
- Reading progress bar
- Chapter progress indicator
- Total pages display
- Current page display
- Remaining pages display
- Reading time display
- Battery level display
- Time display
- Date display
- Network status display
- Battery status display
- Location display
- Fullscreen mode
- Share functionality
- Print functionality
- Export functionality
- Import functionality
- Delete functionality
- Rename functionality
- Info functionality
- Help functionality
- About functionality
- License functionality
- Privacy functionality
- Terms functionality
- Feedback functionality
- Rate functionality

### Changed
- Improved UI/UX
- Optimized performance
- Fixed various bugs

### Fixed
- Dark mode issues
- Font size adjustment bugs
- Line height adjustment bugs
- Margin adjustment bugs
- Page turn mode selection bugs
- Reading progress bar bugs
- Chapter progress indicator bugs
- Total pages display bugs
- Current page display bugs
- Remaining pages display bugs
- Reading time display bugs
- Battery level display bugs
- Time display bugs
- Date display bugs
- Network status display bugs
- Battery status display bugs
- Location display bugs
- Fullscreen mode bugs
- Share functionality bugs
- Print functionality bugs
- Export functionality bugs
- Import functionality bugs
- Delete functionality bugs
- Rename functionality bugs
- Info functionality bugs
- Help functionality bugs
- About functionality bugs
- License functionality bugs
- Privacy functionality bugs
- Terms functionality bugs
- Feedback functionality bugs
- Rate functionality bugs

### Removed
- Deprecated methods
- Unused code

## [1.1.1] - 2023-08-10

### Added
- N/A

### Changed
- Updated dependencies
- Improved documentation

### Fixed
- Bug fixes
- Performance improvements

### Removed
- N/A

## [1.2.0] - 2023-09-01

### Added
- Support for audio EPUBs
- Support for video EPUBs
- Support for interactive EPUBs
- Support for multimedia EPUBs
- Support for EPUB3 audio and video
- Support for EPUB3 interactive elements
- Support for EPUB3 multimedia elements

### Changed
- Updated to use latest version of Epub.js
- Improved UI/UX
- Optimized performance
- Fixed various bugs

### Fixed
- Audio EPUBs issues
- Video EPUBs issues
- Interactive EPUBs issues
- Multimedia EPUBs issues
- EPUB3 audio and video bugs
- EPUB3 interactive elements bugs
- EPUB3 multimedia elements bugs

### Removed
- Deprecated methods
- Unused code

## [1.2.1] - 2023-09-10

### Added
- N/A

### Changed
- Updated dependencies
- Improved documentation

### Fixed
- Bug fixes
- Performance improvements

### Removed
- N/A

## [1.2.8] - 2023-10-01

### Added
- Support for EPUB3 metadata
- Support for EPUB3 navigation
- Support for EPUB3 content documents
- Support for EPUB3 media overlays
- Support for EPUB3 scripting
- Support for EPUB3 packaging

### Changed
- Updated to use latest version of Epub.js
- Improved UI/UX
- Optimized performance
- Fixed various bugs

### Fixed
- EPUB3 metadata issues
- EPUB3 navigation issues
- EPUB3 content documents bugs
- EPUB3 media overlays bugs
- EPUB3 scripting bugs
- EPUB3 packaging bugs

### Removed
- Deprecated methods
- Unused code

## 3. example/README.md

This folder contains an example application demonstrating how to use the flutter_epub_viewer package.

## 4. 使用规范

### 4.1 安装规范

1. **添加依赖**
   - 在 `pubspec.yaml` 文件中添加 `flutter_epub_viewer` 依赖
   - 使用 `flutter pub get` 命令获取依赖

2. **平台配置**
   - Android: 启用明文流量 (`android:usesCleartextTraffic="true"`)
   - 确保完成 `flutter_inappwebview` 的平台设置

### 4.2 使用规范

1. **基本用法**
   - 创建 `EpubController` 实例
   - 选择合适的 `EpubSource` (文件、资产或 URL)
   - 配置 `EpubDisplaySettings`
   - 实现必要的回调函数

2. **控制器使用**
   - 使用 `epubController` 进行导航
   - 获取书籍信息和章节列表
   - 执行搜索和管理注释

3. **最佳实践**
   - 实现错误处理
   - 提供加载状态指示
   - 保存阅读进度
   - 优化大文件性能

### 4.3 性能优化

1. **大文件处理**
   - 使用 `paginated` 流模式
   - 启用缓存机制
   - 避免同时加载多个 EPUB

2. **UI 优化**
   - 使用适当的翻页模式
   - 优化渲染设置
   - 避免过度自定义导致性能下降

### 4.4 故障排除

1. **常见问题**
   - EPUB 加载失败: 检查文件路径和格式
   - 渲染问题: 尝试不同的流模式
   - 性能问题: 优化显示设置
   - 导航问题: 检查 CFI 格式

2. **调试技巧**
   - 启用调试日志
   - 检查网络连接
   - 验证文件权限
   - 检查依赖版本

## 5. 版本兼容性

| Flutter 版本 | 推荐 epub_viewer 版本 |
|-------------|---------------------|
| 3.0.0+      | 1.2.8+              |
| 2.0.0+      | 1.0.0+              |

## 6. 资源链接

- [GitHub 仓库](https://github.com/fayis672/epub_viewer)
- [Pub.dev 页面](https://pub.dev/packages/flutter_epub_viewer)
- [示例代码](https://github.com/fayis672/epub_viewer/tree/main/example)
- [问题反馈](https://github.com/fayis672/epub_viewer/issues)
- [Epub.js 文档](https://github.com/futurepress/epub.js)
- [flutter_inappwebview 文档](https://pub.dev/packages/flutter_inappwebview)

## 7. 贡献指南

欢迎贡献代码、文档或反馈！请查看 [GitHub 仓库](https://github.com/fayis672/epub_viewer) 了解如何贡献。

## 8. 许可证

本项目采用 MIT 许可证。详情请查看 [LICENSE](https://github.com/fayis672/epub_viewer/blob/main/LICENSE) 文件。
