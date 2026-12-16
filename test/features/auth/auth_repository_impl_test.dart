import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/network/auth/session_manager.dart';
import 'package:mobile_flutter_core/core/network/auth/token_storage.dart';
import 'package:mobile_flutter_core/core/network/cache/drift_cache_store.dart';
import 'package:mobile_flutter_core/core/network/interceptors/error_interceptor.dart';
import 'package:mobile_flutter_core/features/auth/data/datasources/auth_api.dart';
import 'package:mobile_flutter_core/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mobile_flutter_core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:talker/talker.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fakes.dart';

const _user = <String, Object>{
  'id': 1,
  'username': 'emilys',
  'email': 'emily@test.dev',
  'firstName': 'Emily',
  'lastName': 'Johnson',
  'image': 'https://img.test/emily.png',
};

void main() {
  late AppDatabase db;
  late FakeHttpAdapter adapter;
  late TokenStorage tokens;
  late MemoryKeyValueStore prefs;
  late SessionManager session;
  late AuthRepositoryImpl repository;
  var online = true;

  setUp(() {
    online = true;
    db = AppDatabase(NativeDatabase.memory());
    adapter = FakeHttpAdapter((o) async {
      if (!online) return await offline(o);
      return switch ((o.method, o.path)) {
        ('POST', '/auth/login')
            when (o.data as Map<String, dynamic>)['password'] == 'emilyspass' =>
          jsonBody({..._user, 'accessToken': 'a1', 'refreshToken': 'r1'}),
        ('POST', '/auth/login') => jsonBody({
          'message': 'Invalid credentials',
        }, status: 400),
        ('GET', '/auth/me') => jsonBody(_user),
        ('POST', '/users/add') => jsonBody({..._user, 'id': 209}),
        _ => jsonBody({'message': 'not found'}, status: 404),
      };
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(ErrorInterceptor());

    tokens = TokenStorage(MemorySecureStorage());
    prefs = MemoryKeyValueStore();
    session = SessionManager(
      tokens: tokens,
      database: db,
      preferences: prefs,
      talker: Talker(),
    );
    repository = AuthRepositoryImpl(
      api: AuthApi(dio),
      tokens: tokens,
      local: AuthLocalDataSource(prefs),
      session: session,
      cacheOptions: CacheOptions(store: DriftCacheStore(db.httpCacheDao)),
    );
  });

  tearDown(() async {
    await session.dispose();
    await db.close();
  });

  Future<void> login() =>
      repository.login(username: 'emilys', password: 'emilyspass');

  test('login saves tokens and the user', () async {
    final result = await repository.login(
      username: 'emilys',
      password: 'emilyspass',
    );

    expect(result.valueOrNull?.fullName, 'Emily Johnson');
    expect((await tokens.read())?.accessToken, 'a1');
    expect(prefs.data[AuthLocalDataSource.userKey], isNotNull);
  });

  test('wrong password returns ServerFailure(400)', () async {
    final result = await repository.login(username: 'emilys', password: 'x');
    expect(
      result.failureOrNull,
      isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 400),
    );
    expect(await tokens.read(), isNull);
  });

  test('restoreSession without tokens skips the network', () async {
    final result = await repository.restoreSession();
    expect(result.valueOrNull, isNull);
    expect(adapter.calls, 0);
  });

  test('restoreSession offline falls back to the saved user', () async {
    await login();
    online = false;

    final result = await repository.restoreSession();
    expect(result.valueOrNull?.username, 'emilys');
  });

  test('logout clears tokens and user data, then emits loggedOut', () async {
    await login();
    final ended = expectLater(
      repository.sessionEnded,
      emits(SessionEndReason.loggedOut),
    );

    await repository.logout();

    await ended;
    expect(await tokens.read(), isNull);
    expect(prefs.data, isEmpty);
  });

  test('register does not sign in', () async {
    final result = await repository.register(
      const RegisterParams(
        firstName: 'New',
        lastName: 'User',
        username: 'newuser',
        email: 'new@test.dev',
        password: 'password123',
      ),
    );
    expect(result.failureOrNull, isNull);
    expect(await tokens.read(), isNull);
  });
}
