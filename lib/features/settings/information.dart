python3 - <<'PY'
from pathlib import Path
import re
import textwrap
import subprocess

relative = "lib/features/settings/information.dart"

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

if original.strip() != current.strip():
    raise SystemExit(
        "STOP: Local information.dart differs from the RAR."
    )

start = original.index(
    "class HelpCenter extends StatelessWidget"
)

end = original.index(
    "Widget _settingsPageIntro(",
    start,
)

old_help = original[start:end]

questions = list(re.finditer(
    r"^([ ]+)question\(\n(.*?)^\1\),\n",
    old_help,
    re.MULTILINE | re.DOTALL,
))

if len(questions) != 16:
    raise SystemExit("STOP: Expected 16 original FAQ entries.")

def entries(items):
    return "\n".join(
        "    (\n"
        + textwrap.indent(
            textwrap.dedent(item.group(2)).rstrip(),
            "      ",
        )
        + "\n    ),"
        for item in items
    )

card_start = old_help.index("  Widget question(")
card_end = old_help.index(
    "  @override\n  Widget build(",
    card_start,
)

original_card = old_help[card_start:card_end]

new_help = r"""
enum _HelpTopic { all, guidance, account }

class HelpCenter extends StatefulWidget {
  final bool provider;

  const HelpCenter({
    required this.provider,
    super.key,
  });

  @override
  State<HelpCenter> createState() => _HelpCenterState();
}

class _HelpCenterState extends State<HelpCenter> {
  final searchController = TextEditingController();

  String search = '';
  _HelpTopic topic = _HelpTopic.all;

  static const commonQuestions = <(String, String)>[
{{COMMON}}
  ];

  static const customerQuestions = <(String, String)>[
{{CUSTOMER}}
  ];

  static const providerQuestions = <(String, String)>[
{{PROVIDER}}
  ];

  static const accountQuestions = <(String, String)>[
{{ACCOUNT}}
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool get hasFilters =>
      search.trim().isNotEmpty || topic != _HelpTopic.all;

  bool matchesQuestion((String, String) entry) {
    final term = search.trim().toLowerCase();

    if (term.isEmpty) return true;

    final searchable =
        '${entry.$1} ${entry.$2}'.toLowerCase();

    return searchable.contains(term);
  }

  void clearFilters() {
    searchController.clear();

    setState(() {
      search = '';
      topic = _HelpTopic.all;
    });
  }

  Widget topicOption(
    String label,
    _HelpTopic value,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: topic == value,
      onSelected: (_) {
        setState(() => topic = value);
      },
    );
  }

  Widget emptyResults(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: colors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No matching questions',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Try a different search or clear the '
              'selected topic filters.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: clearFilters,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }

{{ORIGINAL_CARD}}
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final guidance = <(String, String)>[
      ...commonQuestions,
      if (widget.provider)
        ...providerQuestions
      else
        ...customerQuestions,
    ];

    final visibleGuidance = topic == _HelpTopic.account
        ? <(String, String)>[]
        : guidance.where(matchesQuestion).toList();

    final visibleAccount = topic == _HelpTopic.guidance
        ? <(String, String)>[]
        : accountQuestions.where(matchesQuestion).toList();

    final total = guidance.length + accountQuestions.length;

    final matching =
        visibleGuidance.length + visibleAccount.length;

    return page('Help and support', [
      _settingsPageIntro(
        context,
        label: 'SERVORA HELP CENTRE',
        title: 'How can we help you?',
        description: 'Explore common questions about your account, '
            'service activity and application features.',
        icon: Icons.support_agent,
      ),
      TextField(
        controller: searchController,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: 'Search help centre',
          hintText: 'Search questions and answers',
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
        onChanged: (value) {
          setState(() => search = value);
        },
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          topicOption(
            'All topics',
            _HelpTopic.all,
          ),
          topicOption(
            'Service guidance',
            _HelpTopic.guidance,
          ),
          topicOption(
            'Account and support',
            _HelpTopic.account,
          ),
        ],
      ),
      if (hasFilters)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: clearFilters,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Clear filters'),
          ),
        ),
      Semantics(
        liveRegion: true,
        child: Text(
          'Showing $matching of $total questions',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      if (matching == 0)
        emptyResults(context)
      else ...[
        const Text(
          'Select a question to view its answer.',
        ),
        if (visibleGuidance.isNotEmpty) ...[
          Text(
            widget.provider
                ? 'Provider guidance'
                : 'Customer guidance',
            style: theme.textTheme.titleLarge,
          ),
          for (final entry in visibleGuidance)
            question(entry.$1, entry.$2),
        ],
        if (visibleAccount.isNotEmpty) ...[
          Text(
            'Account and troubleshooting',
            style: theme.textTheme.titleLarge,
          ),
          for (final entry in visibleAccount)
            question(entry.$1, entry.$2),
        ],
      ],
      OutlinedButton.icon(
        onPressed: () => go(
          context,
          const PrivacyCenter(),
        ),
        icon: const Icon(Icons.privacy_tip_outlined),
        label: const Text('Visit privacy centre'),
      ),
    ]);
  }
}
"""

new_help = (
    new_help
    .replace("{{COMMON}}", entries(questions[:1]))
    .replace("{{CUSTOMER}}", entries(questions[1:5]))
    .replace("{{PROVIDER}}", entries(questions[5:11]))
    .replace("{{ACCOUNT}}", entries(questions[11:]))
    .replace("{{ORIGINAL_CARD}}", original_card.rstrip() + "\n")
)

updated = (
    original[:start]
    + new_help.strip()
    + "\n\n"
    + original[end:]
)

subprocess.run(
    ["pbcopy"],
    input=updated.encode("utf-8"),
    check=True,
)

print("SUCCESS: Complete corrected information.dart copied.")
print("All 16 original FAQ entries preserved.")
print("Original lines:", len(original.splitlines()))
print("Updated lines:", len(updated.splitlines()))
print("No repository files modified.")
PY