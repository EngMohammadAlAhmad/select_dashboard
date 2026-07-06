import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class AddSectionUseCase {
  final TablesRepository tablesRepository;

  AddSectionUseCase({required this.tablesRepository});

  Future<Either<Failure, dynamic>> call({required SectionEntity section}) {
    return tablesRepository.addSection(section: section);
  }
}
