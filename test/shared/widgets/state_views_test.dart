import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';
import 'package:mobile_flutter_core/shared/widgets/state_views.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('ErrorView shows message and calls onRetry', (tester) async {
    var retries = 0;
    await tester.pumpApp(ErrorView(message: 'Boom', onRetry: () => retries++));

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Boom'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('ErrorView hides retry button without onRetry', (tester) async {
    await tester.pumpApp(const ErrorView(message: 'Boom'));

    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('EmptyView uses localized defaults (vi)', (tester) async {
    await tester.pumpApp(const EmptyView(), locale: const Locale('vi'));

    expect(find.text('Chưa có gì ở đây'), findsOneWidget);
  });

  testWidgets('AppButton is disabled and shows spinner while loading', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpApp(
      AppButton(label: 'Save', isLoading: true, onPressed: () => taps++),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Save'));
    expect(taps, 0);
  });
}
