import 'package:flutter/material.dart';

void main() {
  runApp(const ReadingDiaryApp());
}

class ReadingDiaryApp extends StatelessWidget {
  const ReadingDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-lugemispäevik',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const BookListPage(),
    );
  }
}

class Book {
  String title;
  List<ReadingDayPlan> weeklyPlan;

  Book({
    required this.title,
    required this.weeklyPlan,
  });
}

class ReadingDayPlan {
  String weekday;
  int pages;
  bool done;

  ReadingDayPlan({
    required this.weekday,
    this.pages = 0,
    this.done = false,
  });
}

class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  final List<Book> _books = [];
  String _searchQuery = '';

  final List<String> _weekdays = const [
    'Esmaspäev',
    'Teisipäev',
    'Kolmapäev',
    'Neljapäev',
    'Reede',
    'Laupäev',
    'Pühapäev',
  ];

  void _addBook() async {
    final TextEditingController controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Lisa uus raamat'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Pealkiri',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tühista'),
            ),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  return;
                }
                Navigator.of(context).pop(controller.text.trim());
              },
              child: const Text('Lisa'),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _books.add(
          Book(
            title: result,
            weeklyPlan: _weekdays
                .map(
                  (day) => ReadingDayPlan(weekday: day),
                )
                .toList(),
          ),
        );
      });
    }
  }

  List<Book> get _filteredBooks {
    if (_searchQuery.isEmpty) return _books;
    final query = _searchQuery.toLowerCase();
    return _books
        .where((b) => b.title.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('E-lugemispäevik'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBook,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Otsi raamatu pealkirja järgi',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: _filteredBooks.isEmpty
                ? const Center(
                    child: Text(
                      'Raamatuid pole veel lisatud.\nVajuta +, et alustada.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredBooks.length,
                    itemBuilder: (context, index) {
                      final book = _filteredBooks[index];
                      return _BookTile(
                        book: book,
                        onChanged: () {
                          setState(() {});
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _BookTile extends StatefulWidget {
  final Book book;
  final VoidCallback onChanged;

  const _BookTile({
    required this.book,
    required this.onChanged,
  });

  @override
  State<_BookTile> createState() => _BookTileState();
}

class _BookTileState extends State<_BookTile> {
  bool _expanded = false;

  int get _totalWeeklyPages {
    return widget.book.weeklyPlan.fold(
      0,
      (sum, p) => sum + p.pages,
    );
  }

  int get _completedPages {
    return widget.book.weeklyPlan
        .where((p) => p.done)
        .fold(0, (sum, p) => sum + p.pages);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(widget.book.title),
            subtitle: Text(
              'Nädala lehti kokku: $_totalWeeklyPages • Tehtud: $_completedPages',
            ),
            trailing: IconButton(
              icon: Icon(
                _expanded ? Icons.expand_less : Icons.expand_more,
              ),
              onPressed: () {
                setState(() {
                  _expanded = !_expanded;
                });
              },
            ),
          ),
          if (_expanded)
            const Divider(
              height: 1,
            ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Lugemiseesmärgid nädalapäevade kaupa:',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...widget.book.weeklyPlan.map((plan) {
                    final controller = TextEditingController(
                      text: plan.pages == 0 ? '' : plan.pages.toString(),
                    );
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Checkbox(
                            value: plan.done,
                            onChanged: (value) {
                              setState(() {
                                plan.done = value ?? false;
                              });
                              widget.onChanged();
                            },
                          ),
                          SizedBox(
                            width: 90,
                            child: Text(plan.weekday),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Lehed',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                final cleaned = value.trim();
                                final parsed = int.tryParse(cleaned);
                                setState(() {
                                  plan.pages = parsed ?? 0;
                                });
                                widget.onChanged();
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
        ],
      ),
    );
  }
}


