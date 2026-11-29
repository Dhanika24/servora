python3 - <<'PY'
from pathlib import Path
import subprocess

relative = "lib/features/portfolio/portfolio.dart"

source = (
    Path.home()
    / "Downloads/servora send file/servora send file"
    / relative
)

destination = (
    Path.home()
    / "IdeaProjects/servora"
    / relative
)

original = source.read_text(encoding="utf-8")
current = destination.read_text(encoding="utf-8")

if original != current:
    raise SystemExit(
        "STOP: Local portfolio differs from the RAR. "
        "Review differences before replacing."
    )

old = """            rows(
              ref.collection('work'),
              (workId, work) => workCard(
                context,
                work,
              ),
            ),"""

new = """            _PortfolioWorkList(
              key: ValueKey((userId, id)),
              query: ref.collection('work'),
              userId: userId,
              workCard: workCard,
            ),"""

if original.count(old) != 1:
    raise SystemExit("STOP: Expected portfolio section not found.")

helper = r"""
class _PortfolioWorkList extends StatefulWidget {
  final Query<RowData> query;
  final String userId;
  final Widget Function(BuildContext, RowData) workCard;

  const _PortfolioWorkList({
    required this.query,
    required this.userId,
    required this.workCard,
    super.key,
  });

  @override
  State<_PortfolioWorkList> createState() => _PortfolioWorkListState();
}

class _PortfolioWorkListState extends State<_PortfolioWorkList> {
  final searchController = TextEditingController();

  String search = '';
  bool photosOnly = false;
  bool highRatedOnly = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool get hasFilters =>
      search.trim().isNotEmpty || photosOnly || highRatedOnly;

  void clearFilters() {
    searchController.clear();
    setState(() {
      search = '';
      photosOnly = false;
      highRatedOnly = false;
    });
  }

  bool matches(RowData work) {
    final term = search.trim().toLowerCase();

    final searchable = [
      work['title'],
      work['summary'],
      work['feedback'],
    ].whereType<String>().join(' ').toLowerCase();

    if (term.isNotEmpty && !searchable.contains(term)) {
      return false;
    }

    final result = work['result'];

    if (photosOnly &&
        (result is! String ||
            !RegExp(r'^jobs/[^/]+/images/result$').hasMatch(result))) {
      return false;
    }

    final stars = work['stars'];

    if (highRatedOnly &&
        (stars is! num || !stars.isFinite || stars < 4 || stars > 5)) {
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return _ServoraQueryListener(
      query: widget.query,
      userId: widget.userId,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _servoraInlineState(
            context,
            title: 'Portfolio unavailable',
            description: 'Unable to load completed work. Check your '
                'connection or reopen this page.',
            icon: Icons.cloud_off_outlined,
            error: true,
          );
        }

        if (!snapshot.hasData) {
          return const LinearProgressIndicator(
            semanticsLabel: 'Loading work portfolio',
          );
        }

        final documents = snapshot.data!.docs;

        if (documents.isEmpty) {
          return _servoraInlineState(
            context,
            title: 'No completed work yet',
            description: 'Completed and reviewed services will appear here.',
            icon: Icons.photo_library_outlined,
          );
        }

        final visible = documents
            .where((document) => matches(document.data()))
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Search completed work',
                hintText: 'Service, summary or review',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: search.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          searchController.clear();
                          setState(() => search = '');
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Shared photo'),
                  selected: photosOnly,
                  onSelected: (value) =>
                      setState(() => photosOnly = value),
                ),
                FilterChip(
                  label: const Text('4+ stars'),
                  selected: highRatedOnly,
                  onSelected: (value) =>
                      setState(() => highRatedOnly = value),
                ),
                if (hasFilters)
                  TextButton(
                    onPressed: clearFilters,
                    child: const Text('Clear filters'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                'Showing ${visible.length} of ${documents.length} completed services',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 12),
            if (visible.isEmpty)
              _servoraInlineState(
                context,
                title: 'No matching work',
                description: 'Try a different search or clear the filters.',
                icon: Icons.search_off,
              )
            else
              for (final document in visible)
                KeyedSubtree(
                  key: ValueKey(document.id),
                  child: widget.workCard(context, document.data()),
                ),
          ],
        );
      },
    );
  }
}
"""

updated = original.replace(old, new, 1).rstrip() + "\n\n" + helper.strip() + "\n"

subprocess.run(
    ["pbcopy"],
    input=updated.encode("utf-8"),
    check=True,
)

print("SUCCESS: Complete corrected portfolio.dart copied to clipboard.")
print("Original lines:", len(original.splitlines()))
print("Updated lines:", len(updated.splitlines()))
print("No repository files modified.")
PY