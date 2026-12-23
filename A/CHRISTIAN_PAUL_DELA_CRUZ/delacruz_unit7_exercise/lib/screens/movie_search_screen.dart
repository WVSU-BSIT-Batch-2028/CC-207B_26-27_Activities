import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/media_apis.dart';
import '../models/movie.dart';
import '../widgets/state_message.dart';

class MovieSearchScreen extends StatefulWidget {
  const MovieSearchScreen({super.key});

  @override
  State<MovieSearchScreen> createState() => _MovieSearchScreenState();
}

class _MovieSearchScreenState extends State<MovieSearchScreen> {
  final _api = const OmdbApi();
  final _controller = TextEditingController();
  Timer? _debounce;
  Future<List<Movie>>? _results;
  String _query = '';

  void _search(String value) {
    _debounce?.cancel();
    _query = value.trim();
    if (_query.length < 3 || _api.key.isEmpty) {
      setState(() => _results = null);
      return;
    }
    final query = _query;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _results = _api.search(query));
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _copy(Movie movie) async {
    await Clipboard.setData(ClipboardData(text: movie.imdbId));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Copied ${movie.imdbId}')));
  }

  Widget _poster(Movie movie) {
    if (movie.posterUrl == null) {
      return const SizedBox(
        width: 52,
        height: 72,
        child: Icon(Icons.movie_outlined),
      );
    }
    return Image.network(
      movie.posterUrl!,
      width: 52,
      height: 72,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const SizedBox(
        width: 52,
        height: 72,
        child: Icon(Icons.movie_outlined),
      ),
    );
  }

  Widget _resultsBody() {
    if (_api.key.isEmpty) {
      return const StateMessage(
        icon: Icons.key_off,
        text:
            'OMDb API key is missing. Run with '
            '--dart-define=OMDB_KEY=your-key.',
      );
    }
    final future = _results;
    if (future == null) {
      return StateMessage(
        icon: Icons.search,
        text: _query.isEmpty
            ? 'Search OMDb for movies.'
            : 'Enter at least 3 characters to search.',
      );
    }
    return FutureBuilder<List<Movie>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const StateMessage(
            icon: Icons.hourglass_top,
            text: 'Searching movies...',
            showSpinner: true,
          );
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.wifi_off,
            text: snapshot.error.toString().replaceFirst('Exception: ', ''),
          );
        }
        final movies = snapshot.data ?? const <Movie>[];
        if (movies.isEmpty) {
          return const StateMessage(
            icon: Icons.search_off,
            text: 'Nothing found.',
          );
        }
        return ListView.separated(
          itemCount: movies.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return ListTile(
              leading: _poster(movie),
              title: Text(movie.title),
              subtitle: Text(movie.year),
              trailing: IconButton(
                tooltip: 'Copy IMDb ID',
                icon: const Icon(Icons.copy),
                onPressed: () => _copy(movie),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _controller,
          decoration: const InputDecoration(
            labelText: 'Search movies',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: _search,
        ),
      ),
      Expanded(child: _resultsBody()),
    ],
  );
}
