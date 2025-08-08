// ignore_for_file: unused_import

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/wigets/todo_tile.dart';

import '../models/todo_item.dart';
import '../widgets/todo_tile.dart';

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  final TextEditingController _controller = TextEditingController();
  List<TodoItem> _todoList = [];

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? todoJson = prefs.getString('todos');
    if (todoJson != null) {
      final List<dynamic> decoded = jsonDecode(todoJson);
      setState(() {
        _todoList = decoded.map((e) => TodoItem.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final String todoJson =
        jsonEncode(_todoList.map((e) => e.toJson()).toList());
    await prefs.setString('todos', todoJson);
  }

  void _addTodo() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _todoList.add(TodoItem(title: text));
        _controller.clear();
      });
      _saveTodos();
    }
  }

  void _toggleTodo(int index) {
    setState(() {
      _todoList[index].isDone = !_todoList[index].isDone;
    });
    _saveTodos();
  }

  void _deleteTodo(int index) {
    setState(() {
      _todoList.removeAt(index);
    });
    _saveTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Todo List')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Enter task',
                suffixIcon: IconButton(
                  icon: Icon(Icons.add),
                  onPressed: _addTodo,
                ),
              ),
              onSubmitted: (_) => _addTodo(),
            ),
            SizedBox(height: 20),
            Expanded(
              child: _todoList.isEmpty
                  ? Center(child: Text("No tasks yet!"))
                  : ListView.builder(
                      itemCount: _todoList.length,
                      itemBuilder: (context, index) {
                        return TodoTile(
                          item: _todoList[index],
                          onToggle: () => _toggleTodo(index),
                          onDelete: () => _deleteTodo(index),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
