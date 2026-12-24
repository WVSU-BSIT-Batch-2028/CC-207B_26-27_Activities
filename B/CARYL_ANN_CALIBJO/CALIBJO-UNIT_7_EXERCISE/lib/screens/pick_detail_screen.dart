import 'package:flutter/material.dart';

import '../models/pick.dart';
import '../services/api_exception.dart';
import '../services/pick_details_api.dart';

class PickDetailScreen extends StatefulWidget {
  const PickDetailScreen({super.key, required this.pick});

  final Pick pick;

  @override
  State<PickDetailScreen> createState() => _PickDetailScreenState();
}

class _PickDetailScreenState extends State<PickDetailScreen> {
  late final Future<PickDetails> _details;

  @override
  void initState() {
    super.initState();
    _details = PickDetailsApi().fetch(widget.pick);
  }

  @override
  Widget build(BuildContext context) {
    final pick = widget.pick;
    return Scaffold(
      appBar: AppBar(title: Text(pick.title)),
      body: FutureBuilder<PickDetails>(
        future: _details,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Center(
              child: Text(
                error is ApiException
                    ? error.message
                    : 'No connection. Go back and try again.',
              ),
            );
          }
          final details = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SizedBox(
                height: 260,
                child: details.imageUrl == null
                    ? const Icon(Icons.image_not_supported, size: 80)
                    : Image.network(
                        details.imageUrl!,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.image_not_supported, size: 80),
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                pick.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                [
                  pick.isMovie ? 'Movie' : 'Book',
                  if (details.year != null) details.year!,
                ].join(' · '),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.format_quote),
                  title: const Text('Why I recommend it'),
                  subtitle: Text(pick.note),
                ),
              ),
              const SizedBox(height: 12),
              Text(details.summary),
            ],
          );
        },
      ),
    );
  }
}
