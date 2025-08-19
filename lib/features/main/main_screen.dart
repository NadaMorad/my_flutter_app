import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../profile/presentation/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final booksCollection = FirebaseFirestore.instance.collection('books');

  LinearGradient get purpleGradient => const LinearGradient(
    colors: [Color(0xFFB388FF), Color(0xFF6A1B9A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  Widget build(BuildContext context) {
    final pages = [
      StreamBuilder<QuerySnapshot>(
        stream: booksCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("❌ Error"));
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final books = snapshot.data!.docs;
          if (books.isEmpty) {
            return const Center(child: Text(" No books found📭"));
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: books.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return Card(
                color: Colors.grey.shade200,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade300,
                    child: const Icon(Icons.book, color: Colors.white),
                  ),
                  title: Text(
                    data['title'] ?? 'No Title',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("💲 ${data['price'] ?? 0}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.grey),
                    onPressed: () {
                      booksCollection.doc(doc.id).delete();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("${data['title']} deleted")),
                      );
                    },
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: _currentIndex == 0
          ? AppBar(
              title: const Text(" My Library 📚"),
              centerTitle: true,
              flexibleSpace: Container(
                decoration: BoxDecoration(gradient: purpleGradient),
              ),
            )
          : null,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.grey.shade50,
        indicatorColor: Colors.deepPurple.shade100,
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? Container(
              decoration: BoxDecoration(
                gradient: purpleGradient,
                borderRadius: BorderRadius.circular(30),
              ),
              child: FloatingActionButton.extended(
                backgroundColor: Colors.transparent,
                elevation: 0,
                onPressed: () {
                  String title = '', price = '';
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: const Text('➕ Add New Book'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Book Title',
                            ),
                            onChanged: (v) => title = v,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Price',
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => price = v,
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                          ),
                          onPressed: () {
                            if (title.isNotEmpty && price.isNotEmpty) {
                              booksCollection.add({
                                'title': title,
                                'price': double.tryParse(price) ?? 0,
                              });
                              Navigator.pop(context);
                            }
                          },
                          child: const Text(
                            'Add',
                            style: TextStyle(color: Colors.white), // النص أبيض
                          ),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  "Add Book",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
