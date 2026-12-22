import 'package:elmohadra/features/home/data/datasources/home_remote_data_source.dart';
import 'package:elmohadra/features/home/data/models/batch_entry_model.dart';
import 'package:elmohadra/features/home/data/models/home_user_model.dart';
import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/domain/entities/home_last_file_entity.dart';
import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@LazySingleton(as: HomeRemoteDataSource)
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final SupabaseClient supabaseClient;

  HomeRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<HomeDataEntity> getHomeData(GetHomeParams params) async {
    // بنجيب اليوزر بتاعنا عشان برضو في حاجات متسيفتشش او متبعتتش من ناحينا واتحطت تلقائي في السيرفر
    final userRows = await supabaseClient
        .from('users')
        .select()
        .eq('id', params.userId);
    if (userRows.isEmpty) {
      throw Exception('home_user_not_found');
    }
    final userJson = Map<String, dynamic>.from(userRows.first);

    String avatarImageUrl = '';
    final avatarKey = userJson['avatar_key'] as String?;
    if (avatarKey != null && avatarKey.isNotEmpty) {
      final chars = await supabaseClient
          .from('characters')
          .select()
          .eq('key', avatarKey);
      if (chars.isNotEmpty) {
        avatarImageUrl = (chars.first['image_url'] ?? '') as String;
      }
    }
    // 2b. اسم الكلية (colleges.name حسب users.college_id).
    String collegeName = '';
    if (userJson['college_id'] != null &&
        (userJson['college_id'] as String).isNotEmpty) {
      final colleges = await supabaseClient
          .from('colleges')
          .select('name')
          .eq('id', userJson['college_id']);
      if (colleges.isNotEmpty) {
        collegeName = (colleges.first['name'] ?? '') as String;
      }
    }

    final user = HomeUserModel.fromJson({
      ...userJson,
      'avatar_image_url': avatarImageUrl,
      'college_name': collegeName,
    });

    // 3. لوحة الترتيب للدفعة (get_batch_leaderboard).
    final batch = await supabaseClient.rpc(
      'get_batch_leaderboard',
      params: {
        'p_college_id': user.collegeId,
        'p_academic_year': user.academicYear,
      },
    );
    final entries = (batch as List<dynamic>)
        .map(
          (e) => BatchEntryModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();

    BatchEntryEntity? ownRank;
    for (final entry in entries) {
      if (entry.id == user.id) {
        ownRank = entry;
        break;
      }
    }
    final topThree = entries.take(3).toList();

    // 4. الملف الأخير (إن كان موجوده في users.last_file_id).
    HomeLastFileEntity? lastFile;
    if (user.lastFileId != null) {
      lastFile = await _getLastFile(user.lastFileId!);
    }

    return HomeDataEntity(
      user: user,
      ownRank: ownRank,
      topThree: topThree,
      lastFile: lastFile,
      // الـ RPC الحالية بترجع كل الدفعة، فـ الطول = إجمالي الدفعة.
      batchTotal: entries.length,
    );
  }

  /// يقرا الملف المحدد ثم يحسب عدد الأسئلة فيه واسم المادة
  /// (عبر questions.subject_id).
  Future<HomeLastFileEntity?> _getLastFile(String fileId) async {
    final files = await supabaseClient.from('files').select().eq('id', fileId);
    if (files.isEmpty) return null;

    final fileQuestions = await supabaseClient
        .from('file_questions')
        .select('question_id')
        .eq('file_id', fileId);
    final questionIds = fileQuestions
        .map((q) => q['question_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();

    String? subjectTitle;
    String? subjectId;
    if (questionIds.isNotEmpty) {
      final questions = await supabaseClient
          .from('questions_public')
          .select('subject_id')
          .inFilter('id', questionIds);
      final subjectIds = questions
          .map((q) => q['subject_id'] as String?)
          .whereType<String>()
          .toSet()
          .toList();
      if (subjectIds.isNotEmpty) {
        final subjects = await supabaseClient
            .from('subjects')
            .select('title')
            .inFilter('id', subjectIds);
        if (subjects.isNotEmpty) {
          subjectTitle = subjects.first['title'] as String;
          subjectId = subjectIds.first;
        }
      }
    }

    return HomeLastFileEntity(
      subjectTitle: subjectTitle ?? '',
      questionCount: questionIds.length,
      subjectId: subjectId ?? '',
    );
  }
}
