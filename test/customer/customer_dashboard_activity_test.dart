import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/main.dart';

void main() {
  MapEntry<String, RowData> job(
    String id,
    String status, {
    String title = 'Service request',
    String category = 'Plumbing',
  }) {
    return MapEntry<String, RowData>(
      id,
      {
        'status': status,
        'title': title,
        'category': category,
      },
    );
  }

  Future<void> pumpActivity(
    WidgetTester tester, {
    required List<MapEntry<String, RowData>> jobs,
    bool isFromCache = false,
    ValueChanged<String>? onOpenJob,
    VoidCallback? onViewAll,
    Size surfaceSize = const Size(800, 1600),
    double textScale = 1.0,
  }) async {
    await tester.binding.setSurfaceSize(surfaceSize);

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          );
        },
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: CustomerDashboardActivity(
              jobs: jobs,
              isFromCache: isFromCache,
              onOpenJob: onOpenJob ?? (_) {},
              onViewAll: onViewAll ?? () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Finder countFinder(String status) {
    return find.byKey(
      ValueKey('customer-activity-count-$status'),
    );
  }

  void expectCount(
    WidgetTester tester,
    String status,
    int count,
  ) {
    final finder = countFinder(status);

    expect(finder, findsOneWidget);

    expect(
      tester.widget<Text>(finder).data,
      count.toString(),
    );
  }

  group('Customer dashboard activity', () {
    testWidgets(
      'displays accurate counts for all active job statuses',
      (tester) async {
        await pumpActivity(
          tester,
          jobs: [
            job('open-1', 'open'),
            job('open-2', 'open'),
            job('booked-1', 'booked'),
            job('progress-1', 'in progress'),
            job('review-1', 'awaiting review'),
            job('review-2', 'awaiting review'),
            job('completed-1', 'completed'),
            job('unknown-1', 'unknown'),
          ],
        );

        expect(
          find.text('Your activity'),
          findsOneWidget,
        );

        expectCount(tester, 'open', 2);
        expectCount(tester, 'booked', 1);
        expectCount(tester, 'in progress', 1);
        expectCount(tester, 'awaiting review', 2);

        expect(
          find.text('Requires your attention'),
          findsOneWidget,
        );

        expect(
          find.text('You have 2 jobs awaiting your review.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays zero counts for confirmed empty activity',
      (tester) async {
        await pumpActivity(
          tester,
          jobs: [],
        );

        expectCount(tester, 'open', 0);
        expectCount(tester, 'booked', 0);
        expectCount(tester, 'in progress', 0);
        expectCount(tester, 'awaiting review', 0);

        expect(
          find.text('Requires your attention'),
          findsNothing,
        );

        expect(
          find.text('No requests in saved data'),
          findsNothing,
        );

        expect(
          find.text('Showing saved requests.'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'limits pending review previews and invokes navigation callbacks',
      (tester) async {
        String? openedJobId;
        int viewAllCount = 0;

        await pumpActivity(
          tester,
          jobs: [
            job(
              'review-1',
              'awaiting review',
              title: 'Plumbing repair',
            ),
            job(
              'review-2',
              'awaiting review',
              title: 'Electrical repair',
              category: 'Electrical',
            ),
            job(
              'review-3',
              'awaiting review',
              title: 'House painting',
              category: 'Painting',
            ),
            job(
              'booked-1',
              'booked',
              title: 'Garden maintenance',
              category: 'Gardening',
            ),
          ],
          onOpenJob: (id) {
            openedJobId = id;
          },
          onViewAll: () {
            viewAllCount++;
          },
        );

        expectCount(tester, 'awaiting review', 3);

        expect(
          find.text('Plumbing repair'),
          findsOneWidget,
        );

        expect(
          find.text('Electrical repair'),
          findsOneWidget,
        );

        expect(
          find.text('House painting'),
          findsNothing,
        );

        expect(
          find.text('Garden maintenance'),
          findsNothing,
        );

        expect(
          find.text('Showing 2 of 3 jobs awaiting review'),
          findsOneWidget,
        );

        final reviewTile = find.byKey(
          const ValueKey('customer-pending-review-review-1'),
        );

        await tester.ensureVisible(reviewTile);
        await tester.tap(reviewTile);
        await tester.pumpAndSettle();

        expect(openedJobId, 'review-1');

        final viewAllButton = find.text('View all jobs');

        expect(viewAllButton, findsOneWidget);

        await tester.ensureVisible(viewAllButton);
        await tester.tap(viewAllButton);
        await tester.pumpAndSettle();

        expect(viewAllCount, 1);
      },
    );

    testWidgets(
      'distinguishes empty cached data from confirmed empty activity',
      (tester) async {
        int viewAllCount = 0;

        await pumpActivity(
          tester,
          jobs: [],
          isFromCache: true,
          onViewAll: () {
            viewAllCount++;
          },
        );

        expect(
          find.text('No requests in saved data'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Connect to the internet to check your latest requests.',
          ),
          findsOneWidget,
        );

        expect(
          countFinder('open'),
          findsNothing,
        );

        expect(
          countFinder('awaiting review'),
          findsNothing,
        );

        expect(
          find.text('Requires your attention'),
          findsNothing,
        );

        final openJobsButton = find.text('Open my jobs');

        expect(openJobsButton, findsOneWidget);

        await tester.tap(openJobsButton);
        await tester.pumpAndSettle();

        expect(viewAllCount, 1);
      },
    );

    testWidgets(
      'labels cached activity and pending reviews correctly',
      (tester) async {
        await pumpActivity(
          tester,
          jobs: [
            job('open-1', 'open'),
            job(
              'review-1',
              'awaiting review',
              title: 'Completed plumbing work',
            ),
          ],
          isFromCache: true,
        );

        expect(
          find.text('Showing saved requests.'),
          findsOneWidget,
        );

        expectCount(tester, 'open', 1);
        expectCount(tester, 'booked', 0);
        expectCount(tester, 'in progress', 0);
        expectCount(tester, 'awaiting review', 1);

        expect(
          find.text(
            'Saved data shows 1 job awaiting your review.',
          ),
          findsOneWidget,
        );

        expect(
          find.text('Completed plumbing work'),
          findsOneWidget,
        );

        expect(
          find.text('No requests in saved data'),
          findsNothing,
        );

        expect(
          find.text('View all jobs'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'supports narrow screens and enlarged text without overflow',
      (tester) async {
        await pumpActivity(
          tester,
          jobs: [
            job('open-1', 'open'),
            job('booked-1', 'booked'),
            job('progress-1', 'in progress'),
            job(
              'review-1',
              'awaiting review',
              title: 'Completed plumbing service',
            ),
          ],
          surfaceSize: const Size(300, 1600),
          textScale: 1.6,
        );

        expectCount(tester, 'open', 1);
        expectCount(tester, 'booked', 1);
        expectCount(tester, 'in progress', 1);
        expectCount(tester, 'awaiting review', 1);

        final openPosition = tester.getTopLeft(
          countFinder('open'),
        );

        final bookedPosition = tester.getTopLeft(
          countFinder('booked'),
        );

        expect(
          openPosition.dx,
          closeTo(bookedPosition.dx, 0.1),
        );

        expect(
          bookedPosition.dy,
          greaterThan(openPosition.dy),
        );

        expect(
          find.text('Requires your attention'),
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
