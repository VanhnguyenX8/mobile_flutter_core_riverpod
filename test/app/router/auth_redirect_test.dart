import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/app/router/app_router.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';

const _user = User(
  id: '1',
  username: 'emilys',
  email: 'e@test.dev',
  firstName: 'Emily',
  lastName: 'Johnson',
);

String? redirect(AuthState auth, String location) =>
    authRedirect(auth, Uri.parse(location));

void main() {
  group('while restoring the session', () {
    const auth = AuthUnknown();

    test('stays on splash', () {
      expect(redirect(auth, '/splash'), isNull);
    });

    test('remembers the deep link', () {
      expect(redirect(auth, '/products/7'), '/splash?from=%2Fproducts%2F7');
      expect(redirect(auth, '/'), '/splash');
    });
  });

  group('signed out', () {
    const auth = Unauthenticated();

    test('can open login and register', () {
      expect(redirect(auth, '/login'), isNull);
      expect(redirect(auth, '/register'), isNull);
    });

    test('is sent to login, keeping the pending deep link', () {
      expect(
        redirect(auth, '/splash?from=%2Fproducts%2F7'),
        '/login?from=%2Fproducts%2F7',
      );
      expect(redirect(auth, '/'), '/login');
    });

    test('expired session returns to the same page after login', () {
      expect(
        redirect(
          const Unauthenticated(reason: SessionEndReason.expired),
          '/settings',
        ),
        '/login?from=%2Fsettings',
      );
    });

    test('manual logout does not keep the previous page', () {
      expect(
        redirect(
          const Unauthenticated(reason: SessionEndReason.loggedOut),
          '/settings',
        ),
        '/login',
      );
    });
  });

  group('signed in', () {
    const auth = Authenticated(_user);

    test('leaves splash and auth pages', () {
      expect(redirect(auth, '/splash'), '/');
      expect(redirect(auth, '/login'), '/');
      expect(redirect(auth, '/login?from=%2Fproducts%2F7'), '/products/7');
    });

    test('stays on app pages', () {
      expect(redirect(auth, '/products/7'), isNull);
    });

    test('ignores external redirect targets', () {
      expect(redirect(auth, '/login?from=https%3A%2F%2Fevil.test'), '/');
      expect(redirect(auth, '/login?from=%2F%2Fevil.test'), '/');
    });
  });

  group('when an update is required', () {
    String? redirectUpdate(AuthState auth, String location) =>
        authRedirect(auth, Uri.parse(location), updateRequired: true);

    test('blocks every page, signed in or not', () {
      expect(redirectUpdate(const AuthUnknown(), '/splash'), '/update');
      expect(redirectUpdate(const Unauthenticated(), '/login'), '/update');
      expect(redirectUpdate(const Authenticated(_user), '/'), '/update');
    });

    test('stays on the update page', () {
      expect(redirectUpdate(const Authenticated(_user), '/update'), isNull);
    });
  });
}
