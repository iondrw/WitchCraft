// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/spread.dart';
import '../models/card.dart';
import '../models/tool.dart';

class FirestoreService {
  static final FirestoreService instance = FirestoreService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirestoreService._internal();

  String _uid() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('No authenticated user found for Firestore operations.');
    }
    return user.uid;
  }

  // -----------------------
  // TOOLS (favorites)
  // -----------------------
  Future<void> saveTool(Tool tool) async {
    try {
      final uid = _uid();
      final ref = _firestore
          .collection('users')
          .doc(uid)
          .collection('tools')
          .doc(tool.id);
      await ref.set(tool.toMap(), SetOptions(merge: true));
    } catch (e) {
      print('Error saving tool to Firestore: $e');
      rethrow;
    }
  }

  Future<void> deleteTool(String toolId) async {
    try {
      final uid = _uid();
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('tools')
          .doc(toolId)
          .delete();
    } catch (e) {
      print('Error deleting tool from Firestore: $e');
      rethrow;
    }
  }

  Future<List<Tool>> fetchAllTools() async {
    try {
      final uid = _uid();
      final snap = await _firestore
          .collection('users')
          .doc(uid)
          .collection('tools')
          .get();
      return snap.docs.map((d) {
        final map = d.data();
        map['id'] = d.id;
        return Tool.fromMap(map);
      }).toList();
    } catch (e) {
      print('Error fetching tools from Firestore: $e');
      return [];
    }
  }

  // -----------------------
  // SPREADS
  // -----------------------
  Future<void> saveSpread(SpreadData spread) async {
    try {
      final uid = _uid();
      final spreadRef = _firestore
          .collection('users')
          .doc(uid)
          .collection('spreads')
          .doc(spread.id);

      // Save metadata
      await spreadRef.set({
        'title': spread.title,
        'description': spread.description,
        'notes': spread.notes,
      }, SetOptions(merge: true));

      // Save cards as subcollection using batch
      final batch = _firestore.batch();
      for (final card in spread.cards) {
        final cardRef = spreadRef.collection('cards').doc(card.id);
        batch.set(cardRef, {
          'id': card.id,
          'imagePath': card.imagePath,
          'title': card.title,
          'description': card.description,
          'notes': card.notes,
        }, SetOptions(merge: true));
      }
      await batch.commit();
    } catch (e) {
      print('Error saving spread to Firestore: $e');
      rethrow;
    }
  }

  Future<void> deleteSpread(String spreadId) async {
    try {
      final uid = _uid();
      final spreadRef = _firestore
          .collection('users')
          .doc(uid)
          .collection('spreads')
          .doc(spreadId);

      // Delete cards subcollection
      final cardsSnap = await spreadRef.collection('cards').get();
      final batch = _firestore.batch();
      for (final d in cardsSnap.docs) batch.delete(d.reference);
      await batch.commit();

      // Delete spread document
      await spreadRef.delete();
    } catch (e) {
      print('Error deleting spread from Firestore: $e');
      rethrow;
    }
  }

  Future<List<SpreadData>> fetchAllSpreads() async {
    try {
      final uid = _uid();
      final spreadsSnap = await _firestore
          .collection('users')
          .doc(uid)
          .collection('spreads')
          .get();

      final List<SpreadData> result = [];
      for (final sDoc in spreadsSnap.docs) {
        final data = sDoc.data();
        final cardsSnap = await sDoc.reference.collection('cards').get();

        final cards = cardsSnap.docs.map((cDoc) {
          final c = cDoc.data();
          c['id'] = cDoc.id;
          return CardData.fromMap(Map<String, dynamic>.from(c));
        }).toList();

        result.add(
          SpreadData.fromMap({
            'id': sDoc.id,
            'title': data['title'],
            'description': data['description'],
            'cards': cards.map((c) => c.toMap()).toList(),
            'notes': List<String>.from(data['notes'] ?? []),
          }),
        );
      }
      return result;
    } catch (e) {
      print('Error fetching spreads from Firestore: $e');
      return [];
    }
  }
}
