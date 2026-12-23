import 'package:flutter/material.dart';

import '../data/media_apis.dart';
import '../models/pick.dart';
import '../widgets/state_message.dart';

class _MediaDetails {
  const _MediaDetails({
    required this.title,
    required this.summary,
    this.imageUrl,
  });

  final String title;
  final String summary;
  final String? imageUrl;
}

class PickDetailScreen extends StatefulWidget {
  const PickDetailScreen({super.key, required this.pick});

  final Pick pick;

  @override
  State<PickDetailScreen> createState() => _PickDetailScreenState();
}

class _PickDetailScreenState extends State<PickDetailScreen> {
  late final Future<_MediaDetails> _details;

  @override
  void initState() {
    super.initState();
    _details = _loadDetails();
  }

  Future<_MediaDetails> _loadDetails() async {
    if (widget.pick.kind == PickKind.book) {
      final work = await const OpenLibraryApi().fetchWork(
        widget.pick.externalId,
      );
      return _MediaDetails(
        title: work.title,
        summary: work.description,
        imageUrl: work.coverId == null
            ? null
            : 'https://covers.openlibrary.org/b/id/${work.coverId}-L.jpg',
      );
    }
    final movie = await const OmdbApi().fetchById(widget.pick.externalId);
    return _MediaDetails(
      title: movie.title,
      summary: movie.plot,
      imageUrl: movie.posterUrl,
    );
  }

  Widget _mediaImage(String? url) {
    if (url == null) return const Icon(Icons.image_not_supported_outlined);
    return Image.network(
      url,
      height: 280,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          const Icon(Icons.image_not_supported_outlined, size: 72),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pick details')),
    body: FutureBuilder<_MediaDetails>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const StateMessage(
            icon: Icons.hourglass_top,
            text: 'Loading details...',
            showSpinner: true,
          );
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.wifi_off,
            text: snapshot.error.toString().replaceFirst('Exception: ', ''),
          );
        }
        final detail = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SizedBox(
              height: 280,
              child: Center(child: _mediaImage(detail.imageUrl)),
            ),
            const SizedBox(height: 16),
            Text(
              detail.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Text('Your note', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(widget.pick.note),
            const SizedBox(height: 20),
            Text('Summary', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              detail.summary.isEmpty ? 'No summary available.' : detail.summary,
            ),
          ],
        );
      },
    ),
  );
}
