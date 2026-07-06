import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/tables/add_reservation_params.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';
import 'package:select_dashboard/features/tables/domain/usecases/delete_table_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/get_sections_by_restaurant_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/get_tables_by_restaurant_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/toggle_table_status_use_case.dart';

void main() {
  group('GetTablesByRestaurantUseCase', () {
    test('returns table results when repository succeeds', () async {
      final table = const TableEntity(
        id: 1,
        restaurantId: 5,
        tableNumber: 'T1',
        seats: 4,
        status: 1,
        sectionId: 2,
        isActive: true,
      );
      final resultEntity = TablesResultEntity(
        tables: [table],
        statusCounts: const TableStatusCountsEntity(
          equipped: 0,
          available: 1,
          reserved: 0,
        ),
      );
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: Right(resultEntity),
        responseForGetSectionsByRestaurant: const Right([]),
        responseForDeleteTable: const Right('deleted'),
        responseForToggleTableStatus: const Right('toggled'),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = GetTablesByRestaurantUseCase(
        tablesRepository: repository,
      );

      final result = await useCase.call(
        restaurantId: 5,
        sectionId: 2,
        status: 1,
        pageNumber: 1,
      );

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw 'Expected right value').tables.first.id,
        1,
      );
      expect(repository.lastGetTablesRestaurantId, 5);
      expect(repository.lastGetTablesSectionId, 2);
      expect(repository.lastGetTablesStatus, 1);
      expect(repository.lastGetTablesPageNumber, 1);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'get tables failed');
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: Left(failure),
        responseForGetSectionsByRestaurant: const Right([]),
        responseForDeleteTable: const Right('deleted'),
        responseForToggleTableStatus: const Right('toggled'),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = GetTablesByRestaurantUseCase(
        tablesRepository: repository,
      );

      final result = await useCase.call(
        restaurantId: 5,
        sectionId: 2,
        status: 1,
        pageNumber: 1,
      );

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, TablesResultEntity>(failure));
    });
  });

  group('GetSectionsByRestaurantUseCase', () {
    test('returns sections when repository succeeds', () async {
      final sections = [
        const SectionEntity(
          id: 1,
          restaurantId: 5,
          nameEn: 'Main',
          nameAr: 'رئيسي',
          descriptionEn: 'Main section',
          descriptionAr: 'القسم الرئيسي',
        ),
      ];
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: const Right(
          TablesResultEntity(
            tables: [],
            statusCounts: TableStatusCountsEntity(
              equipped: 0,
              available: 0,
              reserved: 0,
            ),
          ),
        ),
        responseForGetSectionsByRestaurant: Right(sections),
        responseForDeleteTable: const Right('deleted'),
        responseForToggleTableStatus: const Right('toggled'),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = GetSectionsByRestaurantUseCase(
        tablesRepository: repository,
      );

      final result = await useCase.call(restaurantId: 5);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').first.id, 1);
      expect(repository.lastGetSectionsRestaurantId, 5);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'get sections failed');
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: const Right(
          TablesResultEntity(
            tables: [],
            statusCounts: TableStatusCountsEntity(
              equipped: 0,
              available: 0,
              reserved: 0,
            ),
          ),
        ),
        responseForGetSectionsByRestaurant: Left(failure),
        responseForDeleteTable: const Right('deleted'),
        responseForToggleTableStatus: const Right('toggled'),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = GetSectionsByRestaurantUseCase(
        tablesRepository: repository,
      );

      final result = await useCase.call(restaurantId: 5);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, List<SectionEntity>>(failure));
    });
  });

  group('DeleteTableUseCase', () {
    test('returns success when repository succeeds', () async {
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: const Right(
          TablesResultEntity(
            tables: [],
            statusCounts: TableStatusCountsEntity(
              equipped: 0,
              available: 0,
              reserved: 0,
            ),
          ),
        ),
        responseForGetSectionsByRestaurant: const Right([]),
        responseForDeleteTable: const Right('deleted'),
        responseForToggleTableStatus: const Right('toggled'),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = DeleteTableUseCase(tablesRepository: repository);

      final result = await useCase.call(tableId: 1);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'deleted');
      expect(repository.lastDeleteTableId, 1);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'delete failed');
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: const Right(
          TablesResultEntity(
            tables: [],
            statusCounts: TableStatusCountsEntity(
              equipped: 0,
              available: 0,
              reserved: 0,
            ),
          ),
        ),
        responseForGetSectionsByRestaurant: const Right([]),
        responseForDeleteTable: Left(failure),
        responseForToggleTableStatus: const Right('toggled'),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = DeleteTableUseCase(tablesRepository: repository);

      final result = await useCase.call(tableId: 1);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });

  group('ToggleTableStatusUseCase', () {
    test('returns success when repository succeeds', () async {
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: const Right(
          TablesResultEntity(
            tables: [],
            statusCounts: TableStatusCountsEntity(
              equipped: 0,
              available: 0,
              reserved: 0,
            ),
          ),
        ),
        responseForGetSectionsByRestaurant: const Right([]),
        responseForDeleteTable: const Right('deleted'),
        responseForToggleTableStatus: const Right('toggled'),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = ToggleTableStatusUseCase(tablesRepository: repository);

      final result = await useCase.call(tableId: 1, isActive: false);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'toggled');
      expect(repository.lastToggleTableId, 1);
      expect(repository.lastToggleTableIsActive, false);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'toggle failed');
      final repository = _FakeTablesRepository(
        responseForGetTablesByRestaurant: const Right(
          TablesResultEntity(
            tables: [],
            statusCounts: TableStatusCountsEntity(
              equipped: 0,
              available: 0,
              reserved: 0,
            ),
          ),
        ),
        responseForGetSectionsByRestaurant: const Right([]),
        responseForDeleteTable: const Right('deleted'),
        responseForToggleTableStatus: Left(failure),
        responseForAddSection: const Right('created'),
        responseForAddTable: const Right('created'),
        responseForAddReservation: const Right('reserved'),
      );
      final useCase = ToggleTableStatusUseCase(tablesRepository: repository);

      final result = await useCase.call(tableId: 1, isActive: false);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });
}

class _FakeTablesRepository implements TablesRepository {
  _FakeTablesRepository({
    required this.responseForGetTablesByRestaurant,
    required this.responseForGetSectionsByRestaurant,
    required this.responseForDeleteTable,
    required this.responseForToggleTableStatus,
    required this.responseForAddSection,
    required this.responseForAddTable,
    required this.responseForAddReservation,
  });

  final Either<Failure, TablesResultEntity> responseForGetTablesByRestaurant;
  final Either<Failure, List<SectionEntity>> responseForGetSectionsByRestaurant;
  final Either<Failure, dynamic> responseForDeleteTable;
  final Either<Failure, dynamic> responseForToggleTableStatus;
  final Either<Failure, dynamic> responseForAddSection;
  final Either<Failure, dynamic> responseForAddTable;
  final Either<Failure, dynamic> responseForAddReservation;

  int? lastGetTablesRestaurantId;
  int? lastGetTablesSectionId;
  int? lastGetTablesStatus;
  int? lastGetTablesPageNumber;
  int? lastGetSectionsRestaurantId;
  int? lastDeleteTableId;
  int? lastToggleTableId;
  bool? lastToggleTableIsActive;

  @override
  Future<Either<Failure, dynamic>> addReservation({
    required AddReservationParams params,
  }) async {
    return responseForAddReservation;
  }

  @override
  Future<Either<Failure, dynamic>> addSection({
    required SectionEntity section,
  }) async {
    return responseForAddSection;
  }

  @override
  Future<Either<Failure, dynamic>> addTable({
    required TableEntity table,
  }) async {
    return responseForAddTable;
  }

  @override
  Future<Either<Failure, dynamic>> deleteTable({required int tableId}) async {
    lastDeleteTableId = tableId;
    return responseForDeleteTable;
  }

  @override
  Future<Either<Failure, List<SectionEntity>>> getSectionsByRestaurant({
    required int restaurantId,
  }) async {
    lastGetSectionsRestaurantId = restaurantId;
    return responseForGetSectionsByRestaurant;
  }

  @override
  Future<Either<Failure, TablesResultEntity>> getTablesByRestaurant({
    required int restaurantId,
    int? sectionId,
    int? status,
    required int pageNumber,
  }) async {
    lastGetTablesRestaurantId = restaurantId;
    lastGetTablesSectionId = sectionId;
    lastGetTablesStatus = status;
    lastGetTablesPageNumber = pageNumber;
    return responseForGetTablesByRestaurant;
  }

  @override
  Future<Either<Failure, dynamic>> toggleTableStatus({
    required int tableId,
    required bool isActive,
  }) async {
    lastToggleTableId = tableId;
    lastToggleTableIsActive = isActive;
    return responseForToggleTableStatus;
  }
}
