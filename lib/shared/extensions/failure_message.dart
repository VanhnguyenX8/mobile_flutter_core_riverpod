import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';

/// Chuyển [Failure] thành thông điệp đã localize để hiển thị cho user.
extension FailureMessage on Failure {
  String localizedMessage(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    ServerFailure(statusCode: 404) => l10n.errorNotFound,
    ServerFailure() => l10n.errorServer,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    CacheFailure() => l10n.errorCache,
    CancelledFailure() => l10n.errorCancelled,
    UnknownFailure() => l10n.errorGeneric,
  };
}
