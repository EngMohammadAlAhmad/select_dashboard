import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/orders/get_orders_params.dart';
import 'package:select_dashboard/core/params/orders/update_order_status_params.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/orders/domain/repositories/orders_repository.dart';
import 'package:select_dashboard/features/orders/domain/usecases/get_all_orders_use_case.dart';
import 'package:select_dashboard/features/orders/domain/usecases/update_order_status_use_case.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';

void main() {
  group('GetAllOrdersUseCase', () {
    test('returns list of orders when repository succeeds', () async {
      final table = const TableEntity(
        id: 1,
        restaurantId: 5,
        tableNumber: 'Table 1',
        isActive: true,
      );
      final order = OrderEntity(
        id: 1,
        restaurantId: 5,
        tableId: 1,
        totalAmount: '100.0',
        status: 'pending',
        submittedAt: '2026-06-24',
        createdAt: '2026-06-24',
        isPaid: false,
        paymentMethod: null,
        table: table,
        orderItems: const [],
        taxes: const [],
      );
      final repository = _FakeOrdersRepository(
        responseForGetAllOrders: Right([order]),
        responseForUpdateOrderStatus: const Right('updated'),
      );
      final useCase = GetAllOrdersUseCase(ordersRepository: repository);
      final params = const GetAllOrdersParams(
        restaurantId: 5,
        sortDirection: 'asc',
      );

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').first.id, 1);
      expect(repository.lastParams, params);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'orders fetch failed');
      final repository = _FakeOrdersRepository(
        responseForGetAllOrders: Left(failure),
        responseForUpdateOrderStatus: const Right('updated'),
      );
      final useCase = GetAllOrdersUseCase(ordersRepository: repository);
      final params = const GetAllOrdersParams(
        restaurantId: 5,
        sortDirection: 'asc',
      );

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, List<OrderEntity>>(failure));
    });
  });

  group('UpdateOrderStatusUseCase', () {
    test('returns success when repository succeeds', () async {
      final params = const UpdateOrderStatusParams(
        orderId: 1,
        restaurantId: 5,
        sortDirection: 'asc',
        newStatus: 'completed',
      );
      final repository = _FakeOrdersRepository(
        responseForGetAllOrders: const Right([]),
        responseForUpdateOrderStatus: const Right('updated'),
      );
      final useCase = UpdateOrderStatusUseCase(ordersRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'updated');
      expect(repository.lastUpdateOrderStatusParams, params);
    });

    test('returns Failure when repository fails', () async {
      final params = const UpdateOrderStatusParams(
        orderId: 1,
        restaurantId: 5,
        sortDirection: 'asc',
        newStatus: 'completed',
      );
      final failure = Failure(errMessage: 'update failed');
      final repository = _FakeOrdersRepository(
        responseForGetAllOrders: const Right([]),
        responseForUpdateOrderStatus: Left(failure),
      );
      final useCase = UpdateOrderStatusUseCase(ordersRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
      expect(repository.lastUpdateOrderStatusParams, params);
    });
  });
}

class _FakeOrdersRepository implements OrdersRepository {
  _FakeOrdersRepository({
    required this.responseForGetAllOrders,
    required this.responseForUpdateOrderStatus,
  });

  final Either<Failure, List<OrderEntity>> responseForGetAllOrders;
  final Either<Failure, dynamic> responseForUpdateOrderStatus;
  GetAllOrdersParams? lastParams;
  UpdateOrderStatusParams? lastUpdateOrderStatusParams;

  @override
  Future<Either<Failure, List<OrderEntity>>> getAllOrders({
    required GetAllOrdersParams params,
  }) async {
    lastParams = params;
    return responseForGetAllOrders;
  }

  @override
  Future<Either<Failure, dynamic>> updateOrderStatus({
    required UpdateOrderStatusParams params,
  }) async {
    lastUpdateOrderStatusParams = params;
    return responseForUpdateOrderStatus;
  }
}
