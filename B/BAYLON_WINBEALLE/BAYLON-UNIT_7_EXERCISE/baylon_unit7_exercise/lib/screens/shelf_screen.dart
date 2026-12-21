import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../data/pick_source.dart';
import 'books_tab.dart';
import 'movies_tab.dart';
import 'my_picks_tab.dart';

/// The fourth tab of the app: three tabs of its own, the same way the org
/// detail screen worked in Unit 6.
class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key, required this.client, required this.source});

  final http.Client client;
  final PickSource? source;

  @override
  Widget build(BuildContext context) {
    // length, the number of Tabs and the number of TabBarView children must
    // all be 3, and tab i must match page i.
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Shelf'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.bookmark), text: 'My Picks'),
              Tab(icon: Icon(Icons.menu_book), text: 'Books'),
              Tab(icon: Icon(Icons.movie), text: 'Movies'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            MyPicksTab(client: client, source: source),
            BooksTab(client: client),
            MoviesTab(client: client),
          ],
        ),
      ),
    );
  }
}
