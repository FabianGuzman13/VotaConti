import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/candidato.dart';

class VotacionService {

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ===============================
  // OBTENER CANDIDATOS
  // ===============================
  Future<List<Candidato>> obtenerCandidatos() async {
    try {
      final snap = await _db.collection('candidatos').get();

      return snap.docs
          .map((d) => Candidato.fromFirestore(d.id, d.data()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ===============================
  // VERIFICAR VOTO
  // ===============================
  Future<bool> yaVoto() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final doc = await _db.collection('votos').doc(user.uid).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  // ===============================
  // REGISTRAR VOTO
  // ===============================
  Future<void> registrarVoto(String candidatoId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _db.collection('votos').doc(user.uid).set({
        'candidatoId': candidatoId,
        'correo': user.email,
        'fecha': Timestamp.now(),
      });

      // Incrementar contador del candidato
      await _db.collection('candidatos').doc(candidatoId).update({
        'votos': FieldValue.increment(1),
      });
    } catch (e) {
      // Silently fail on error
    }
  }

  // ===============================
  // OBTENER CONTEO DE VOTOS
  // ===============================
  Future<Map<String, int>> obtenerConteoVotos() async {
    try {
      Map<String, int> conteo = {};
      final snap = await _db.collection('candidatos').get();

      for (var doc in snap.docs) {
        conteo[doc.id] = (doc.data()['votos'] ?? 0) as int;
      }

      return conteo;
    } catch (e) {
      return {};
    }
  }
}
