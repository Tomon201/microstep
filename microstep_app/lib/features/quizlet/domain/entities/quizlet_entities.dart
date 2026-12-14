import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/config/app_config.dart';

/// 3-color word mastery status (Plan v9):
/// - `newTerm` ('new') -> Gray (Новые)
/// - `learning` ('learning') -> Amber (В процессе)
/// - `mastered` ('mastered') -> Green (Выучено)
enum TermMasteryStatus {
  newTerm('new'),
  learning('learning'),
  mastered('mastered');

  const TermMasteryStatus(this.apiValue);
  final String apiValue;

  static TermMasteryStatus fromApi(String? raw) {
    return TermMasteryStatus.values.firstWhere(
      (s) => s.apiValue == raw,
      orElse: () => TermMasteryStatus.newTerm,
    );
  }
}

enum QuizletStudyMode {
  flashcards('flashcards'),
  learn('learn'),
  match('match'),
  test('test');

  const QuizletStudyMode(this.apiValue);
  final String apiValue;
}

class ModuleMasteryBreakdownEntity extends Equatable {
  const ModuleMasteryBreakdownEntity({
    this.newCount = 0,
    this.learningCount = 0,
    this.masteredCount = 0,
    this.masteredPercent = 0.0,
  });

  final int newCount;
  final int learningCount;
  final int masteredCount;
  final double masteredPercent;

  int get totalCount => newCount + learningCount + masteredCount;

  double get newRatio => totalCount == 0 ? 0.0 : newCount / totalCount;
  double get learningRatio =>
      totalCount == 0 ? 0.0 : learningCount / totalCount;
  double get masteredRatio =>
      totalCount == 0 ? 0.0 : masteredCount / totalCount;

  factory ModuleMasteryBreakdownEntity.fromTerms(
    List<FlashcardTermEntity> terms,
  ) {
    var n = 0;
    var l = 0;
    var m = 0;
    for (final t in terms) {
      switch (t.masteryStatus) {
        case TermMasteryStatus.newTerm:
          n++;
        case TermMasteryStatus.learning:
          l++;
        case TermMasteryStatus.mastered:
          m++;
      }
    }
    final total = terms.length;
    return ModuleMasteryBreakdownEntity(
      newCount: n,
      learningCount: l,
      masteredCount: m,
      masteredPercent: total == 0 ? 0.0 : (m / total) * 100.0,
    );
  }

  @override
  List<Object?> get props => [
        newCount,
        learningCount,
        masteredCount,
        masteredPercent,
      ];
}

class FlashcardTermEntity extends Equatable {
  const FlashcardTermEntity({
    required this.id,
    required this.moduleId,
    required this.term,
    required this.definition,
    this.imageUrl,
    required this.orderIndex,
    this.isFavorite = false,
    this.masteryStatus = TermMasteryStatus.newTerm,
    required this.createdAt,
  });

  final String id;
  final String moduleId;
  final String term;
  final String definition;
  final String? imageUrl;
  final int orderIndex;
  final bool isFavorite;
  final TermMasteryStatus masteryStatus;
  final DateTime createdAt;

  FlashcardTermEntity copyWith({
    String? term,
    String? definition,
    String? imageUrl,
    bool? isFavorite,
    TermMasteryStatus? masteryStatus,
  }) {
    return FlashcardTermEntity(
      id: id,
      moduleId: moduleId,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      imageUrl: imageUrl ?? this.imageUrl,
      orderIndex: orderIndex,
      isFavorite: isFavorite ?? this.isFavorite,
      masteryStatus: masteryStatus ?? this.masteryStatus,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        moduleId,
        term,
        definition,
        imageUrl,
        orderIndex,
        isFavorite,
        masteryStatus,
        createdAt,
      ];
}

class TermDraftInput extends Equatable {
  const TermDraftInput({
    required this.term,
    required this.definition,
    this.imageUrl,
    this.clearImage = false,
  });

  final String term;
  final String definition;
  final String? imageUrl;
  final bool clearImage;

  @override
  List<Object?> get props => [term, definition, imageUrl, clearImage];
}

class ModuleSummaryEntity extends Equatable {
  const ModuleSummaryEntity({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    this.folderId,
    required this.title,
    required this.description,
    required this.isPublic,
    required this.termsCount,
    this.favoritesCount = 0,
    this.mastery = const ModuleMasteryBreakdownEntity(),
    required this.createdAt,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String? folderId;
  final String title;
  final String description;
  final bool isPublic;
  final int termsCount;
  final int favoritesCount;
  final ModuleMasteryBreakdownEntity mastery;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        ownerId,
        ownerName,
        folderId,
        title,
        description,
        isPublic,
        termsCount,
        favoritesCount,
        mastery,
        createdAt,
      ];
}

class ModuleDetailEntity extends ModuleSummaryEntity {
  const ModuleDetailEntity({
    required super.id,
    required super.ownerId,
    required super.ownerName,
    super.folderId,
    required super.title,
    required super.description,
    required super.isPublic,
    required super.termsCount,
    super.favoritesCount,
    super.mastery,
    required super.createdAt,
    this.terms = const [],
    this.isFromOfflineCache = false,
  });

  final List<FlashcardTermEntity> terms;
  final bool isFromOfflineCache;

  ModuleDetailEntity copyWithTerms(List<FlashcardTermEntity> updatedTerms) {
    final favs = updatedTerms.where((t) => t.isFavorite).length;
    return ModuleDetailEntity(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      folderId: folderId,
      title: title,
      description: description,
      isPublic: isPublic,
      termsCount: updatedTerms.length,
      favoritesCount: favs,
      mastery: ModuleMasteryBreakdownEntity.fromTerms(updatedTerms),
      createdAt: createdAt,
      terms: updatedTerms,
      isFromOfflineCache: isFromOfflineCache,
    );
  }

  ModuleDetailEntity copyWithMetadata({
    String? title,
    String? description,
    String? folderId,
    bool clearFolderId = false,
    bool? isPublic,
  }) {
    return ModuleDetailEntity(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      folderId: clearFolderId ? null : (folderId ?? this.folderId),
      title: title ?? this.title,
      description: description ?? this.description,
      isPublic: isPublic ?? this.isPublic,
      termsCount: termsCount,
      favoritesCount: favoritesCount,
      mastery: mastery,
      createdAt: createdAt,
      terms: terms,
      isFromOfflineCache: isFromOfflineCache,
    );
  }

  @override
  List<Object?> get props => [...super.props, terms, isFromOfflineCache];
}

class FolderEntity extends Equatable {
  const FolderEntity({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.description,
    this.colorHex = '#0D9488',
    this.iconName = 'folder',
    required this.isPublic,
    this.isSaved = false,
    this.modulesCount = 0,
    this.termsCount = 0,
    required this.createdAt,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final String description;
  final String colorHex;
  final String iconName;
  final bool isPublic;
  final bool isSaved;
  final int modulesCount;
  final int termsCount;
  final DateTime createdAt;

  FolderEntity copyWith({
    String? title,
    String? description,
    String? colorHex,
    String? iconName,
    bool? isPublic,
    bool? isSaved,
    int? modulesCount,
    int? termsCount,
  }) {
    return FolderEntity(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      title: title ?? this.title,
      description: description ?? this.description,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      isPublic: isPublic ?? this.isPublic,
      isSaved: isSaved ?? this.isSaved,
      modulesCount: modulesCount ?? this.modulesCount,
      termsCount: termsCount ?? this.termsCount,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ownerId,
        ownerName,
        title,
        description,
        colorHex,
        iconName,
        isPublic,
        isSaved,
        modulesCount,
        termsCount,
        createdAt,
      ];
}

class FolderDetailEntity extends FolderEntity {
  const FolderDetailEntity({
    required super.id,
    required super.ownerId,
    required super.ownerName,
    required super.title,
    required super.description,
    super.colorHex,
    super.iconName,
    required super.isPublic,
    super.isSaved,
    super.modulesCount,
    super.termsCount,
    required super.createdAt,
    this.modules = const [],
  });

  final List<ModuleSummaryEntity> modules;

  @override
  List<Object?> get props => [...super.props, modules];
}

class ParsedCardPreviewEntity extends Equatable {
  const ParsedCardPreviewEntity({
    required this.term,
    required this.definition,
  });

  final String term;
  final String definition;

  @override
  List<Object?> get props => [term, definition];
}

class SmartImportPreviewEntity extends Equatable {
  const SmartImportPreviewEntity({
    required this.parsedCount,
    this.skippedLines = const [],
    this.cards = const [],
  });

  final int parsedCount;
  final List<String> skippedLines;
  final List<ParsedCardPreviewEntity> cards;

  static final RegExp _prefixRe = RegExp(r'^\s*(?:\d+[\.\)]\s+|[-•*▪▫]\s+)');
  static final RegExp _whitespaceRe = RegExp(r'[ \t]+');
  static const Set<String> _standardDelims = {'—', '–', '-', '|', '\t'};

  static String _cleanLine(String raw) {
    final stripped = raw.trim().replaceFirst(_prefixRe, '');
    return stripped.replaceAll(_whitespaceRe, ' ').trim();
  }

  /// Pure Dart instant local parser matching FastAPI's `parse_smart_import_text`
  /// so live preview works with zero network latency as the user types!
  factory SmartImportPreviewEntity.parseLocally({
    required String rawText,
    String termDelimiter = AppConfig.defaultTermDelimiter,
    String cardDelimiter = AppConfig.defaultCardDelimiter,
    bool smartCleanup = false,
  }) {
    final effTermDelim = termDelimiter.isEmpty
        ? AppConfig.defaultTermDelimiter
        : (termDelimiter == r'\t' ? '\t' : termDelimiter);
    final effCardDelim =
        (cardDelimiter.isEmpty || cardDelimiter == r'\n') ? '\n' : cardDelimiter;

    final normalized = rawText.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rawLines = normalized.split(effCardDelim);

    final cards = <ParsedCardPreviewEntity>[];
    final skipped = <String>[];

    for (final rawLine in rawLines) {
      final line = smartCleanup ? _cleanLine(rawLine) : rawLine.trim();
      if (line.isEmpty) continue;

      var usedDelim = effTermDelim;
      var splitIdx = line.indexOf(effTermDelim);

      if (splitIdx <= 0 &&
          smartCleanup &&
          _standardDelims.contains(effTermDelim)) {
        for (final candidate in const [
          ' — ',
          ' – ',
          ' - ',
          '—',
          '–',
          '|',
          '\t',
          ' -',
          '- ',
        ]) {
          final idx = line.indexOf(candidate);
          if (idx > 0) {
            usedDelim = candidate;
            splitIdx = idx;
            break;
          }
        }
      }

      if (splitIdx <= 0) {
        skipped.add(line);
        continue;
      }
      final term = line.substring(0, splitIdx).trim();
      final definition = line.substring(splitIdx + usedDelim.length).trim();
      if (term.isEmpty || definition.isEmpty) {
        skipped.add(line);
        continue;
      }
      cards.add(ParsedCardPreviewEntity(term: term, definition: definition));
    }

    return SmartImportPreviewEntity(
      parsedCount: cards.length,
      skippedLines: skipped,
      cards: cards,
    );
  }

  @override
  List<Object?> get props => [parsedCount, skippedLines, cards];
}

final class SmartImportFileParams extends Equatable {
  const SmartImportFileParams({
    required this.fileBytes,
    required this.fileName,
    this.termDelimiter = AppConfig.defaultTermDelimiter,
    this.cardDelimiter = AppConfig.defaultCardDelimiter,
    this.replaceExisting = false,
    this.smartCleanup = true,
  });

  final Uint8List fileBytes;
  final String fileName;
  final String termDelimiter;
  final String cardDelimiter;
  final bool replaceExisting;
  final bool smartCleanup;

  @override
  List<Object?> get props => [
        fileBytes,
        fileName,
        termDelimiter,
        cardDelimiter,
        replaceExisting,
        smartCleanup,
      ];
}

final class QuizletSessionSubmitParams extends Equatable {
  const QuizletSessionSubmitParams({
    required this.moduleId,
    required this.mode,
    this.onlyFavorites = false,
    required this.totalCards,
    required this.learnedCount,
    this.mistakesCount = 0,
    this.masteredTermIds = const [],
    this.learningTermIds = const [],
    this.hardTermIds = const [],
    required this.durationSeconds,
  });

  final String moduleId;
  final QuizletStudyMode mode;
  final bool onlyFavorites;
  final int totalCards;
  final int learnedCount;
  final int mistakesCount;
  final List<String> masteredTermIds;
  final List<String> learningTermIds;
  final List<String> hardTermIds;
  final int durationSeconds;

  @override
  List<Object?> get props => [
        moduleId,
        mode,
        onlyFavorites,
        totalCards,
        learnedCount,
        mistakesCount,
        masteredTermIds,
        learningTermIds,
        hardTermIds,
        durationSeconds,
      ];
}

class QuizletSessionResultEntity extends Equatable {
  const QuizletSessionResultEntity({
    required this.sessionId,
    required this.learnedCount,
    required this.mistakesCount,
    this.hardTerms = const [],
    required this.mastery,
    required this.xpAwarded,
    required this.newXpTotal,
    required this.level,
    required this.leveledUp,
    required this.streakBonusAwarded,
    required this.currentStreak,
    required this.coinsBalance,
    this.queuedOffline = false,
  });

  final String sessionId;
  final int learnedCount;
  final int mistakesCount;
  final List<FlashcardTermEntity> hardTerms;
  final ModuleMasteryBreakdownEntity mastery;
  final int xpAwarded;
  final int newXpTotal;
  final int level;
  final bool leveledUp;
  final int streakBonusAwarded;
  final int currentStreak;
  final int coinsBalance;
  final bool queuedOffline;

  @override
  List<Object?> get props => [
        sessionId,
        learnedCount,
        mistakesCount,
        hardTerms,
        mastery,
        xpAwarded,
        newXpTotal,
        level,
        leveledUp,
        streakBonusAwarded,
        currentStreak,
        coinsBalance,
        queuedOffline,
      ];
}
