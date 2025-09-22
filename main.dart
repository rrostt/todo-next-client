import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Shoppinglista', home: MyHomePage());
  }
}

class TodoItem {
  String text;
  bool done;
  TodoItem(this.text, {this.done = false});
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<TodoItem> _items = [];
  final List<TodoItem> _history = []; // sparar borttagna

  void _addItemFromString(String t) {
    final text = t.trim();
    if (text.isNotEmpty) {
      setState(() => _items.add(TodoItem(text)));
    }
  }

  void _removeItem(int index) {
    setState(() {
      final removed = _items.removeAt(index);
      _history.insert(0, removed); // senast borttagen överst
    });
  }

  void _toggleDone(int index, bool? value) {
    setState(() => _items[index].done = value ?? false);
  }

  TextStyle _itemTextStyle(bool done) {
    return TextStyle(
      decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
      color: done ? Colors.grey : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TIG333 TODO List'),
        backgroundColor: const Color.fromARGB(255, 207, 204, 204),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Checkbox(
                        value: item.done,
                        onChanged: (v) => _toggleDone(index, v),
                      ),
                      title: Text(item.text, style: _itemTextStyle(item.done)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _removeItem(index),
                        tooltip: 'Ta bort (hamnar i historik)',
                      ),
                    ),
                    const Divider(
                      height: 0,
                      thickness: 1,
                      indent: 72,
                      endIndent: 16,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddItemPage(
                onAdd: (text) => _addItemFromString(text),
                history: _history,
                onRestore: (item) {
                  setState(() {
                    _history.remove(item);
                    _items.add(item);
                  });
                },
                onClearHistory: () {
                  setState(() => _history.clear());
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class AddItemPage extends StatefulWidget {
  final void Function(String) onAdd;
  final List<TodoItem> history;
  final void Function(TodoItem) onRestore;
  final VoidCallback onClearHistory;

  const AddItemPage({
    super.key,
    required this.onAdd,
    required this.history,
    required this.onRestore,
    required this.onClearHistory,
  });

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final TextEditingController _controller = TextEditingController();

  void _submit() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    widget.onAdd(t);
    _controller.clear();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Item added')));
    setState(() {}); // om du vill uppdatera direkt
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Items & History'),
        actions: [
          if (widget.history.isNotEmpty)
            IconButton(
              tooltip: 'Töm historik',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () {
                widget.onClearHistory();
                setState(() {});
              },
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // ← Allt detta hör ihop i SAMMA Row
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextField(
                    controller: _controller,
                    onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      hintText: 'What are you going to do?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _submit,
                    child: Text(
                      '+ ADD',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tidigare borttagna',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: widget.history.isEmpty
                    ? const Center(child: Text('Inget i historiken ännu'))
                    : ListView.separated(
                        itemCount: widget.history.length,
                        itemBuilder: (context, index) {
                          final h = widget.history[index];
                          return ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(h.text),
                            subtitle: h.done
                                ? const Text('Var markerad klar')
                                : null,
                            trailing: IconButton(
                              tooltip: 'Återställ till listan',
                              icon: const Icon(Icons.undo),
                              onPressed: () {
                                widget.onRestore(h);
                                setState(() {});
                              },
                            ),
                          );
                        },
                        separatorBuilder: (_, __) =>
                            const Divider(height: 0, thickness: 1),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
