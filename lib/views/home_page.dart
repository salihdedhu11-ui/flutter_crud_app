import 'package:flutter/material.dart';
import 'package:flutter_crud_app/controller/item_contoller.dart';
import 'package:flutter_crud_app/views/add_edit.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ItemController>(context, listen: false).fetchItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Provider.of<ItemController>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Flutter CRUD App')),
      body: ctrl.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ctrl.fetchItems(),
              child: ctrl.items.isEmpty
                  ? const Center(child: Text('Empty'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: ctrl.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = ctrl.items[index];
                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            title: Text(item.title),
                            subtitle: Text(item.description),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () async {
                                    final res = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddEdit(
                                          isEdit: true,
                                          itemId: item.id,
                                          initialTitle: item.title,
                                          initialDescription: item.description,
                                        ),
                                      ),
                                    );
                                    if (!mounted) return;
                                    if (res == true) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Updated successfully'),
                                        ),
                                      );
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('Confirm'),
                                        content: const Text(
                                          'Delete this item?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: const Text('No'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text(
                                              'Yes',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (ok == true) {
                                      final success = await ctrl.deleteItem(
                                        item.id,
                                      );
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            success
                                                ? 'Deleted'
                                                : 'Delete failed',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(foregroundColor: Colors.white,backgroundColor: Colors.black,
        onPressed: () async {
          final res = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddEdit()),
          );
          if (!mounted) return;
          if (res == true) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Added successfully')));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
