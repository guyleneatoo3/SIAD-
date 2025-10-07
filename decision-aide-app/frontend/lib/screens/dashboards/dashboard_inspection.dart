import 'dart:convert';

import 'package:decision_aide_frontend/modeles/decision.dart';
import 'package:flutter/material.dart';
import '../../routes.dart';
import '../../services/api_service.dart';
import '../../services/rapport_service.dart';
import '../../modeles/rapport.dart';
import 'analyse_reponses_inspection_screen.dart';
import 'inspector_questionnaires_screen.dart';

class DashboardInspection extends StatefulWidget {
  const DashboardInspection({super.key});

  @override
  State<DashboardInspection> createState() => _DashboardInspectionState();
}

class _DashboardInspectionState extends State<DashboardInspection> {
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
  late Future<Map<String, dynamic>> _statsFuture;
  Future<List<Map<String, dynamic>>>? _tousAvisFuture;

  @override
  void initState() {
    super.initState();
    _profilFuture = _api.profilActuel();
    _statsFuture = _api.getStatsDashboardInspection();
    _tousAvisFuture = RapportService().listerAvisParType('ETAB_TO_INSPECTION');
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
            child: const Text('Annuler'),
          ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord - Inspection'),
        backgroundColor: Colors.teal[700],
        foregroundColor: Colors.white,
        actions: [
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
          final nomComplet = profil?['nomComplet'] ?? 'Inspecteur';

          return FutureBuilder<Map<String, dynamic>>(
            future: _statsFuture,
            builder: (context, statsSnap) {
              if (statsSnap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final stats = statsSnap.data ?? {};
              final nbEtab = stats['etablissements']?.toString() ?? '0';
              final nbQuest = stats['questionnaires']?.toString() ?? '0';
              final nbRep = stats['reponses']?.toString() ?? '0';
              final nbRap = stats['rapports']?.toString() ?? '0';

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
                              backgroundColor: Colors.teal[700],
                              child: const Icon(Icons.person,
                                  size: 40, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bienvenue, $nomComplet',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FutureBuilder<String>(
                                    future: _api.getRoleUtilisateur(),
                                    builder: (context, roleSnap) {
                                      if (roleSnap.connectionState !=
                                          ConnectionState.done) {
                                        return const Text(
                                            'Chargement du rôle...');
                                      }
                                      final role =
                                          roleSnap.data ?? 'Inspecteur';
                                      return Text(
                                        'Rôle: $role',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      );
                                    },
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
                      'Actions d\'Inspection',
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
                                              leading: const Icon(
                                                  Icons.campaign,
                                                  color: Colors.orange),
                                              title: Text(d.titre),
                                              subtitle: Text(d.contenu),
                                            );
                                          },
                                        ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: const Text('Fermer'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        _buildActionCard(
                          'Valider établissements',
                          Icons.verified_user,
                          Colors.green,
                          () => Navigator.pushNamed(
                              context, RoutesApp.etablissements),
                        ),
                        _buildActionCard(
                          'Questionnaires',
                          Icons.assignment,
                          Colors.blue,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => InspectorQuestionnairesScreen(),
                            ),
                          ),
                        ),
                        // Bloc rapports d'analyse
                        Card(
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                const Text(
                                  'Rapports d\'analyse',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Expanded(
                                  child:
                                      FutureBuilder<List<RapportAnalyseModele>>(
                                    future: RapportService().lister(),
                                    builder: (context, snap) {
                                      if (snap.connectionState !=
                                          ConnectionState.done) {
                                        return Center(
                                            child: CircularProgressIndicator());
                                      }
                                      final rapports = snap.data ?? [];
                                      if (rapports.isEmpty) {
                                        return Text(
                                            'Aucun rapport disponible.');
                                      }
                                      return ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: rapports.length,
                                        itemBuilder: (context, idx) {
                                          final rapport = rapports[idx];
                                          return Card(
                                            child: ListTile(
                                              title: Text(rapport.titre),
                                              subtitle: Text(
                                                rapport.contenu.length > 60
                                                    ? rapport.contenu
                                                            .substring(0, 60) +
                                                        '...'
                                                    : rapport.contenu,
                                              ),
                                              onTap: () {
                                                showModalBottomSheet(
                                                  context: context,
                                                  isScrollControlled: true,
                                                  builder: (ctx) => Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            24),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          rapport.titre,
                                                          style: TextStyle(
                                                              fontSize: 20,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        ),
                                                        SizedBox(height: 8),
                                                        Text(
                                                          rapport.dateCreation !=
                                                                  null
                                                              ? 'Généré le :  0{rapport.dateCreation}'
                                                              : '',
                                                          style: TextStyle(
                                                              fontSize: 13,
                                                              color: Colors
                                                                  .grey[700]),
                                                        ),
                                                        SizedBox(height: 12),
                                                        Text(rapport.contenu),
                                                        SizedBox(height: 24),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            ElevatedButton.icon(
                                                              icon: Icon(
                                                                  Icons.save),
                                                              label: Text(
                                                                  'Enregistrer'),
                                                              onPressed:
                                                                  () async {
                                                                final success =
                                                                    await RapportService()
                                                                        .creer(
                                                                            rapport);
                                                                Navigator.pop(
                                                                    ctx);
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                      content: Text(success
                                                                          ? 'Rapport enregistré avec succès.'
                                                                          : 'Erreur lors de l\'enregistrement.')),
                                                                );
                                                              },
                                                            ),
                                                            SizedBox(width: 16),
                                                            ElevatedButton.icon(
                                                              icon: Icon(
                                                                  Icons.send),
                                                              label: Text(
                                                                  'Partager'),
                                                              onPressed:
                                                                  () async {
                                                                Navigator.pop(
                                                                    ctx);
                                                                final TextEditingController
                                                                    avisController =
                                                                    TextEditingController();
                                                                final avis =
                                                                    await showDialog<
                                                                        String>(
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (dialogCtx) =>
                                                                          AlertDialog(
                                                                    title: Text(
                                                                        'Ajouter un avis (optionnel)'),
                                                                    content:
                                                                        TextField(
                                                                      controller:
                                                                          avisController,
                                                                      decoration:
                                                                          InputDecoration(
                                                                              hintText: 'Votre avis (facultatif)'),
                                                                      maxLines:
                                                                          4,
                                                                    ),
                                                                    actions: [
                                                                      TextButton(
                                                                        onPressed: () => Navigator.pop(
                                                                            dialogCtx,
                                                                            null),
                                                                        child: Text(
                                                                            'Annuler'),
                                                                      ),
                                                                      TextButton(
                                                                        onPressed: () => Navigator.pop(
                                                                            dialogCtx,
                                                                            avisController.text),
                                                                        child: Text(
                                                                            'Partager'),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                );
                                                                // Enregistre l'avis (même vide) lié à ce rapport
                                                                await RapportService()
                                                                    .ajouterAvis(
                                                                  rapportId:
                                                                      rapport
                                                                          .id,
                                                                  contenu:
                                                                      avis?.trim() ??
                                                                          '',
                                                                  auteurNom:
                                                                      nomComplet,
                                                                  type:
                                                                      'INSPECTION_TO_MINISTERE',
                                                                );
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                      content: Text(
                                                                          'Rapport partagé avec succès.')),
                                                                );
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Supprimé: doublon pour l'inspecteur (publication inaccessible)
                        _buildActionCard(
                          'Réponses',
                          Icons.assignment_turned_in,
                          Colors.indigo,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AnalyseReponsesInspectionScreen(api: _api),
                            ),
                          ),
                        ),
                        _buildActionCard(
                          'Test Mistral',
                          Icons.psychology,
                          Colors.purple,
                          () => Navigator.pushNamed(
                              context, RoutesApp.mistralTest),
                        ),
                        _buildActionCard(
                          'Mon profil',
                          Icons.person,
                          Colors.grey,
                          () => Navigator.pushNamed(
                              context, RoutesApp.utilisateurs),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Section des statistiques
                    const Text(
                      'Statistiques d\'Inspection',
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
                            'Établissements',
                            nbEtab,
                            Icons.school,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildStatCard(
                          'Questionnaires',
                          nbQuest,
                          Icons.assignment,
                          Colors.blue,
                        )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Rapports',
                            nbRap,
                            Icons.analytics,
                            Colors.teal,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            'Réponses',
                            nbRep,
                            Icons.check_circle,
                            Colors.indigo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Section des avis reçus des établissements
                    const Text(
                      'Tous les avis envoyés par les établissements',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _tousAvisFuture,
                      builder: (context, snap) {
                        if (snap.connectionState != ConnectionState.done) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final avis = snap.data ?? [];
                        if (avis.isEmpty) {
                          return const Text('Aucun avis trouvé.');
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount: avis.length,
                          itemBuilder: (context, idx) {
                            final a = avis[idx];
                            return Card(
                              child: ListTile(
                                title: Text(a['contenu'] ?? ''),
                                subtitle: Text('Établissement: ' +
                                    (a['etablissementNom'] ?? '') +
                                    '\nDate: ' +
                                    (a['date'] ?? '')),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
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
