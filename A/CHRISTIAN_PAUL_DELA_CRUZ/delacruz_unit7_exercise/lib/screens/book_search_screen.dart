import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/media_apis.dart';
import '../models/book.dart';
import '../widgets/state_message.dart';

class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final _api = const OpenLibraryApi();
  final _controller = TextEditingController();
  Timer? _debounce;
  Future<List<Book>>? _results;
  String _query = '';

  void _search(String value) {
    _debounce?.cancel();
    _query = value.trim();
    if (_query.length < 3) {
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

  Future<void> _copy(Book book) async {
    await Clipboard.setData(ClipboardData(text: book.workId));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Copied ${book.workId}')));
  }

  Widget _cover(Book book) {
    if (book.coverId == null) {
      return const SizedBox(
        width: 52,
        height: 72,
        child: Icon(Icons.menu_book_outlined),
      );
    }
    return Image.network(
      'https://covers.openlibrary.org/b/id/${book.coverId}-M.jpg',
      width: 52,
      height: 72,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const SizedBox(
        width: 52,
        height: 72,
        child: Icon(Icons.menu_book_outlined),
      ),
    );
  }

  Widget _resultsBody() {
    final future = _results;
    if (future == null) {
      return StateMessage(
        icon: Icons.search,
        text: _query.isEmpty
            ? 'Search Open Library for books.'
            : 'Enter at least 3 characters to search.',
      );
    }
    return FutureBuilder<List<Book>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const StateMessage(
            icon: Icons.hourglass_top,
            text: 'Searching books...',
            showSpinner: true,
          );
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.wifi_off,
            text: snapshot.error.toString().replaceFirst('Exception: ', ''),
          );
        }
        final books = snapshot.data ?? const <Book>[];
        if (books.isEmpty) {
          return const StateMessage(
            icon: Icons.search_off,
            text: 'Nothing found.',
          );
        }
        return ListView.separated(
          itemCount: books.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final book = books[index];
            final details = [
              if (book.author != null) book.author!,
              if (book.firstPublishYear != null)
                book.firstPublishYear.toString(),
            ].join(' · ');
            return ListTile(
              leading: _cover(book),
              title: Text(book.title),
              subtitle: details.isEmpty ? null : Text(details),
              trailing: IconButton(
                tooltip: 'Copy work ID',
                icon: const Icon(Icons.copy),
                onPressed: () => _copy(book),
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
            labelText: 'Search books',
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
