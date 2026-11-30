import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/main.dart';

void main() {
  Future<void> pumpEmptyState(
    WidgetTester tester, {
    required bool hasJobs,
    required bool isFromCache,
    required VoidCallback onClearFilters,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerJobHistoryEmptyState(
            hasJobs: hasJobs,
            isFromCache: isFromCache,
            onClearFilters: onClearFilters,
          ),
        ),
      ),
    );
  }

  group('Customer job history empty state', () {
    testWidgets(
      'shows an appropriate message when the customer has no jobs',
      (tester) async {
        await pumpEmptyState(
          tester,
          hasJobs: false,
          isFromCache: false,
          onClearFilters: () {},
        );

        expect(
          find.text('No service requests yet'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Your service requests will appear here once you create them.',
          ),
          findsOneWidget,
        );

        expect(
          find.text('Clear filters'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'shows filter guidance when no jobs match',
      (tester) async {
        await pumpEmptyState(
          tester,
          hasJobs: true,
          isFromCache: false,
          onClearFilters: () {},
        );

        expect(
          find.text('No matching jobs found'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Try a different search or clear your filters.',
          ),
          findsOneWidget,
        );

        expect(
          find.text('Clear filters'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'invokes the reset callback when clear filters is pressed',
      (tester) async {
        int resetCount = 0;

        await pumpEmptyState(
          tester,
          hasJobs: true,
          isFromCache: false,
          onClearFilters: () {
            resetCount++;
          },
        );

        expect(resetCount, 0);

        await tester.tap(find.text('Clear filters'));
        await tester.pump();

        expect(resetCount, 1);
      },
    );

    testWidgets(
      'distinguishes cached empty data from confirmed empty history',
      (tester) async {
        await pumpEmptyState(
          tester,
          hasJobs: false,
          isFromCache: true,
          onClearFilters: () {},
        );

        expect(
          find.text('No requests in saved data'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Connect to the internet to check for your latest requests.',
          ),
          findsOneWidget,
        );

        expect(
          find.text('No service requests yet'),
          findsNothing,
        );

        expect(
          find.text('Clear filters'),
          findsNothing,
        );
      },
    );
  });
}
