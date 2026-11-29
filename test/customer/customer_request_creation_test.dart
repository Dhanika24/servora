import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/main.dart';

void main() {
  RowData validRequest() {
    return <String, dynamic>{
      'category': 'Plumbing',
      'title': 'Water tank repair',
      'description': 'Repair the leaking water tank.',
      'area': 'Colombo',
      'budget': 5000,
      'lat': 6.9271,
      'lng': 79.8612,
    };
  }

  String repeatedText(int length) {
    return List<String>.filled(length, 'a').join();
  }

  Future<void> pumpRequest(
    WidgetTester tester, {
    RowData? initial,
  }) async {
    await tester.binding.setSurfaceSize(
      const Size(800, 3000),
    );

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Editor(
          mode: 'post',
          jobId: 'customer-request-widget-test',
          initial: initial,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Finder requestField(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
      description: 'TextField with label "$label"',
    );
  }

  Finder submissionButton() {
    return find.ancestor(
      of: find.text('Post service request'),
      matching: find.byWidgetPredicate(
        (widget) => widget is FilledButton,
      ),
    );
  }

  void expectSubmissionEnabled(
    WidgetTester tester,
    bool enabled,
  ) {
    final finder = submissionButton();

    expect(
      finder,
      findsOneWidget,
    );

    final button = tester.widget<FilledButton>(finder);

    if (enabled) {
      expect(
        button.onPressed,
        isNotNull,
      );
    } else {
      expect(
        button.onPressed,
        isNull,
      );
    }
  }

  Future<void> enterRequestField(
    WidgetTester tester,
    String label,
    String value,
  ) async {
    final finder = requestField(label);

    expect(
      finder,
      findsOneWidget,
    );

    await tester.ensureVisible(finder);

    await tester.enterText(
      finder,
      value,
    );

    await tester.pumpAndSettle();
  }

  Future<void> openLocationSettings(
    WidgetTester tester,
  ) async {
    if (requestField('Latitude').evaluate().isEmpty) {
      final settings = find.text(
        'Advanced location settings',
      );

      expect(
        settings,
        findsOneWidget,
      );

      await tester.ensureVisible(settings);
      await tester.tap(settings);
      await tester.pumpAndSettle();
    }

    expect(
      requestField('Latitude'),
      findsOneWidget,
    );

    expect(
      requestField('Longitude'),
      findsOneWidget,
    );
  }

  void expectFieldError(
    WidgetTester tester,
    String label,
    String? expectedError,
  ) {
    final field = tester.widget<TextField>(
      requestField(label),
    );

    expect(
      field.decoration?.errorText,
      expectedError,
    );
  }

  void expectFieldCounter(
    WidgetTester tester,
    String label,
    String expectedCounter,
  ) {
    final field = tester.widget<TextField>(
      requestField(label),
    );

    expect(
      field.decoration?.counterText,
      expectedCounter,
    );
  }

  group('Customer request creation', () {
    testWidgets(
      'prevents submission of an incomplete request',
      (tester) async {
        await pumpRequest(tester);

        expect(
          find.text('Request a service'),
          findsWidgets,
        );

        expect(
          find.text('Complete your request'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Complete or correct: task title, description, '
            'service area, budget, latitude, longitude.',
          ),
          findsOneWidget,
        );

        expectFieldCounter(
          tester,
          'Task title',
          '0/100',
        );

        expectFieldCounter(
          tester,
          'Describe the problem',
          '0/500',
        );

        expectFieldCounter(
          tester,
          'Town or service area',
          '0/80',
        );

        expectSubmissionEnabled(
          tester,
          false,
        );
      },
    );

    testWidgets(
      'enables submission after all required fields are completed',
      (tester) async {
        await pumpRequest(tester);

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Task title',
          'Water tank repair',
        );

        await enterRequestField(
          tester,
          'Describe the problem',
          'Repair the leaking water tank.',
        );

        await enterRequestField(
          tester,
          'Budget (LKR)',
          '5000',
        );

        await enterRequestField(
          tester,
          'Town or service area',
          'Colombo',
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await openLocationSettings(tester);

        await enterRequestField(
          tester,
          'Latitude',
          '6.9271',
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Longitude',
          '79.8612',
        );

        expect(
          find.text('Location selected'),
          findsOneWidget,
        );

        expect(
          find.text('Request ready to submit'),
          findsOneWidget,
        );

        expect(
          find.text(
            'All required request information is valid.',
          ),
          findsOneWidget,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );
      },
    );

    testWidgets(
      'validates title length and updates the character counter',
      (tester) async {
        await pumpRequest(
          tester,
          initial: validRequest(),
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        await enterRequestField(
          tester,
          'Task title',
          repeatedText(100),
        );

        expectFieldCounter(
          tester,
          'Task title',
          '100/100',
        );

        expectFieldError(
          tester,
          'Task title',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        await enterRequestField(
          tester,
          'Task title',
          repeatedText(101),
        );

        expectFieldCounter(
          tester,
          'Task title',
          '101/100',
        );

        expectFieldError(
          tester,
          'Task title',
          'Maximum 100 characters allowed.',
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Task title',
          '   Water tank repair   ',
        );

        expectFieldCounter(
          tester,
          'Task title',
          '17/100',
        );

        expectFieldError(
          tester,
          'Task title',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );
      },
    );

    testWidgets(
      'validates description length and rejects oversized descriptions',
      (tester) async {
        await pumpRequest(
          tester,
          initial: validRequest(),
        );

        await enterRequestField(
          tester,
          'Describe the problem',
          repeatedText(500),
        );

        expectFieldCounter(
          tester,
          'Describe the problem',
          '500/500',
        );

        expectFieldError(
          tester,
          'Describe the problem',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        await enterRequestField(
          tester,
          'Describe the problem',
          repeatedText(501),
        );

        expectFieldCounter(
          tester,
          'Describe the problem',
          '501/500',
        );

        expectFieldError(
          tester,
          'Describe the problem',
          'Maximum 500 characters allowed.',
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Describe the problem',
          'Repair the leaking water tank.',
        );

        expectFieldError(
          tester,
          'Describe the problem',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );
      },
    );

    testWidgets(
      'validates service area length and rejects whitespace-only input',
      (tester) async {
        await pumpRequest(
          tester,
          initial: validRequest(),
        );

        await enterRequestField(
          tester,
          'Town or service area',
          repeatedText(80),
        );

        expectFieldCounter(
          tester,
          'Town or service area',
          '80/80',
        );

        expectFieldError(
          tester,
          'Town or service area',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        await enterRequestField(
          tester,
          'Town or service area',
          repeatedText(81),
        );

        expectFieldCounter(
          tester,
          'Town or service area',
          '81/80',
        );

        expectFieldError(
          tester,
          'Town or service area',
          'Maximum 80 characters allowed.',
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Town or service area',
          '   ',
        );

        expectFieldCounter(
          tester,
          'Town or service area',
          '0/80',
        );

        expectFieldError(
          tester,
          'Town or service area',
          'Enter a valid service area.',
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Town or service area',
          'Colombo',
        );

        expectFieldError(
          tester,
          'Town or service area',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );
      },
    );

    testWidgets(
      'validates budget boundaries and rejects invalid numeric values',
      (tester) async {
        await pumpRequest(
          tester,
          initial: validRequest(),
        );

        const validBudgets = [
          '1',
          '5000',
          '1500.50',
          '100000000',
        ];

        for (final budget in validBudgets) {
          await enterRequestField(
            tester,
            'Budget (LKR)',
            budget,
          );

          expectFieldError(
            tester,
            'Budget (LKR)',
            null,
          );

          expectSubmissionEnabled(
            tester,
            true,
          );
        }

        const invalidBudgets = [
          '',
          '0',
          '-500',
          '0.99',
          '100000001',
          'invalid',
          'NaN',
          'Infinity',
          '-Infinity',
        ];

        for (final budget in invalidBudgets) {
          await enterRequestField(
            tester,
            'Budget (LKR)',
            budget,
          );

          expectFieldError(
            tester,
            'Budget (LKR)',
            'Enter a budget between LKR 1 and 100,000,000.',
          );

          expectSubmissionEnabled(
            tester,
            false,
          );
        }

        await enterRequestField(
          tester,
          'Budget (LKR)',
          '7500',
        );

        expectFieldError(
          tester,
          'Budget (LKR)',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );
      },
    );

    testWidgets(
      'validates latitude and longitude boundaries',
      (tester) async {
        await pumpRequest(
          tester,
          initial: validRequest(),
        );

        await openLocationSettings(tester);

        await enterRequestField(
          tester,
          'Latitude',
          '-90',
        );

        await enterRequestField(
          tester,
          'Longitude',
          '-180',
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        await enterRequestField(
          tester,
          'Latitude',
          '90',
        );

        await enterRequestField(
          tester,
          'Longitude',
          '180',
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        const invalidLatitudes = [
          '',
          '-90.1',
          '90.1',
          'NaN',
          'Infinity',
        ];

        for (final latitude in invalidLatitudes) {
          await enterRequestField(
            tester,
            'Latitude',
            latitude,
          );

          expectFieldError(
            tester,
            'Latitude',
            'Enter a latitude between -90 and 90.',
          );

          expectSubmissionEnabled(
            tester,
            false,
          );
        }

        await enterRequestField(
          tester,
          'Latitude',
          '6.9271',
        );

        expectFieldError(
          tester,
          'Latitude',
          null,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        const invalidLongitudes = [
          '',
          '-180.1',
          '180.1',
          'NaN',
          'Infinity',
        ];

        for (final longitude in invalidLongitudes) {
          await enterRequestField(
            tester,
            'Longitude',
            longitude,
          );

          expectFieldError(
            tester,
            'Longitude',
            'Enter a longitude between -180 and 180.',
          );

          expectSubmissionEnabled(
            tester,
            false,
          );
        }

        await enterRequestField(
          tester,
          'Longitude',
          '79.8612',
        );

        expectFieldError(
          tester,
          'Longitude',
          null,
        );

        expect(
          find.text('Location selected'),
          findsOneWidget,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );
      },
    );

    testWidgets(
      'disables submission again when required information is removed',
      (tester) async {
        await pumpRequest(
          tester,
          initial: validRequest(),
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        await enterRequestField(
          tester,
          'Task title',
          '   ',
        );

        expectFieldError(
          tester,
          'Task title',
          'Enter a valid task title.',
        );

        expect(
          find.text('Complete your request'),
          findsOneWidget,
        );

        expect(
          find.text('Complete or correct: task title.'),
          findsOneWidget,
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Task title',
          'Water tank repair',
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        await enterRequestField(
          tester,
          'Describe the problem',
          '',
        );

        expectFieldError(
          tester,
          'Describe the problem',
          'Enter a valid description.',
        );

        expect(
          find.text('Complete or correct: description.'),
          findsOneWidget,
        );

        expectSubmissionEnabled(
          tester,
          false,
        );

        await enterRequestField(
          tester,
          'Describe the problem',
          'Repair the leaking water tank.',
        );

        expect(
          find.text('Request ready to submit'),
          findsOneWidget,
        );

        expectSubmissionEnabled(
          tester,
          true,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );
  });
}
