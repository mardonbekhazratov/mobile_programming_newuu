import 'package:material_ui/material_ui.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    _items.insert(0, _next++);
    _listKey.currentState!
        .insertItem(0, duration: const Duration(milliseconds: 300));
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildItem(
    int item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(_items.indexOf(item)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated list'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShoppingListDemo()),
            ),
            child: const Text('Shopping list'),
          ),
        ],
      ),
      body: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) =>
            _buildItem(_items[index], animation),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _controller = TextEditingController();
  final _items = <String>['Milk', 'Bread', 'Rice'];
  bool _gridMode = false;
  bool _clearing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() => _items.insert(0, text));
    const dur = Duration(milliseconds: 300);
    if (_gridMode) {
      _gridKey.currentState?.insertItem(0, duration: dur);
    } else {
      _listKey.currentState?.insertItem(0, duration: dur);
    }
  }

  void _removeItem(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    setState(() {});
    const dur = Duration(milliseconds: 250);
    if (_gridMode) {
      _gridKey.currentState?.removeItem(
        index,
        (context, anim) => _buildTile(removed, anim, removing: true),
        duration: dur,
      );
    } else {
      _listKey.currentState?.removeItem(
        index,
        (context, anim) => _buildTile(removed, anim, removing: true),
        duration: dur,
      );
    }
  }

  Future<void> _clearAll() async {
    if (_clearing || _items.isEmpty) return;
    _clearing = true;
    while (mounted && _items.isNotEmpty) {
      _removeItem(0);
      await Future.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  Widget _buildTile(
    String name,
    Animation<double> animation, {
    bool removing = false,
  }) {
    final card = Card(
      child: ListTile(
        title: Text(name),
        subtitle: removing ? const Text('removing…') : null,
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _removeItem(_items.indexOf(name)),
              ),
      ),
    );
    if (removing) {
      return SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: card),
      );
    }
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(animation),
      child: card,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _gridMode ? 'List view' : 'Grid view',
            icon: Icon(_gridMode ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _gridMode = !_gridMode),
          ),
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addItem,
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _gridMode
                ? AnimatedGrid(
                    key: _gridKey,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.2,
                    ),
                    initialItemCount: _items.length,
                    itemBuilder: (context, index, anim) =>
                        _buildTile(_items[index], anim),
                  )
                : AnimatedList(
                    key: _listKey,
                    initialItemCount: _items.length,
                    itemBuilder: (context, index, anim) =>
                        _buildTile(_items[index], anim),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _items.isEmpty
                  ? 'Your shopping list is empty'
                  : '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
            ),
          ),
        ],
      ),
    );
  }
}
