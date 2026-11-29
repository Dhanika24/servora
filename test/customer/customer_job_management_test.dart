import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/main.dart';

void main() {
  const cacheWarning =
      'Showing saved job details. Status and available actions '
      'may have changed.';

  Future<void> pumpGuidance(
    WidgetTester tester, {
    required String status,
    bool isFromCache = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CustomerJobStatusGuidance(
              status: status,
              isFromCache: isFromCache,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> pumpRating(
    WidgetTester tester,
    Object? stars,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JobReviewRating(
            stars: stars,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  void expectGuidance({
    required String title,
    required String message,
    required IconData icon,
  }) {
    expect(
      find.text('Your next step'),
      findsOneWidget,
    );

    expect(
      find.text(title),
      findsOneWidget,
    );

    expect(
      find.text(message),
      findsOneWidget,
    );

    expect(
      find.byIcon(icon),
      findsOneWidget,
    );
  }

  group('Customer job lifecycle guidance', () {
    testWidgets(
      'displays correct guidance for an open service request',
      (tester) async {
        await pumpGuidance(
          tester,
          status: 'open',
        );

        expectGuidance(
          title: 'Review incoming quotations',
          message: 'Compare available quotations before choosing a provider.',
          icon: Icons.request_quote_outlined,
        );

        expect(
          find.text(cacheWarning),
          findsNothing,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    testWidgets(
      'displays correct guidance for a booked service request',
      (tester) async {
        await pumpGuidance(
          tester,
          status: 'booked',
        );

        expectGuidance(
          title: 'Booking confirmed',
          message:
              'Wait for your provider to start the job. Contact them if needed.',
          icon: Icons.handshake_outlined,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    testWidgets(
      'displays correct guidance for a job in progress',
      (tester) async {
        await pumpGuidance(
          tester,
          status: 'in progress',
        );

        expectGuidance(
          title: 'Track your service',
          message:
              'Your provider is working on the request. Check the timeline for updates.',
          icon: Icons.schedule_rounded,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    testWidgets(
      'displays correct guidance for a job awaiting review',
      (tester) async {
        await pumpGuidance(
          tester,
          status: 'awaiting review',
        );

        expectGuidance(
          title: 'Review the completed work',
          message:
              'Check the work summary and any result photograph before using '
              'Confirm and review.',
          icon: Icons.rate_review_outlined,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    testWidgets(
      'displays correct guidance for a completed job',
      (tester) async {
        await pumpGuidance(
          tester,
          status: 'completed',
        );

        expectGuidance(
          title: 'Service completed',
          message:
              'You can view your completed work summary and submitted review below.',
          icon: Icons.check_circle_outline,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    testWidgets(
      'handles unknown and empty job statuses safely',
      (tester) async {
        const invalidStatuses = [
          '',
          'unknown',
          'cancelled',
          'null',
          'unsupported status',
        ];

        for (final status in invalidStatuses) {
          await pumpGuidance(
            tester,
            status: status,
          );

          expectGuidance(
            title: 'Job status unavailable',
            message:
                'The current stage could not be determined. Check again for updates.',
            icon: Icons.info_outline,
          );

          expect(
            tester.takeException(),
            isNull,
          );
        }
      },
    );

    testWidgets(
      'displays a warning when showing cached job information',
      (tester) async {
        await pumpGuidance(
          tester,
          status: 'booked',
          isFromCache: true,
        );

        expect(
          find.text(cacheWarning),
          findsOneWidget,
        );

        expect(
          find.text('Booking confirmed'),
          findsOneWidget,
        );

        expect(
          find.text('Your next step'),
          findsOneWidget,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    testWidgets(
      'removes the cache warning when server-backed data is displayed',
      (tester) async {
        await pumpGuidance(
          tester,
          status: 'booked',
          isFromCache: true,
        );

        expect(
          find.text(cacheWarning),
          findsOneWidget,
        );

        await pumpGuidance(
          tester,
          status: 'in progress',
          isFromCache: false,
        );

        expect(
          find.text(cacheWarning),
          findsNothing,
        );

        expect(
          find.text('Track your service'),
          findsOneWidget,
        );

        expect(
          find.text('Booking confirmed'),
          findsNothing,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );
  });

  group('Completed job customer ratings', () {
    testWidgets(
      'renders valid whole-number ratings from one to five',
      (tester) async {
        for (var rating = 1; rating <= 5; rating++) {
          await pumpRating(
            tester,
            rating,
          );

          expect(
            find.byIcon(Icons.star),
            findsNWidgets(rating),
          );

          expect(
            find.byIcon(Icons.star_border),
            findsNWidgets(5 - rating),
          );

          expect(
            find.text('$rating/5'),
            findsOneWidget,
          );

          expect(
            find.text('Rating unavailable.'),
            findsNothing,
          );

          expect(
            tester.takeException(),
            isNull,
          );
        }

        await pumpRating(
          tester,
          4.0,
        );

        expect(
          find.byIcon(Icons.star),
          findsNWidgets(4),
        );

        expect(
          find.byIcon(Icons.star_border),
          findsOneWidget,
        );

        expect(
          find.text('4/5'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'handles missing and malformed stored ratings safely',
      (tester) async {
        final invalidRatings = <Object?>[
          null,
          '',
          'invalid',
          '5',
          true,
          false,
          <String, dynamic>{},
          <Object>[],
        ];

        for (final rating in invalidRatings) {
          await pumpRating(
            tester,
            rating,
          );

          expect(
            find.text('Rating unavailable.'),
            findsOneWidget,
          );

          expect(
            find.byIcon(Icons.star),
            findsNothing,
          );

          expect(
            find.byIcon(Icons.star_border),
            findsNothing,
          );

          expect(
            tester.takeException(),
            isNull,
          );
        }
      },
    );

    testWidgets(
      'rejects fractional out-of-range and non-finite ratings',
      (tester) async {
        const invalidRatings = <num>[
          -5,
          -1,
          0,
          0.99,
          1.5,
          3.5,
          4.99,
          5.01,
          6,
          100,
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ];

        for (final rating in invalidRatings) {
          await pumpRating(
            tester,
            rating,
          );

          expect(
            find.text('Rating unavailable.'),
            findsOneWidget,
          );

          expect(
            find.byIcon(Icons.star),
            findsNothing,
          );

          expect(
            find.byIcon(Icons.star_border),
            findsNothing,
          );

          expect(
            tester.takeException(),
            isNull,
          );
        }
      },
    );
  });

  group('Job management responsive layout', () {
    testWidgets(
      'renders guidance and ratings on a narrow screen with large text',
      (tester) async {
        await tester.binding.setSurfaceSize(
          const Size(300, 900),
        );

        addTearDown(() async {
          await tester.binding.setSurfaceSize(null);
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(1.6),
                  ),
                  child: const Scaffold(
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CustomerJobStatusGuidance(
                            status: 'awaiting review',
                            isFromCache: true,
                          ),
                          SizedBox(height: 16),
                          JobReviewRating(
                            stars: 5,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Your next step'),
          findsOneWidget,
        );

        expect(
          find.text('Review the completed work'),
          findsOneWidget,
        );

        expect(
          find.text(cacheWarning),
          findsOneWidget,
        );

        expect(
          find.byIcon(Icons.star),
          findsNWidgets(5),
        );

        expect(
          find.text('5/5'),
          findsOneWidget,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );
  });
}
