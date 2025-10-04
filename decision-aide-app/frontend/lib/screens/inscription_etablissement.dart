import 'package:flutter/material.dart';
import '../../services/etablissement_service.dart';
import '../../modeles/etablissement.dart';

class InscriptionEtablissementPage extends StatefulWidget {
  const InscriptionEtablissementPage({super.key});

  @override
  State<InscriptionEtablissementPage> createState() =>
      _InscriptionEtablissementPageState();
}

class _InscriptionEtablissementPageState
    extends State<InscriptionEtablissementPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _villeController = TextEditingController();
  final _regionController = TextEditingController();
  final _arrondissementController = TextEditingController();
  final _departementController = TextEditingController();
  final _motDePasseController = TextEditingController();
  bool _enCours = false;
  String? _message;

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _villeController.dispose();
    _regionController.dispose();
    _arrondissementController.dispose();
    _departementController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  Future<void> _inscrire() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _message = null;
    });
    try {
      final etab = EtablissementModele(
        id: 0,
        nom: _nomController.text,
        email: _emailController.text,
        ville: _villeController.text,
        arrondissement: _arrondissementController.text,
        departement: _departementController.text,
        region: _regionController.text,
        actif: false, // sera activé par l'inspection
      );
      final service = EtablissementService();
      final reponse =
          await service.inscrireEtablissement(etab, _motDePasseController.text);
      if (reponse) {
        setState(() {
          _message =
              "Inscription réussie ! Votre compte sera activé par l'inspection.";
        });
      } else {
        setState(() {
          _message = "Erreur lors de l'inscription. Veuillez réessayer.";
        });
      }
    } catch (e) {
      setState(() {
        // Affiche le message d'erreur du backend si disponible
        _message = e is Exception
            ? (e.toString().replaceFirst('Exception: ', ''))
            : "Erreur : $e";
      });
    } finally {
      setState(() {
        _enCours = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFB),
      appBar: AppBar(
        title: const Text("Inscription Établissement"),
        backgroundColor: Colors.teal[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.app_registration,
                          size: 60, color: Colors.teal),
                      const SizedBox(height: 12),
                      Text(
                        "Créer un compte établissement",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[700],
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nomController,
                        decoration: InputDecoration(
                          labelText: 'Nom de l\'établissement',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.school),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.email_outlined),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _villeController,
                        decoration: InputDecoration(
                          labelText: 'Ville',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.location_city),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _regionController,
                        decoration: InputDecoration(
                          labelText: 'Région',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.map_outlined),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _arrondissementController,
                        decoration: InputDecoration(
                          labelText: 'Arrondissement',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.location_on_outlined),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _departementController,
                        decoration: InputDecoration(
                          labelText: 'Département',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon:
                              const Icon(Icons.account_balance_outlined),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _motDePasseController,
                        decoration: InputDecoration(
                          labelText: 'Mot de passe',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.lock_outline),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        obscureText: true,
                        validator: (v) => v == null || v.length < 6
                            ? '6 caractères minimum'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      if (_message != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(_message!,
                              style: TextStyle(
                                  color: _message!.contains('réussie')
                                      ? Colors.green
                                      : Colors.red)),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _enCours ? null : _inscrire,
                          child: _enCours
                              ? const CircularProgressIndicator()
                              : const Text('S\'inscrire',
                                  style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
