import 'package:flutter/material.dart';

import '../data/pick_source.dart';
import '../models/pick.dart';
import '../widgets/state_message.dart';
import 'pick_detail_screen.dart';

class MyPicksScreen extends StatefulWidget {
  const MyPicksScreen({super.key, required this.source});

  final PickSource source;

  @override
  State<MyPicksScreen> createState() => _MyPicksScreenState();
}

class _MyPicksScreenState extends State<MyPicksScreen> {
  late Future<List<Pick>> _picks;

  @override
  void initState() {
    super.initState();
    _picks = widget.source.fetchPicks();
  }

  Future<void> _refresh() async {
    final next = widget.source.fetchPicks();
    setState(() {
      _picks = next;
    });
    await next.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', '')),
            ),
          );
      },
    );
  }

  Widget _scrollMessage(Widget message) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [SizedBox(height: 240, child: message)],
  );

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _refresh,
    child: FutureBuilder<List<Pick>>(
      future: _picks,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _scrollMessage(
            const StateMessage(
              icon: Icons.hourglass_top,
              text: 'Loading picks...',
              showSpinner: true,
            ),
          );
        }
        if (snapshot.hasError) {
          return _scrollMessage(
            StateMessage(
              icon: Icons.wifi_off,
              text: snapshot.error.toString().replaceFirst('Exception: ', ''),
              action: FilledButton(
                onPressed: _refresh,
                child: const Text('Try again'),
              ),
            ),
          );
        }
        final picks = snapshot.data ?? const <Pick>[];
        if (picks.isEmpty) {
          return _scrollMessage(
            const StateMessage(
              icon: Icons.bookmark_border,
              text: 'No picks yet.',
            ),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: picks.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final pick = picks[index];
            return ListTile(
              leading: Icon(
                pick.kind == PickKind.book
                    ? Icons.menu_book_outlined
                    : Icons.movie_outlined,
              ),
              title: Text(pick.title),
              subtitle: Text(pick.note),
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
  );
}
