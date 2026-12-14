import '../../domain/entities/quizlet_entities.dart';

class ModuleMasteryBreakdownModel extends ModuleMasteryBreakdownEntity {
  const ModuleMasteryBreakdownModel({
    super.newCount,
    super.learningCount,
    super.masteredCount,
    super.masteredPercent,
  });

  factory ModuleMasteryBreakdownModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ModuleMasteryBreakdownModel();
    return ModuleMasteryBreakdownModel(
      newCount: (json['new_count'] as num?)?.toInt() ?? 0,
      learningCount: (json['learning_count'] as num?)?.toInt() ?? 0,
      masteredCount: (json['mastered_count'] as num?)?.toInt() ?? 0,
      masteredPercent: (json['mastered_percent'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static Map<String, dynamic> entityToJson(
    ModuleMasteryBreakdownEntity entity,
  ) =>
      {
        'new_count': entity.newCount,
        'learning_count': entity.learningCount,
        'mastered_count': entity.masteredCount,
        'mastered_percent': entity.masteredPercent,
      };
}

class FlashcardTermModel extends FlashcardTermEntity {
  const FlashcardTermModel({
    required super.id,
    required super.moduleId,
    required super.term,
    required super.definition,
    super.imageUrl,
    required super.orderIndex,
    super.isFavorite,
    super.masteryStatus,
    required super.createdAt,
  });

  factory FlashcardTermModel.fromJson(Map<String, dynamic> json) {
    return FlashcardTermModel(
      id: json['id'] as String,
      moduleId: (json['module_id'] as String?) ?? '',
      term: (json['term'] as String?) ?? '',
      definition: (json['definition'] as String?) ?? '',
      imageUrl: json['image_url'] as String?,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 1,
      isFavorite: (json['is_favorite'] as bool?) ?? false,
      masteryStatus: TermMasteryStatus.fromApi(
        json['mastery_status'] as String?,
      ),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  static Map<String, dynamic> entityToJson(FlashcardTermEntity entity) => {
        'id': entity.id,
        'module_id': entity.moduleId,
        'term': entity.term,
        'definition': entity.definition,
        'image_url': entity.imageUrl,
        'order_index': entity.orderIndex,
        'is_favorite': entity.isFavorite,
        'mastery_status': entity.masteryStatus.apiValue,
        'created_at': entity.createdAt.toIso8601String(),
      };

  static Map<String, dynamic> draftToJson(TermDraftInput draft) => {
        'term': draft.term.trim(),
        'definition': draft.definition.trim(),
        if (draft.clearImage)
          'image_url': null
        else if (draft.imageUrl != null)
          'image_url': draft.imageUrl,
      };
}

class ModuleSummaryModel extends ModuleSummaryEntity {
  const ModuleSummaryModel({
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
  });

  factory ModuleSummaryModel.fromJson(Map<String, dynamic> json) {
    final masteryRaw = json['mastery'];
    return ModuleSummaryModel(
      id: json['id'] as String,
      ownerId: (json['owner_id'] as String?) ?? '',
      ownerName: (json['owner_name'] as String?) ?? 'Пользователь',
      folderId: json['folder_id'] as String?,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      isPublic: (json['is_public'] as bool?) ?? true,
      termsCount: (json['terms_count'] as num?)?.toInt() ?? 0,
      favoritesCount: (json['favorites_count'] as num?)?.toInt() ?? 0,
      mastery: ModuleMasteryBreakdownModel.fromJson(
        masteryRaw is Map ? Map<String, dynamic>.from(masteryRaw) : null,
      ),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

class ModuleDetailModel extends ModuleDetailEntity {
  const ModuleDetailModel({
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
    super.terms,
    super.isFromOfflineCache,
  });

  factory ModuleDetailModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromOfflineCache = false,
  }) {
    final summary = ModuleSummaryModel.fromJson(json);
    final terms = (json['terms'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((t) => FlashcardTermModel.fromJson(Map<String, dynamic>.from(t)))
        .toList();

    return ModuleDetailModel(
      id: summary.id,
      ownerId: summary.ownerId,
      ownerName: summary.ownerName,
      folderId: summary.folderId,
      title: summary.title,
      description: summary.description,
      isPublic: summary.isPublic,
      termsCount: summary.termsCount,
      favoritesCount: summary.favoritesCount,
      mastery: summary.mastery,
      createdAt: summary.createdAt,
      terms: terms,
      isFromOfflineCache: isFromOfflineCache,
    );
  }

  static Map<String, dynamic> entityToJson(ModuleDetailEntity entity) => {
        'id': entity.id,
        'owner_id': entity.ownerId,
        'owner_name': entity.ownerName,
        'folder_id': entity.folderId,
        'title': entity.title,
        'description': entity.description,
        'is_public': entity.isPublic,
        'terms_count': entity.termsCount,
        'favorites_count': entity.favoritesCount,
        'mastery': ModuleMasteryBreakdownModel.entityToJson(entity.mastery),
        'created_at': entity.createdAt.toIso8601String(),
        'terms': entity.terms.map(FlashcardTermModel.entityToJson).toList(),
      };
}

class FolderModel extends FolderEntity {
  const FolderModel({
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
  });

  factory FolderModel.fromJson(Map<String, dynamic> json) {
    return FolderModel(
      id: json['id'] as String,
      ownerId: (json['owner_id'] as String?) ?? '',
      ownerName: (json['owner_name'] as String?) ?? 'Пользователь',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      colorHex: (json['color_hex'] as String?) ?? '#0D9488',
      iconName: (json['icon_name'] as String?) ?? 'folder',
      isPublic: (json['is_public'] as bool?) ?? true,
      isSaved: (json['is_saved'] as bool?) ?? false,
      modulesCount: (json['modules_count'] as num?)?.toInt() ?? 0,
      termsCount: (json['terms_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'owner_id': ownerId,
        'owner_name': ownerName,
        'title': title,
        'description': description,
        'color_hex': colorHex,
        'icon_name': iconName,
        'is_public': isPublic,
        'is_saved': isSaved,
        'modules_count': modulesCount,
        'terms_count': termsCount,
        'created_at': createdAt.toIso8601String(),
      };
}

class FolderDetailModel extends FolderDetailEntity {
  const FolderDetailModel({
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
    super.modules,
  });

  factory FolderDetailModel.fromJson(Map<String, dynamic> json) {
    final base = FolderModel.fromJson(json);
    final modules = (json['modules'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => ModuleSummaryModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    return FolderDetailModel(
      id: base.id,
      ownerId: base.ownerId,
      ownerName: base.ownerName,
      title: base.title,
      description: base.description,
      colorHex: base.colorHex,
      iconName: base.iconName,
      isPublic: base.isPublic,
      isSaved: base.isSaved,
      modulesCount: base.modulesCount,
      termsCount: base.termsCount,
      createdAt: base.createdAt,
      modules: modules,
    );
  }
}

class SmartImportPreviewModel extends SmartImportPreviewEntity {
  const SmartImportPreviewModel({
    required super.parsedCount,
    super.skippedLines,
    super.cards,
  });

  factory SmartImportPreviewModel.fromJson(Map<String, dynamic> json) {
    return SmartImportPreviewModel(
      parsedCount: (json['parsed_count'] as num?)?.toInt() ?? 0,
      skippedLines: (json['skipped_lines'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      cards: (json['cards'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((c) {
            final map = Map<String, dynamic>.from(c);
            return ParsedCardPreviewEntity(
              term: (map['term'] as String?) ?? '',
              definition: (map['definition'] as String?) ?? '',
            );
          })
          .toList(),
    );
  }
}

class QuizletSessionResultModel extends QuizletSessionResultEntity {
  const QuizletSessionResultModel({
    required super.sessionId,
    required super.learnedCount,
    required super.mistakesCount,
    super.hardTerms,
    required super.mastery,
    required super.xpAwarded,
    required super.newXpTotal,
    required super.level,
    required super.leveledUp,
    required super.streakBonusAwarded,
    required super.currentStreak,
    required super.coinsBalance,
    super.queuedOffline,
  });

  factory QuizletSessionResultModel.fromJson(Map<String, dynamic> json) {
    final masteryMap = json['mastery'];
    return QuizletSessionResultModel(
      sessionId: (json['session_id'] as String?) ?? '',
      learnedCount: (json['learned_count'] as num?)?.toInt() ?? 0,
      mistakesCount: (json['mistakes_count'] as num?)?.toInt() ?? 0,
      hardTerms: (json['hard_terms'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((t) => FlashcardTermModel.fromJson(Map<String, dynamic>.from(t)))
          .toList(),
      mastery: ModuleMasteryBreakdownModel.fromJson(
        masteryMap is Map ? Map<String, dynamic>.from(masteryMap) : null,
      ),
      xpAwarded: (json['xp_awarded'] as num?)?.toInt() ?? 0,
      newXpTotal: (json['new_xp_total'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      leveledUp: (json['leveled_up'] as bool?) ?? false,
      streakBonusAwarded: (json['streak_bonus_awarded'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      coinsBalance: (json['coins_balance'] as num?)?.toInt() ?? 0,
    );
  }
}
