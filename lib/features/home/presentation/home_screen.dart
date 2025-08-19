import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import 'add_book_screen.dart';
import '../../profile/presentation/profile_screen.dart'; // تعديل المسار للبروفايل

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const BooksPage(), // الصفحة الرئيسية للكتب
    const ProfileScreen(), // صفحة البروفايل
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "كتبك"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "البروفايل"),
        ],
      ),
    );
  }
}

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<HomeBloc>().add(LoadBooks());

    return Scaffold(
      appBar: AppBar(title: const Text("📚 كتبك")),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HomeLoaded) {
            return StreamBuilder<QuerySnapshot>(
              stream: state.books,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("❌ حصل خطأ"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final books = snapshot.data!.docs;
                if (books.isEmpty) {
                  return const Center(child: Text("📭 لا يوجد كتب"));
                }
                return ListView.builder(
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final data = books[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.book, color: Colors.blue),
                        title: Text(data["title"] ?? "بدون عنوان"),
                        subtitle: Text(data["author"] ?? "مجهول"),
                      ),
                    );
                  },
                );
              },
            );
          } else {
            return const Center(child: Text("📭 لا يوجد كتب"));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddBookScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
