// Firebase imports - uncomment when ready to enable cloud sync
// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/parent.dart';
import '../models/child.dart';
import '../models/task.dart';
import '../models/activity_log.dart';

class CloudSyncService {
  // Uncomment when Firebase is enabled
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check if Firebase is configured
  bool get isFirebaseAvailable {
    // Firebase is disabled for now
    return false;
    
    /* Uncomment when Firebase is enabled:
    try {
      // This will throw if Firebase is not initialized
      _firestore.app;
      return true;
    } catch (e) {
      return false;
    }
    */
  }

  /// Sync local data to cloud (upload)
  Future<void> syncToCloud(
    Parent parent,
    List<Child> children,
    List<Task> tasks,
    List<ActivityLog> activityLogs,
  ) async {
    if (!isFirebaseAvailable) {
      print('Firebase not configured. Skipping cloud sync.');
      return;
    }

    // Firebase code disabled - uncomment when ready
    print('Cloud sync is currently disabled');
    
    /* Uncomment when Firebase is enabled:
    try {
      final userId = parent.id;

      // Create a batch write for atomic operation
      final batch = _firestore.batch();

      // Save parent data
      final parentRef = _firestore.collection('parents').doc(userId);
      batch.set(parentRef, {
        'email': parent.email,
        'name': parent.name,
        'lastSyncTime': FieldValue.serverTimestamp(),
      });

      // Save children
      for (var child in children) {
        final childRef = _firestore
            .collection('parents')
            .doc(userId)
            .collection('children')
            .doc(child.id);
        batch.set(childRef, child.toJson());
      }

      // Save tasks
      for (var task in tasks) {
        final taskRef = _firestore
            .collection('parents')
            .doc(userId)
            .collection('tasks')
            .doc(task.id);
        batch.set(taskRef, task.toJson());
      }

      // Save activity logs
      for (var log in activityLogs) {
        final logRef = _firestore
            .collection('parents')
            .doc(userId)
            .collection('activityLogs')
            .doc(log.id);
        batch.set(logRef, log.toJson());
      }

      await batch.commit();
      
      // Update last sync time in local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastSyncTime', DateTime.now().toIso8601String());
      
      print('✅ Data synced to cloud successfully');
    } catch (e) {
      print('❌ Error syncing to cloud: $e');
      rethrow;
    }
    */
  }

  /// Sync cloud data to local (download)
  Future<Map<String, dynamic>> syncFromCloud(String userId) async {
    if (!isFirebaseAvailable) {
      print('Firebase not configured. Skipping cloud sync.');
      return {
        'children': <Child>[],
        'tasks': <Task>[],
        'activityLogs': <ActivityLog>[],
      };
    }

    // Firebase code disabled - uncomment when ready
    print('Cloud sync is currently disabled');
    return {
      'children': <Child>[],
      'tasks': <Task>[],
      'activityLogs': <ActivityLog>[],
    };
    
    /* Uncomment when Firebase is enabled:
    try {
      // Get children
      final childrenSnapshot = await _firestore
          .collection('parents')
          .doc(userId)
          .collection('children')
          .get();

      final children = childrenSnapshot.docs
          .map((doc) => Child.fromJson(doc.data()))
          .toList();

      // Get tasks
      final tasksSnapshot = await _firestore
          .collection('parents')
          .doc(userId)
          .collection('tasks')
          .get();

      final tasks = tasksSnapshot.docs
          .map((doc) => Task.fromJson(doc.data()))
          .toList();

      // Get activity logs
      final logsSnapshot = await _firestore
          .collection('parents')
          .doc(userId)
          .collection('activityLogs')
          .get();

      final activityLogs = logsSnapshot.docs
          .map((doc) => ActivityLog.fromJson(doc.data()))
          .toList();

      // Update last sync time in local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastSyncTime', DateTime.now().toIso8601String());

      print('✅ Data synced from cloud successfully');

      return {
        'children': children,
        'tasks': tasks,
        'activityLogs': activityLogs,
      };
    } catch (e) {
      print('❌ Error syncing from cloud: $e');
      rethrow;
    }
    */
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    final syncTimeStr = prefs.getString('lastSyncTime');
    if (syncTimeStr != null) {
      return DateTime.parse(syncTimeStr);
    }
    return null;
  }

  /// Auto-sync: Upload local changes to cloud
  Future<void> autoSyncToCloud(
    Parent parent,
    List<Child> children,
    List<Task> tasks,
    List<ActivityLog> activityLogs,
  ) async {
    if (!isFirebaseAvailable) return;
    
    try {
      await syncToCloud(parent, children, tasks, activityLogs);
    } catch (e) {
      print('Auto-sync failed: $e');
      // Don't throw error, just log it
    }
  }
}
