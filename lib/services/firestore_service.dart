// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreService {
  final CollectionReference taskCollection =
  FirebaseFirestore.instance.collection('tasks');

  // Add task
  Future<void> addTask(TaskModel task) async {
    await taskCollection.doc(task.id).set(task.toMap());
  }

  // Update task status
  Future<void> toggleTaskStatus(String id, bool isDone) async {
    await taskCollection.doc(id).update({'isDone': isDone});
  }

  // Delete task
  Future<void> deleteTask(String id) async {
    await taskCollection.doc(id).delete();
  }

  // Get tasks stream
  Stream<List<TaskModel>> getTasks() {
    return taskCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }
}
