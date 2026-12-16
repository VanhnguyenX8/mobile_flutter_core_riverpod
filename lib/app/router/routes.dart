import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/app/settings/settings_page.dart';
import 'package:mobile_flutter_core/app/startup/force_update_page.dart';
import 'package:mobile_flutter_core/features/auth/presentation/login_page.dart';
import 'package:mobile_flutter_core/features/auth/presentation/register_page.dart';
import 'package:mobile_flutter_core/features/products/presentation/product_detail_page.dart';
import 'package:mobile_flutter_core/features/products/presentation/product_form_page.dart';
import 'package:mobile_flutter_core/features/products/presentation/product_list_page.dart';
import 'package:mobile_flutter_core/features/splash/presentation/splash_page.dart';

part 'routes.g.dart';

/// Typed routes (go_router_builder). Điều hướng bằng
/// `ProductDetailRoute(id: 1).push(context)` thay vì chuỗi path.
///
/// Page của feature không biết routes: router truyền callback điều hướng
/// vào page, để feature không phụ thuộc lẫn nhau.
@TypedGoRoute<SplashRoute>(path: SplashRoute.path)
class SplashRoute extends GoRouteData with $SplashRoute {
  const new({this.from});

  static const path = '/splash';

  /// Trang user định mở (deep link) trước khi biết trạng thái đăng nhập.
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashPage();
}

/// Bắt buộc cập nhật (Remote Config `min_app_version`).
@TypedGoRoute<ForceUpdateRoute>(path: ForceUpdateRoute.path)
class ForceUpdateRoute extends GoRouteData with $ForceUpdateRoute {
  const new();

  static const path = '/update';

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ForceUpdatePage();
}

@TypedGoRoute<LoginRoute>(path: LoginRoute.path)
class LoginRoute extends GoRouteData with $LoginRoute {
  const new({this.from});

  static const path = '/login';

  /// Trang mở lại sau khi đăng nhập (ví dụ khi hết phiên giữa chừng).
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      LoginPage(onRegister: () => const RegisterRoute().push<void>(context));
}

@TypedGoRoute<RegisterRoute>(path: RegisterRoute.path)
class RegisterRoute extends GoRouteData with $RegisterRoute {
  const new();

  static const path = '/register';

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      RegisterPage(onRegistered: () => context.pop());
}

@TypedGoRoute<HomeRoute>(
  path: HomeRoute.path,
  routes: [
    // `products/new` phải đứng trước `products/:id`.
    TypedGoRoute<ProductCreateRoute>(path: 'products/new'),
    TypedGoRoute<ProductDetailRoute>(
      path: 'products/:id',
      routes: [TypedGoRoute<ProductEditRoute>(path: 'edit')],
    ),
    TypedGoRoute<SettingsRoute>(path: 'settings'),
  ],
)
class HomeRoute extends GoRouteData with $HomeRoute {
  const new();

  static const path = '/';

  @override
  Widget build(BuildContext context, GoRouterState state) => ProductListPage(
    onOpen: (product) => ProductDetailRoute(id: product.id).push<void>(context),
    onCreate: () => const ProductCreateRoute().push<void>(context),
    onSettings: () => const SettingsRoute().push<void>(context),
  );
}

class ProductCreateRoute extends GoRouteData with $ProductCreateRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProductFormPage(onSaved: (_) => context.pop());
}

class ProductDetailRoute extends GoRouteData with $ProductDetailRoute {
  const new({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) => ProductDetailPage(
    productId: id,
    onEdit: () => ProductEditRoute(id: id).push<void>(context),
    onDeleted: () => context.pop(),
  );
}

class ProductEditRoute extends GoRouteData with $ProductEditRoute {
  const new({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProductFormPage(productId: id, onSaved: (_) => context.pop());
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsPage();
}
