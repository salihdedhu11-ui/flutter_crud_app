import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_crud_app/model/item_model.dart';
import 'package:http/http.dart' as http;

class ItemController extends ChangeNotifier {
  final String base = 'https://crud-backend-6t6r.onrender.com/api';

  List<ItemModel> items = [];
  bool loading = false;

  void setLoading(bool v) {
    loading = v;
    notifyListeners();
  }

  Future<void> fetchItems() async {
    setLoading(true);
    try {
      final res = await http.get(Uri.parse('$base/get'));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        items = data.map((e) => ItemModel.fromJson(e)).toList();
      } else {
        items = [];
      }
    } catch (e) {
      items = [];
    } finally {
      setLoading(false);
    }
  }

  Future<bool> addItem(String title, String description) async {
    setLoading(true);
    try {
      final res = await http.post(
        Uri.parse('$base/post'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'title': title, 'description': description}),
      );
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchItems();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> updateItem(String id, String title, String description) async {
    setLoading(true);
    try {
      final res = await http.put(
        Uri.parse('$base/update/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'title': title, 'description': description}),
      );
      if (res.statusCode == 200) {
        await fetchItems();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deleteItem(String id) async {
    setLoading(true);
    try {
      final res = await http.delete(Uri.parse('$base/delete/$id'));
      if (res.statusCode == 200) {
        items.removeWhere((element) => element.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      setLoading(false);
    }
  }
}
