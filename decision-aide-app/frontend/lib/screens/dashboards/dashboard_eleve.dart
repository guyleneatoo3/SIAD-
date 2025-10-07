import 'dart:convert';

import 'package:decision_aide_frontend/modeles/decision.dart';
import 'package:flutter/material.dart';
import '../../routes.dart';
import '../../services/api_service.dart';
import '../../services/questionnaire_service.dart';

class DashboardEleve extends StatefulWidget {
  const DashboardEleve({super.key});

  @override
  State<DashboardEleve> createState() => _DashboardEleveState();
}

class _DashboardEleveState extends State<DashboardEleve> {
  Future<List<DecisionModele>> _chargerDecisionsPubliees() async {
    try {
      final res = await ApiService().get('/api/public/decisions');
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
        return data
            .map((e) => DecisionModele.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      print('Erreur lors du chargement des décisions: $e');
    }
    return [];
  }

  final ApiService _api = ApiService();
  late Future<Map<String, dynamic>?> _profilFuture;
  Future<bool> _hasNotification = Future.value(false);

  @override
  void initState() {
    super.initState();
    _profilFuture = _api.profilActuel();
    _hasNotification = _checkNotification();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord - Élève'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          FutureBuilder<bool>(
            future: _hasNotification,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const SizedBox.shrink();
              }
              if (snap.data == true) {
                return IconButton(
                  icon:
                      const Icon(Icons.notifications_active, color: Colors.red),
                  tooltip: 'Nouveau questionnaire disponible',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Un nouveau questionnaire est disponible !')),
                    );
                    Navigator.pushNamed(context, RoutesApp.questionnaires);
                  },
                );
              } else {
                return IconButton(
                  icon: const Icon(Icons.notifications_none),
                  tooltip: 'Aucune nouvelle notification',
                  onPressed: () {},
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () =>
                Navigator.pushNamed(context, RoutesApp.utilisateurs),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'password') {
                await _showChangePasswordDialog(context);
              } else if (value == 'logout') {
                Navigator.pushNamedAndRemoveUntil(
                    context, RoutesApp.connexion, (route) => false);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'password',
                child: Text('Changer le mot de passe'),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Text('Déconnexion'),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profilFuture,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final profil = snap.data;
          final nomComplet = profil?['nomComplet'] ?? 'Élève';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header avec profil
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.green[600],
                          child: const Icon(Icons.school,
                              size: 30, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bonjour, $nomComplet',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Élève',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Section des actions principales
                const Text(
                  'Mes Actions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Grille des actions
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildActionCard(
                      'Questionnaires à remplir',
                      Icons.assignment,
                      Colors.blue,
                      () => Navigator.pushNamed(
                          context, RoutesApp.questionnaires),
                    ),
                    _buildActionCard(
                      'Décisions publiées',
                      Icons.campaign,
                      Colors.orange,
                      () async {
                        final decisions = await _chargerDecisionsPubliees();
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Décisions publiées'),
                            content: SizedBox(
                              width: 350,
                              child: decisions.isEmpty
                                  ? const Text('Aucune décision publiée.')
                                  : ListView.separated(
                                      shrinkWrap: true,
                                      itemCount: decisions.length,
                                      separatorBuilder: (c, i) =>
                                          const Divider(),
                                      itemBuilder: (c, i) {
                                        final d = decisions[i];
                                        return ListTile(
                                          leading: const Icon(Icons.campaign,
                                              color: Colors.orange),
                                          title: Text(d.titre),
                                          subtitle: Text(d.contenu),
                                        );
                                      },
                                    ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Fermer'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    _buildActionCard(
                      'Mes réponses',
                      Icons.assignment_turned_in,
                      Colors.green,
                      () => Navigator.pushNamed(context, RoutesApp.reponses),
                    ),
                    _buildActionCard(
                      'Mon profil',
                      Icons.person,
                      Colors.purple,
                      () =>
                          Navigator.pushNamed(context, RoutesApp.utilisateurs),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Section des statistiques
                const Text(
                  'Mes Statistiques',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Questionnaires',
                        '0',
                        Icons.assignment,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Réponses',
                        '0',
                        Icons.check_circle,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    String ancien = '';
    String nouveau = '';
    final api = ApiService();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Changer le mot de passe'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Ancien mot de passe'),
                obscureText: true,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Champ requis' : null,
                onChanged: (v) => ancien = v,
              ),
              const SizedBox(height: 8),
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Nouveau mot de passe'),
                obscureText: true,
                validator: (v) =>
                    (v == null || v.length < 6) ? '6 caractères minimum' : null,
                onChanged: (v) => nouveau = v,
              ),
              const SizedBox(height: 8),
              TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Confirmer le nouveau mot de passe'),
                obscureText: true,
                validator: (v) => (v != nouveau)
                    ? 'Les mots de passe ne correspondent pas'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final ok =
                  await api.changerMotDePasse(ancien: ancien, nouveau: nouveau);
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(ok
                        ? 'Mot de passe modifié.'
                        : 'Échec de la modification.')),
              );
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  Future<bool> _checkNotification() async {
    final list = await QuestionnaireService().listerFiltresParRole();
    return list.isNotEmpty;
  }

  Widget _buildActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: color,
                child: Icon(icon, size: 25, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
