import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final todoController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser!;
  final firestore = FirebaseFirestore.instance;

  void addTodo() {
    if (todoController.text.isNotEmpty) {
      firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .add({
        'task': todoController.text,
        'isDone': false,
        'createdAt': Timestamp.now(),
      });
      todoController.clear();
    }
  }

  void toggleDone(DocumentSnapshot doc) {
    doc.reference.update({
      'isDone': !doc['isDone'],
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection('users')
                  .doc(user.uid)
                  .collection('todos')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Belum ada tugas'));
                }

                return ListView(
                  children: snapshot.data!.docs.map((doc) {
                    return ListTile(
                      leading: Checkbox(
                        value: doc['isDone'],
                        onChanged: (_) => toggleDone(doc),
                      ),
                      title: Text(
                        doc['task'],
                        style: TextStyle(
                          decoration: doc['isDone']
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => doc.reference.delete(),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: todoController,
                    decoration:
                        const InputDecoration(hintText: 'Tambah tugas'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add, size: 32),
                  onPressed: addTodo,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
