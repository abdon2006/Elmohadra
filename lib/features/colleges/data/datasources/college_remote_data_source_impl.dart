import 'package:elmohadra/features/colleges/data/datasources/college_remote_data_source.dart';
import 'package:elmohadra/features/colleges/data/models/college_model.dart';
import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@LazySingleton(as: CollegeRemoteDataSource)
class CollegeRemoteDataSourceImpl implements CollegeRemoteDataSource {
  final SupabaseClient supabaseClient;

  CollegeRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<CollegeEntity>> getActiveColleges() async {
    final res = await supabaseClient
        .from('colleges')
        .select()
        .eq('is_active', true)
        .order('name');
    return res.map((c) => CollegeModel.fromJson(c)).toList();
  }
}