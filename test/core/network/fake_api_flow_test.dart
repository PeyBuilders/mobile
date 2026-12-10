import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/fake/fake_api_adapter.dart';
import 'package:pey_app/features/auth/data/datasources/auth_remote_datasource_impl.dart';
import 'package:pey_app/features/dashboard/data/datasources/dashboard_remote_datasource_impl.dart';
import 'package:pey_app/features/inventory/data/datasources/inventory_remote_datasource_impl.dart';
import 'package:pey_app/features/inventory/domain/entities/movement_type.dart';
import 'package:pey_app/features/machines/data/datasources/machine_remote_datasource_impl.dart';
import 'package:pey_app/features/notifications/data/datasources/notification_remote_datasource_impl.dart';
import 'package:pey_app/features/products/data/datasources/product_remote_datasource_impl.dart';
import 'package:pey_app/features/profile/data/datasources/profile_remote_datasource_impl.dart';
import 'package:pey_app/features/refunds/data/datasources/refund_remote_datasource_impl.dart';
import 'package:pey_app/features/refunds/domain/entities/refund_status.dart';
import 'package:pey_app/features/sales/data/datasources/sales_remote_datasource_impl.dart';

/// El modo de datos falsos responde a todo lo que piden los datasources reales.
void main() {
  test('datasources reales contra el API falso', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://test/api'))
      ..httpClientAdapter = FakeApiAdapter(saleProbability: 0);

    await AuthRemoteDatasourceImpl(dio).login(email: 'a@b.mx', password: 'secreto12');
    expect((await ProfileRemoteDatasourceImpl(dio).getProfile()).email, 'a@b.mx');

    final machines = MachineRemoteDatasourceImpl(dio);
    expect(await machines.getDashboardMachines(), isNotEmpty);
    expect((await machines.createMachine('Nueva', '')).apiKey, isNotEmpty);
    expect(await machines.getEvents(1), isNotEmpty);

    final inventory = InventoryRemoteDatasourceImpl(dio);
    final before = (await inventory.getStock(1)).first.toEntity().stock;
    await inventory.recordMovement(1, 1, MovementType.waste, 1, '');
    expect((await inventory.getStock(1)).first.toEntity().stock, before - 1);
    expect((await inventory.getMovements(1, 1)).single.toEntity().quantityDelta, -1);

    expect(await SalesRemoteDatasourceImpl(dio).getSales(1), isNotEmpty);
    final day = await DashboardRemoteDatasourceImpl(dio).getDailySales(1, '2026-12-09');
    expect(day.toEntity().paidCount, 3);
    expect(await ProductRemoteDatasourceImpl(dio).getProducts(), hasLength(2));

    final refunds = RefundRemoteDatasourceImpl(dio);
    final pending = await refunds.getRefunds(RefundStatus.pending);
    await refunds.registerRefund(pending.single.toEntity().paymentId, 'SPEI1');
    expect(await refunds.getRefunds(RefundStatus.pending), isEmpty);

    final notifications = NotificationRemoteDatasourceImpl(dio);
    await notifications.saveSettings(true, '-100');
    expect((await notifications.getSettings()).telegramChatId, '-100');
    expect((await notifications.sendTest()).sent, isFalse);
  });
}
