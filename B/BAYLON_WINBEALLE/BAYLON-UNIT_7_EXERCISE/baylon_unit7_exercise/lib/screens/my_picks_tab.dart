import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../data/pick_source.dart';
import '../models/pick.dart';
import '../widgets/state_message.dart';
import 'pick_detail_screen.dart';

/// The books and movies I recommend, written in the CMS.
class MyPicksTab extends StatefulWidget {
  const MyPicksTab({super.key, required this.client, required this.source});

  final http.Client client;
  final PickSource? source;

  @override
  State<MyPicksTab> createState() => _MyPicksTabState();
}

class _MyPicksTabState extends State<MyPicksTab> {
  Future<List<Pick>>? _picks;

  @override
  void initState() {
    super.initState();
    // The request starts here, not in build(), so it is sent once instead
    // of on every rebuild. No setState: the first build has not run yet.
    final source = widget.source;
    if (source != null) _picks = source.fetchPicks();
  }

  /// Used by the "Try again" button after an error.
  void _load() {
    final source = widget.source;
    if (source == null) return;
    setState(() {
      _picks = source.fetchPicks();
    });
  }

  /// Pull to refresh: a brand new request, so a note changed in the CMS
  /// shows up without restarting the app.
  Future<void> _refresh() async {
    final source = widget.source;
    if (source == null) return;
    final future = source.fetchPicks();
    setState(() {
      _picks = future;
    });
    try {
      await future;
    } catch (_) {
      // The FutureBuilder shows the error; this just ends the spinner.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.source == null) {
      return const StateMessage(
        icon: Icons.cloud_off,
        text:
            'No CMS configured.\n\nRun the app with:\n\n'
            'flutter run --dart-define=CMS_SPACE=your-space-id '
            '--dart-define=CMS_TOKEN=your-delivery-token',
      );
    }
    return FutureBuilder<List<Pick>>(
      future: _picks,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const StateMessage(
            icon: Icons.hourglass_empty,
            text: 'Loading your picks...',
            showSpinner: true,
          );
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.error_outline,
            text: '${snapshot.error}',
            action: FilledButton(
              onPressed: _load,
              child: const Text('Try again'),
            ),
          );
        }
        final picks = snapshot.data ?? const [];
        if (picks.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              children: const [
                SizedBox(height: 120),
                StateMessage(
                  icon: Icons.bookmark_border,
                  text: 'No picks yet. Publish some in your CMS, then pull '
                      'down to refresh.',
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            itemCount: picks.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final pick = picks[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Icon(pick.isBook ? Icons.menu_book : Icons.movie),
                ),
                title: Text(pick.title),
                subtitle: Text(
                  pick.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => PickDetailScreen(
                      pick: pick,
                      client: widget.client,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
