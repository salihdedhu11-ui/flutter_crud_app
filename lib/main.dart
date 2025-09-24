import 'package:flutter/material.dart';
import 'package:flutter_crud_app/controller/item_contoller.dart';
import 'package:flutter_crud_app/views/home_page.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ItemController(),
      child: MaterialApp(
        title: 'Flutter CRUD App',
        theme: ThemeData(primarySwatch: Colors.indigo),
        home: const HomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
