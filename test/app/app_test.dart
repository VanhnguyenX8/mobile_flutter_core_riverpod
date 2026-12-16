import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/app/app.dart';
import 'package:mobile_flutter_core/core/config/env/app_env.dart';
import 'package:mobile_flutter_core/core/config/flavor.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_flutter_core/features/products/data/repositories/product_repository_impl.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';
import 'package:mobile_flutter_core/features/products/domain/repositories/product_repository.dart';

import '../helpers/fakes.dart';

const _config = FlavorConfig(
  flavor: Flavor.dev,
  appName: 'Core Test',
  env: AppEnv(apiBaseUrl: 'https://api.test', apiKey: 'test-key'),
  enableNetworkLogs: false,
  enableCertificatePinning: false,
);

const _user = User(
  id: '1',
  username: 'emilys',
  email: 'e@test.dev',
  firstName: 'Emily',
  lastName: 'Johnson',
);

class _FakeAuthRepository implements AuthRepository {
  new({this.restored});

  final User? restored;
  final _ended = StreamController<SessionEndReason>.broadcast();

  @override
  Future<Result<User?>> restoreSession() async => Success(restored);

  @override
  Future<Result<User>> login({
    required String username,
    required String password,
  }) async => const Success(_user);

  @override
  Future<Result<void>> register(RegisterParams params) async =>
      const Success(null);

  @override
  Future<void> logout() async => _ended.add(SessionEndReason.loggedOut);

  @override
  Stream<SessionEndReason> get sessionEnded => _ended.stream;
}

class _EmptyProductRepository implements ProductRepository {
  static const _unsupported = UnknownFailure(message: 'not used in test');

  @override
  Future<Result<PageResult<Product, int>>> getPage({
    required int offset,
    required int limit,
    bool forceRefresh = false,
  }) async => const Success(PageResult(items: [], nextKey: null));

  @override
  Future<bool> isListStale({required int pageSize}) async => false;

  @override
  Stream<Product?> watchProduct(int id) => Stream.value(null);

  @override
  Future<Result<Product>> syncProduct(int id, {bool force = false}) async =>
      const Err(_unsupported);

  @override
  Future<Result<List<String>>> getCategories() async => const Success([]);

  @override
  Future<Result<Product>> create(ProductDraft draft) async =>
      const Err(_unsupported);

  @override
  Future<Result<Product>> update(int id, ProductDraft draft) async =>
      const Err(_unsupported);

  @override
  Future<Result<void>> delete(int id) async => const Err(_unsupported);
}

Future<void> _pumpApp(WidgetTester tester, {User? restored}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        flavorConfigProvider.overrideWithValue(_config),
        authRepositoryProvider.overrideWithValue(
          _FakeAuthRepository(restored: restored),
        ),
        productRepositoryProvider.overrideWithValue(_EmptyProductRepository()),
        keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
        notificationServiceProvider.overrideWithValue(
          FakeNotificationService(),
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('chưa đăng nhập: splash chuyển sang Login', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Welcome back! Sign in to continue.'), findsOneWidget);
    expect(find.text('Demo account: emilys / emilyspass'), findsOneWidget);
  });

  testWidgets('đã đăng nhập: vào danh sách products', (tester) async {
    await _pumpApp(tester, restored: _user);

    expect(find.text('Products'), findsOneWidget);
    expect(find.text('No products yet'), findsOneWidget);
  });

  test('flavorConfigProvider ném lỗi khi chưa override', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(() => container.read(flavorConfigProvider), throwsA(anything));
  });
}
