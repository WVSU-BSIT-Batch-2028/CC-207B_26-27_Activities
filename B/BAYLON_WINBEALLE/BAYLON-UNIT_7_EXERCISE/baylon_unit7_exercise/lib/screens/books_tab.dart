import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../data/open_library_api.dart';
import '../models/book.dart';
import '../widgets/state_message.dart';

/// Searches Open Library. No key needed, so this tab always works.
class BooksTab extends StatefulWidget {
  const BooksTab({super.key, required this.client});

  final http.Client client;

  @override
  State<BooksTab> createState() => _BooksTabState();
}

class _BooksTabState extends State<BooksTab> {
  late final OpenLibraryApi _api = OpenLibraryApi(widget.client);

  Timer? _debounce;
  Future<List<Book>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Waits until the user stops typing for 500 ms, then sends one request.
  /// Without this, every keystroke would be its own request.
  void _onChanged(String text) {
    _debounce?.cancel(); // the user typed again: forget the old timer
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final query = text.trim();
      if (query.length < 3) return;
      // A new Future, so the FutureBuilder starts again at loading.
      // A block body, not =>: an arrow would return the Future to
      // setState, which Flutter rejects.
      setState(() {
        _results = _api.search(query);
      });
    });
  }

  Future<void> _copyId(Book book) async {
    // Some browsers refuse to write to the clipboard. Showing the id in the
    // SnackBar means it can still be read and typed into the CMS by hand.
    var copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: book.workId));
    } catch (_) {
      copied = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          copied
              ? 'Copied ${book.workId} to the clipboard'
              : 'Could not copy. The id is ${book.workId}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search books (3 letters or more)',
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
        icon: Icons.menu_book_outlined,
        text: 'Type at least 3 letters to search Open Library.',
      );
    }
    return FutureBuilder<List<Book>>(
      future: _results,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const StateMessage(
            icon: Icons.hourglass_empty,
            text: 'Searching Open Library...',
            showSpinner: true,
          );
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.error_outline,
            text: '${snapshot.error}',
          );
        }
        final books = snapshot.data ?? const [];
        if (books.isEmpty) {
          return const StateMessage(
            icon: Icons.search_off,
            text: 'Nothing found. Try another title.',
          );
        }
        return ListView.separated(
          itemCount: books.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final book = books[index];
            return ListTile(
              leading: Thumbnail(
                url: book.coverUrl,
                fallbackIcon: Icons.menu_book,
              ),
              title: Text(book.title),
              subtitle: Text(
                '${book.firstAuthor}'
                '${book.year == null ? '' : ' - ${book.year}'}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                tooltip: 'Copy id',
                onPressed: () => _copyId(book),
              ),
            );
          },
        );
      },
    );
  }
}
