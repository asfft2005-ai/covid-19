import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test123/loginPage/login2.dart';
import 'package:test123/main.dart';
import 'package:test123/screens/homepage/home.dart';
import 'package:test123/screens/info/info_screen.dart';
import 'package:test123/services/auth_service.dart';
import 'package:test123/services/covid_stats_service.dart';

import 'helpers/fake_auth_service.dart';

CovidStatsService _fakeStatsService({bool fail = false}) {
  return CovidStatsService(
    client: MockClient((http.Request request) async {
      if (fail) {
        return http.Response('error', 500);
      }
      return http.Response(
        '{"cases":12345,"recovered":6789,"deaths":10,"updated":1628000000000}',
        200,
      );
    }),
  );
}

void main() {
  testWidgets('Onboarding shows the first page and navigates to login',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('page 1'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('The threat is the virus, not the people'), findsOneWidget);
    expect(find.text('Previous'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Login to your account'), findsOneWidget);
  });

  testWidgets('Login form shows validation errors and hides the password',
      (WidgetTester tester) async {
    final FakeAuthService auth = FakeAuthService();
    await tester.pumpWidget(MaterialApp(home: Login2(authService: auth)));

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(auth.lastEmail, isNull);

    final Finder passwordField = find.byKey(const Key('passwordField'));
    TextField passwordWidget() => tester.widget<TextField>(
        find.descendant(of: passwordField, matching: find.byType(TextField)));
    expect(passwordWidget().obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(passwordWidget().obscureText, isFalse);
  });

  testWidgets('Sign up mode asks for password confirmation and shows errors',
      (WidgetTester tester) async {
    final FakeAuthService auth = FakeAuthService()
      ..errorToThrow = const AuthException('An account already exists for this email.');
    await tester.pumpWidget(MaterialApp(home: Login2(authService: auth)));

    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('confirmPasswordField')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('emailField')), 'user@example.com');
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret1');
    await tester.enterText(
        find.byKey(const Key('confirmPasswordField')), 'secret2');
    await tester.tap(find.text('Signup'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('confirmPasswordField')), 'secret1');
    await tester.tap(find.text('Signup'));
    await tester.pumpAndSettle();
    expect(find.text('An account already exists for this email.'),
        findsOneWidget);
    expect(auth.lastEmail, 'user@example.com');
  });

  testWidgets('Home shows live worldwide cases and opens feature screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Home(
        authService: FakeAuthService(),
        statsService: _fakeStatsService(),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.textContaining('12,345 Confirmed'), findsOneWidget);

    await tester.tap(find.text('X-Ray Scan'));
    await tester.pumpAndSettle();
    expect(find.text('This app cannot scan or read chest X-rays.'),
        findsOneWidget);
    expect(find.text('1075'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plasma Donation'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Contact a nearby blood bank'), findsOneWidget);
  });

  testWidgets('Home shows an error when cases cannot be loaded',
      (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Home(
        authService: FakeAuthService(),
        statsService: _fakeStatsService(fail: true),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Could not load worldwide cases'),
      findsOneWidget,
    );
  });

  testWidgets('Home help-line button opens the numbers sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Home(
        authService: FakeAuthService(),
        statsService: _fakeStatsService(),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('HELP-LINE NUMBERS'));
    await tester.pumpAndSettle();
    expect(find.text('Help-line numbers'), findsOneWidget);
    expect(find.text('108'), findsOneWidget);
  });

  testWidgets('InfoScreen renders paragraphs and helplines',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: InfoScreen(
        title: 'Test',
        icon: Icons.info,
        paragraphs: ['First paragraph', 'Second paragraph'],
      ),
    ));
    expect(find.text('Test'), findsOneWidget);
    expect(find.text('First paragraph'), findsOneWidget);
    expect(find.text('Second paragraph'), findsOneWidget);
    expect(find.text('1075'), findsOneWidget);
  });
}
