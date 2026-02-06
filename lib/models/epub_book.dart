
class EpubBook {
  String id;
  String title;
  String author;
  String coverPath;
  String filePath;
  List<EpubChapter> chapters;
  EpubMetadata metadata;
  DateTime lastRead;
  double readingProgress;
  int currentChapterIndex;
  double currentChapterProgress;
  bool isLoading;
  double loadingProgress;

  EpubBook({
    required this.id,
    required this.title,
    required this.author,
    required this.coverPath,
    required this.filePath,
    required this.chapters,
    required this.metadata,
    DateTime? lastRead,
    this.readingProgress = 0.0,
    this.currentChapterIndex = 0,
    this.currentChapterProgress = 0.0,
    this.isLoading = false,
    this.loadingProgress = 0.0,
  }) : lastRead = lastRead ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'coverPath': coverPath,
      'filePath': filePath,
      'chapters': chapters.map((chapter) => chapter.toMap()).toList(),
      'metadata': metadata.toMap(),
      'lastRead': lastRead.toIso8601String(),
      'readingProgress': readingProgress,
      'currentChapterIndex': currentChapterIndex,
      'currentChapterProgress': currentChapterProgress,
      'isLoading': isLoading,
      'loadingProgress': loadingProgress,
    };
  }

  factory EpubBook.fromMap(Map<String, dynamic> map) {
    return EpubBook(
      id: map['id'],
      title: map['title'],
      author: map['author'],
      coverPath: map['coverPath'],
      filePath: map['filePath'],
      chapters: (map['chapters'] as List).map((e) => EpubChapter.fromMap(e)).toList(),
      metadata: EpubMetadata.fromMap(map['metadata']),
      lastRead: DateTime.parse(map['lastRead']),
      readingProgress: map['readingProgress'],
      currentChapterIndex: map['currentChapterIndex'],
      currentChapterProgress: map['currentChapterProgress'],
      isLoading: map['isLoading'] ?? false,
      loadingProgress: map['loadingProgress'] ?? 0.0,
    );
  }
}

class EpubChapter {
  String id;
  String title;
  String contentPath;
  int startIndex;
  int endIndex;

  EpubChapter({
    required this.id,
    required this.title,
    required this.contentPath,
    this.startIndex = 0,
    this.endIndex = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'contentPath': contentPath,
      'startIndex': startIndex,
      'endIndex': endIndex,
    };
  }

  factory EpubChapter.fromMap(Map<String, dynamic> map) {
    return EpubChapter(
      id: map['id'],
      title: map['title'],
      contentPath: map['contentPath'],
      startIndex: map['startIndex'],
      endIndex: map['endIndex'],
    );
  }
}

class EpubMetadata {
  String title;
  String author;
  String publisher;
  String description;
  String language;
  String identifier;
  String coverId;
  String epubVersion;
  List<String> subjects;
  List<String> creators;
  DateTime publicationDate;

  EpubMetadata({
    required this.title,
    required this.author,
    this.publisher = '',
    this.description = '',
    this.language = '',
    this.identifier = '',
    this.coverId = '',
    this.epubVersion = '2.0',
    this.subjects = const [],
    this.creators = const [],
    DateTime? publicationDate,
  }) : publicationDate = publicationDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'publisher': publisher,
      'description': description,
      'language': language,
      'identifier': identifier,
      'coverId': coverId,
      'epubVersion': epubVersion,
      'subjects': subjects,
      'creators': creators,
      'publicationDate': publicationDate.toIso8601String(),
    };
  }

  factory EpubMetadata.fromMap(Map<String, dynamic> map) {
    return EpubMetadata(
      title: map['title'],
      author: map['author'],
      publisher: map['publisher'],
      description: map['description'],
      language: map['language'],
      identifier: map['identifier'],
      coverId: map['coverId'],
      epubVersion: map['epubVersion'],
      subjects: List<String>.from(map['subjects']),
      creators: List<String>.from(map['creators']),
      publicationDate: DateTime.parse(map['publicationDate']),
    );
  }
}

class Bookmark {
  String id;
  String bookId;
  String chapterId;
  String chapterTitle;
  String content;
  int position;
  DateTime createdAt;
  String note;

  Bookmark({
    required this.id,
    required this.bookId,
    required this.chapterId,
    required this.chapterTitle,
    required this.content,
    required this.position,
    DateTime? createdAt,
    this.note = '',
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'chapterId': chapterId,
      'chapterTitle': chapterTitle,
      'content': content,
      'position': position,
      'createdAt': createdAt.toIso8601String(),
      'note': note,
    };
  }

  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'],
      bookId: map['bookId'],
      chapterId: map['chapterId'],
      chapterTitle: map['chapterTitle'],
      content: map['content'],
      position: map['position'],
      createdAt: DateTime.parse(map['createdAt']),
      note: map['note'],
    );
  }
}

class ReadingProgress {
  String bookId;
  int chapterIndex;
  double chapterProgress;
  double overallProgress;
  DateTime timestamp;

  ReadingProgress({
    required this.bookId,
    required this.chapterIndex,
    required this.chapterProgress,
    required this.overallProgress,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'bookId': bookId,
      'chapterIndex': chapterIndex,
      'chapterProgress': chapterProgress,
      'overallProgress': overallProgress,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ReadingProgress.fromMap(Map<String, dynamic> map) {
    return ReadingProgress(
      bookId: map['bookId'],
      chapterIndex: map['chapterIndex'],
      chapterProgress: map['chapterProgress'],
      overallProgress: map['overallProgress'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

class UserPreferences {
  String theme;
  String font;
  double fontSize;
  double lineHeight;
  double margin;
  bool autoSave;
  bool nightMode;
  String pageTurnMode;

  UserPreferences({
    this.theme = 'light',
    this.font = 'Noto Sans SC',
    this.fontSize = 16.0,
    this.lineHeight = 1.5,
    this.margin = 20.0,
    this.autoSave = true,
    this.nightMode = false,
    this.pageTurnMode = 'vertical',
  });

  Map<String, dynamic> toMap() {
    return {
      'theme': theme,
      'font': font,
      'fontSize': fontSize,
      'lineHeight': lineHeight,
      'margin': margin,
      'autoSave': autoSave,
      'nightMode': nightMode,
      'pageTurnMode': pageTurnMode,
    };
  }

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      theme: map['theme'],
      font: map['font'],
      fontSize: map['fontSize'],
      lineHeight: map['lineHeight'],
      margin: map['margin'],
      autoSave: map['autoSave'],
      nightMode: map['nightMode'],
      pageTurnMode: map['pageTurnMode'],
    );
  }
}
