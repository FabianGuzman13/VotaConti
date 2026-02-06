import 'package:flutter/material.dart';
import '../core/services/votacion_service.dart';
import '../core/services/location_service.dart';
import '../core/services/auth_service.dart';
import '../data/models/candidato.dart';

class VotacionViewModel extends ChangeNotifier {
  final _service = VotacionService();
  final _location = LocationService();
  final _authService = AuthService();

  List<Candidato> candidatos = [];
  Map<String, int> conteoVotos = {};
  bool cargando = true;
  bool yaVotoUsuario = false;
  bool dentroCampus = false;
  bool mostrarDialogoVoto = false;

  // Cargar datos iniciales
  Future<void> cargar() async {
    cargando = true;
    notifyListeners();

    // Cargar ubicación
    try {
      dentroCampus = await _location.estaDentroCampus();
    } catch (e) {
      dentroCampus = false;
    }

    // Cargar candidatos
    try {
      candidatos = await _service.obtenerCandidatos();
    } catch (e) {
      candidatos = [];
    }

    // Cargar conteo de votos
    try {
      conteoVotos = await _service.obtenerConteoVotos();
    } catch (e) {
      conteoVotos = {};
    }

    // Cargar estado de voto
    try {
      yaVotoUsuario = await _service.yaVoto();
    } catch (e) {
      yaVotoUsuario = false;
    }

    cargando = false;
    notifyListeners();
  }

  // Método para registrar voto
  Future<bool> votar(Candidato candidato) async {
    if (!dentroCampus) return false;
    if (yaVotoUsuario) return false;

    await _service.registrarVoto(candidato.id);

    // Actualizar conteo de votos
    conteoVotos[candidato.id] = (conteoVotos[candidato.id] ?? 0) + 1;
    yaVotoUsuario = true;
    mostrarDialogoVoto = true;
    notifyListeners();
    return true;
  }

  // Confirmar que el diálogo fue mostrado
  void confirmarDialogoMostrado() {
    mostrarDialogoVoto = false;
    notifyListeners();
  }

  // Reiniciar para ver los votos de candidatos (sin permitir votar nuevamente)
  void reiniciarParaVerVotos() {
    mostrarDialogoVoto = false;
    // NO cambiamos yaVotoUsuario a false - solo sirve para ver los votos
    notifyListeners();
  }

  // Método para cerrar sesión
  Future<void> logout() async {
    await _authService.signOut();
    notifyListeners();
  }
}
