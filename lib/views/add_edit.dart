import 'package:flutter/material.dart';
import 'package:flutter_crud_app/controller/item_contoller.dart';
import 'package:provider/provider.dart';

class AddEdit extends StatefulWidget {
  final bool isEdit;
  final String? itemId;
  final String? initialTitle;
  final String? initialDescription;

  const AddEdit({
    super.key,
    this.isEdit = false,
    this.itemId,
    this.initialTitle,
    this.initialDescription,
  });

  @override
  State<AddEdit> createState() => _AddEditState();
}

class _AddEditState extends State<AddEdit> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle ?? '');
    _descCtrl = TextEditingController(text: widget.initialDescription ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Provider.of<ItemController>(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEdit ? 'Edit Item' : 'Add Item')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.black,foregroundColor: Colors.white),
                  onPressed: ctrl.loading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          final title = _titleCtrl.text.trim();
                          final desc = _descCtrl.text.trim();
                          bool success = false;
                          if (widget.isEdit && widget.itemId != null) {
                            success = await ctrl.updateItem(
                              widget.itemId!,
                              title,
                              desc,
                            );
                          } else {
                            success = await ctrl.addItem(title, desc);
                          }

                          if (!mounted) return;
                          if (success) {
                            Navigator.pop(context, true);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Operation failed')),
                            );
                          }
                        },
                  child: ctrl.loading
                      ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        )
                      : Text(widget.isEdit ? 'Update' : 'Add'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
