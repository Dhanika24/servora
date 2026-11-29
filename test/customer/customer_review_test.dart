import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/main.dart';

void main() {
  Future<void> pumpReviewEditor(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(
      const Size(800, 1600),
    );

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Editor(
          mode: 'review',
          jobId: 'customer-review-test-job',
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Finder feedbackField() {
    return find.byType(TextField);
  }

  FilledButton submitButton(WidgetTester tester) {
    return tester.widget<FilledButton>(
      find.byWidgetPredicate(
        (widget) => widget is FilledButton,
      ),
    );
  }

  Future<void> selectRating(
    WidgetTester tester,
    int rating,
  ) async {
    await tester.tap(
      find.byTooltip('Rate $rating out of 5'),
    );

    await tester.pumpAndSettle();
  }

  Future<void> enterFeedback(
    WidgetTester tester,
    String feedback,
  ) async {
    await tester.enterText(
      feedbackField(),
      feedback,
    );

    await tester.pumpAndSettle();
  }

  group('Customer review interface', () {
    testWidgets(
      'requires the customer to explicitly select a rating',
      (tester) async {
        await pumpReviewEditor(tester);

        expect(
          find.text('Select a rating'),
          findsOneWidget,
        );

        expect(
          find.byIcon(Icons.star_border_rounded),
          findsNWidgets(5),
        );

        expect(
          find.byIcon(Icons.star_rounded),
          findsNothing,
        );

        expect(
          submitButton(tester).onPressed,
          isNull,
        );

        expect(
          find.text('0/500'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'does not allow submission with feedback alone',
      (tester) async {
        await pumpReviewEditor(tester);

        await enterFeedback(
          tester,
          'The service was completed successfully.',
        );

        expect(
          find.text('Select a rating'),
          findsOneWidget,
        );

        expect(
          submitButton(tester).onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'rejects empty and whitespace-only feedback',
      (tester) async {
        await pumpReviewEditor(tester);

        await selectRating(tester, 5);

        expect(
          find.text('5 / 5 - Excellent'),
          findsOneWidget,
        );

        expect(
          submitButton(tester).onPressed,
          isNull,
        );

        await enterFeedback(tester, '   ');

        expect(
          find.text('0/500'),
          findsOneWidget,
        );

        expect(
          submitButton(tester).onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'enables submission when rating and feedback are valid',
      (tester) async {
        await pumpReviewEditor(tester);

        await selectRating(tester, 4);

        await enterFeedback(
          tester,
          'Good service.',
        );

        expect(
          find.text('4 / 5 - Good'),
          findsOneWidget,
        );

        expect(
          find.byIcon(Icons.star_rounded),
          findsNWidgets(4),
        );

        expect(
          find.text('13/500'),
          findsOneWidget,
        );

        expect(
          submitButton(tester).onPressed,
          isNotNull,
        );

        await enterFeedback(tester, '');

        expect(
          submitButton(tester).onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'accepts feedback at the maximum length of 500 characters',
      (tester) async {
        await pumpReviewEditor(tester);

        await selectRating(tester, 3);

        final feedback = List.filled(500, 'a').join();

        await enterFeedback(tester, feedback);

        expect(
          find.text('500/500'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Feedback cannot exceed 500 characters.',
          ),
          findsNothing,
        );

        expect(
          submitButton(tester).onPressed,
          isNotNull,
        );
      },
    );

    testWidgets(
      'rejects oversized feedback and permits corrected feedback',
      (tester) async {
        await pumpReviewEditor(tester);

        await selectRating(tester, 5);

        final oversizedFeedback = List.filled(501, 'a').join();

        await enterFeedback(
          tester,
          oversizedFeedback,
        );

        expect(
          find.text('501/500'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Feedback cannot exceed 500 characters.',
          ),
          findsOneWidget,
        );

        expect(
          submitButton(tester).onPressed,
          isNull,
        );

        await enterFeedback(
          tester,
          'Excellent service.',
        );

        expect(
          find.text(
            'Feedback cannot exceed 500 characters.',
          ),
          findsNothing,
        );

        expect(
          submitButton(tester).onPressed,
          isNotNull,
        );
      },
    );
  });
}
