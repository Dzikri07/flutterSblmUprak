import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _todoController = TextEditingController();

  void _tambahList() {
    final user = _auth.currentUser;
    if (user != null && _todoController.text.isNotEmpty) {
      _firestore.collection('users').doc(user.uid).collection('todos').add({
        'task': _todoController.text,
        'createdAt': Timestamp.now(),
        'isDone': false, // ⬅️ tambahan
      });
    }
    _todoController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser; // Tambahkan ini untuk mendapatkan user

    return Scaffold(
      appBar: AppBar(
        title: Text('daftar tugas'),
        actions: [
          IconButton(onPressed: _auth.signOut, icon: Icon(Icons.logout))
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('users')
                  .doc(user?.uid)
                  .collection('todos')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Belum ada tugas'));
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return ListTile(
                      leading: Checkbox(
                        value: data['isDone'] ?? false,
                        onChanged: (value) {
                          doc.reference.update({
                            'isDone': value,
                          });
                        },
                      ),
                      title: Text(
                        data['task'],
                        style: TextStyle(
                          decoration: (data['isDone'] ?? false)
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: (data['isDone'] ?? false)
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () => doc.reference.delete(),
                        icon: const Icon(Icons.delete, color: Colors.red),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // pading bang
          Padding(
            padding: EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(
                    child: TextField(
                  controller: _todoController,
                  decoration: InputDecoration(hintText: 'masukan yg baru'),
                )),
                IconButton(
                  onPressed: _tambahList,
                  icon: Icon(Icons.add_circle),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
