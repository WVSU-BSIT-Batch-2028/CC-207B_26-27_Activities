import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../data/omdb_api.dart';
import '../models/movie.dart';
import '../widgets/state_message.dart';

/// Searches OMDb. Needs a free key, so without one the tab explains how to
/// pass it instead of searching.
class MoviesTab extends StatefulWidget {
  const MoviesTab({super.key, required this.client});

  final http.Client client;

  @override
  State<MoviesTab> createState() => _MoviesTabState();
}

class _MoviesTabState extends State<MoviesTab> {
  late final OmdbApi _api = OmdbApi(widget.client);

  Timer? _debounce;
  Future<List<Movie>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final query = text.trim();
      if (query.length < 3) return;
      setState(() {
        _results = _api.search(query);
      });
    });
  }

  Future<void> _copyId(Movie movie) async {
    var copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: movie.imdbId));
    } catch (_) {
      copied = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          copied
              ? 'Copied ${movie.imdbId} to the clipboard'
              : 'Could not copy. The id is ${movie.imdbId}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Nothing to search with, so say what to do instead of failing later.
    if (!hasOmdbKey) {
      return const StateMessage(
        icon: Icons.key_off,
        text:
            'No OMDb key.\n\nGet a free one at omdbapi.com/apikey.aspx, then '
            'run the app with:\n\n'
            'flutter run --dart-define=OMDB_KEY=your-key',
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search movies (3 letters or more)',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(child: _buildResults()),
      ],
    );
  }

  Widget _buildResults() {
    if (_results == null) {
      return const StateMessage(
        icon: Icons.movie_outlined,
        text: 'Type at least 3 letters to search OMDb.',
      );
    }
    return FutureBuilder<List<Movie>>(
      future: _results,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const StateMessage(
            icon: Icons.hourglass_empty,
            text: 'Searching OMDb...',
            showSpinner: true,
          );
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.error_outline,
            text: '${snapshot.error}',
          );
        }
        final movies = snapshot.data ?? const [];
        if (movies.isEmpty) {
          return const StateMessage(
            icon: Icons.search_off,
            text: 'Nothing found. Try another title.',
          );
        }
        return ListView.separated(
          itemCount: movies.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return ListTile(
              leading: Thumbnail(
                url: movie.posterUrl,
                fallbackIcon: Icons.movie,
              ),
              title: Text(movie.title),
              subtitle: Text(movie.year),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                tooltip: 'Copy id',
                onPressed: () => _copyId(movie),
              ),
            );
          },
        );
      },
    );
  }
}
