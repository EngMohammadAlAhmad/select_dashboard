import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class DeleteTaxRuleUseCase {
  final TaxesRepository taxesRepository;

  DeleteTaxRuleUseCase({required this.taxesRepository});

  Future<Either<Failure, dynamic>> call({required int id}) {
    return taxesRepository.deleteTaxRule(id: id);
  }

}