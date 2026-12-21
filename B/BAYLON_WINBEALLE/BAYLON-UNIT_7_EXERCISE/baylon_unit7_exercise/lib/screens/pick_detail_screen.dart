import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../data/api.dart';
import '../data/omdb_api.dart';
import '../data/open_library_api.dart';
import '../models/pick.dart';
import '../widgets/state_message.dart';

/// What the screen shows, whichever API it came from.
class _Details {
  const _Details({
    required this.title,
    required this.summary,
    this.imageUrl,
    this.subtitle,
  });

  final String title;
  final String summary;
  final String? imageUrl;
  final String? subtitle;
}

/// The CMS only stores the id and the note. Everything else is fetched
/// from the right API when the pick is opened.
class PickDetailScreen extends StatefulWidget {
  const PickDetailScreen({
    super.key,
    required this.pick,
    required this.client,
  });

  final Pick pick;
  final http.Client client;

  @override
  State<PickDetailScreen> createState() => _PickDetailScreenState();
}

class _PickDetailScreenState extends State<PickDetailScreen> {
  late Future<_Details> _details;

  @override
  void initState() {
    super.initState();
    _details = _load();
  }

  Future<_Details> _load() async {
    if (widget.pick.isBook) {
      final book = await OpenLibraryApi(
        widget.client,
      ).details(widget.pick.externalId);
      return _Details(
        title: book.title,
        summary: book.description,
        imageUrl: book.imageUrl,
      );
    }
    if (!hasOmdbKey) {
      throw const ApiException(
        'This pick is a movie, so it needs an OMDb key. Run the app with '
        '--dart-define=OMDB_KEY=your-key',
      );
    }
    final movie = await OmdbApi(
      widget.client,
    ).details(widget.pick.externalId);
    return _Details(
      title: movie.title,
      summary: movie.plot,
      imageUrl: movie.imageUrl,
      subtitle: movie.year,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pick.title)),
      body: FutureBuilder<_Details>(
        future: _details,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const StateMessage(
              icon: Icons.hourglass_empty,
              text: 'Loading the details...',
              showSpinner: true,
            );
          }
          if (snapshot.hasError) {
            return StateMessage(
              icon: Icons.error_outline,
              text: '${snapshot.error}',
              action: FilledButton(
                onPressed: () => setState(() => _details = _load()),
                child: const Text('Try again'),
              ),
            );
          }
          final details = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Thumbnail(
                  url: details.imageUrl,
                  fallbackIcon: widget.pick.isBook
                      ? Icons.menu_book
                      : Icons.movie,
                  width: 160,
                  height: 240,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                details.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (details.subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  details.subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.format_quote, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Why I recommend it',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(widget.pick.note),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Summary', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(details.summary),
            ],
          );
        },
      ),
    );
  }
}
