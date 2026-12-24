import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../models/pick.dart';
import '../services/api_exception.dart';
import '../services/pick_source.dart';
import 'pick_detail_screen.dart';

class PicksTab extends StatefulWidget {
  const PicksTab({super.key});

  @override
  State<PicksTab> createState() => _PicksTabState();
}

class _PicksTabState extends State<PicksTab>
    with AutomaticKeepAliveClientMixin {
  final PickSource _source = ContentfulPickSource();
  late Future<List<Pick>> _picks;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _picks = _source.fetchPicks();
  }

  Future<void> _reload() async {
    final next = _source.fetchPicks();
    setState(() {
      _picks = next;
    });
    try {
      await next;
    } catch (_) {
      // The FutureBuilder shows the error.
    }
  }

  // A scrollable message, so pull to refresh still works.
  Widget _message(String text) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [Text(text, textAlign: TextAlign.center)],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Lets you pull down with a mouse in Chrome.
    return ScrollConfiguration(
      behavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      child: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Pick>>(
          future: _picks,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              return _message(
                error is ApiException
                    ? error.message
                    : 'No connection. Pull down to try again.',
              );
            }
            final picks = snapshot.data!;
            if (picks.isEmpty) {
              return _message('No picks yet. Pull down to refresh.');
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: picks.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final pick = picks[index];
                return ListTile(
                  leading: Icon(pick.isMovie ? Icons.movie : Icons.menu_book),
                  title: Text(pick.title),
                  subtitle: Text(pick.note),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PickDetailScreen(pick: pick),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
