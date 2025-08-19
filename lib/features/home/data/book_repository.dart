import 'package:cloud_firestore/cloud_firestore.dart';

class BookRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // إضافة كتاب جديد
  Future<void> addBook(String title, String author) async {
    await _firestore.collection("books").add({
      "title": title,
      "author": author,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // جلب كل الكتب
  Stream<QuerySnapshot> getBooks() {
    return _firestore
        .collection("books")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }
}
