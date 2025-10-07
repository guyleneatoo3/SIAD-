import 'dart:convert';

import 'package:decision_aide_frontend/modeles/decision.dart';
import 'package:flutter/material.dart';
import '../../routes.dart';
import '../../services/api_service.dart';
import '../../services/etablissement_service.dart';
import '../../services/rapport_service.dart';
import '../../modeles/utilisateur.dart';
// Removed unused import '../../modeles/rapport.dart';

class DashboardEtablissement extends StatefulWidget {
  const DashboardEtablissement({super.key});

  @override
  State<DashboardEtablissement> createState() => _DashboardEtablissementState();
}

class _DashboardEtablissementState extends State<DashboardEtablissement> {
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
  // ... existing methods ...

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

  // Removed unused _buildStatCard helper to satisfy analyzer.

  final ApiService _api = ApiService();
  late Future<Map<String, dynamic>?> _profilFuture;
  Future<List<Map<String, dynamic>>>? _avisEnvoyesFuture;

  @override
  void initState() {
    super.initState();
    _profilFuture = _api.profilActuel();
    // Initialisation de la liste des avis envoyés (par défaut null, sera chargé après récupération du profil)
    _avisEnvoyesFuture = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord - Établissement'),
        backgroundColor: Colors.blue[700],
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
          final nomComplet = profil?['nomComplet'] ?? 'Établissement';
          final etablissementNom =
              profil?['etablissementNom'] ?? 'Établissement';
          final etabId = profil?['etablissementId'];
          // Charger les avis envoyés si pas déjà fait
          if (_avisEnvoyesFuture == null && etabId != null) {
            _avisEnvoyesFuture =
                RapportService().listerAvisParType("ETAB_TO_INSPECTION");
          }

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
                          backgroundColor: Colors.blue[600],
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
                                etablissementNom,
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
                  'Gestion de l\'Établissement',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Grille des actions responsive
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2;
                    if (constraints.maxWidth > 900) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth > 600) {
                      crossAxisCount = 3;
                    }
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.2,
                      children: [
                        _buildActionCard(
                          'Gérer les élèves',
                          Icons.school,
                          Colors.green,
                          () => _showCrudDialog(context, 'eleve', etabId),
                        ),
                        _buildActionCard(
                          'Gérer les enseignants',
                          Icons.person,
                          Colors.indigo,
                          () => _showCrudDialog(context, 'enseignant', etabId),
                        ),
                        // Bloc des avis envoyés à l'inspection
                        Card(
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Avis envoyés',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                FutureBuilder<List<Map<String, dynamic>>>(
                                  future: _avisEnvoyesFuture,
                                  builder: (context, snap) {
                                    if (snap.connectionState !=
                                        ConnectionState.done) {
                                      return const Center(
                                          child: CircularProgressIndicator());
                                    }
                                    final avis = snap.data ?? [];
                                    if (avis.isEmpty) {
                                      return const Text('Aucun avis envoyé.');
                                    }
                                    return ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: avis.length,
                                      itemBuilder: (context, idx) {
                                        final a = avis[idx];
                                        return Card(
                                          child: ListTile(
                                            title: Text(a['contenu'] ?? ''),
                                            subtitle: Text(
                                                'Date: ' + (a['date'] ?? '')),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        _buildActionCard(
                          'Décisions publiées',
                          Icons.campaign,
                          Colors.orange,
                          () =>
                              Navigator.pushNamed(context, RoutesApp.decisions),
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
                          'Envoyer un commentaire à l\'inspection',
                          Icons.send,
                          Colors.red,
                          () => _showCommentDialog(context, etabId),
                        ),
                      ],
                    );
                  },
                ),
                // ...existing code for rest of dashboard...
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

  void _showCrudDialog(BuildContext context, String type, int? etabId) {
    if (etabId == null) {
      // Affiche une erreur si l'id établissement est absent
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Erreur'),
          content: Text(
              "Impossible d'ouvrir la gestion : identifiant établissement manquant dans le profil."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    // Log pour debug
    // ignore: avoid_print
    print('Ouverture CRUD $type pour etabId=$etabId');
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          width: 700,
          child: _CrudTable(type: type, etabId: etabId),
        ),
      ),
    );
  }

  Future<void> _showCommentDialog(BuildContext context, int? etabId) async {
    final TextEditingController controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Envoyer un commentaire à l\'inspection'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: 'Votre commentaire'),
          maxLines: 4,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: Text('Envoyer')),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty && etabId != null) {
      // Récupérer le nom de l'établissement pour l'auteur
      final profil = await _profilFuture;
      final auteurNom = profil?['nomComplet'] ?? 'Établissement';
      // Appeler le service pour envoyer l'avis à l'inspection
      print("auteur : " + auteurNom);
      final success = await RapportService().ajouterAvis(
        rapportId: etabId,
        contenu: result.trim(),
        auteurNom: auteurNom,
        type: 'ETAB_TO_INSPECTION',
      );
      if (success) {
        setState(() {
          _avisEnvoyesFuture =
              RapportService().listerAvisParType('ETAB_TO_INSPECTION');
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(success
                ? 'Commentaire envoyé à l\'inspection'
                : 'Échec de l\'envoi du commentaire')),
      );
    }
  }
}

class _CrudTable extends StatefulWidget {
  final String type; // 'eleve' ou 'enseignant'
  final int etabId;
  const _CrudTable({required this.type, required this.etabId});

  @override
  State<_CrudTable> createState() => _CrudTableState();
}

class _CrudTableState extends State<_CrudTable> {
  late Future<List<UtilisateurModele>> _futureList;
  final _service = EtablissementService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _futureList = widget.type == 'eleve'
          ? _service.listerEleves(widget.etabId)
          : _service.listerEnseignants(widget.etabId);
    });
  }

  void _editUser(BuildContext context, [UtilisateurModele? user]) async {
    final isEleve = widget.type == 'eleve';
    final result = await showDialog<UtilisateurModele>(
      context: context,
      builder: (context) => _UserEditDialog(user: user, isEleve: isEleve),
    );
    if (result != null) {
      if (user == null) {
        // Ajout
        if (isEleve) {
          await _service.ajouterEleve(widget.etabId, result);
        } else {
          await _service.ajouterEnseignant(widget.etabId, result);
        }
      } else {
        // Edition
        if (isEleve) {
          await _service.modifierEleve(widget.etabId, result);
        } else {
          await _service.modifierEnseignant(widget.etabId, result);
        }
      }
      _load();
    }
  }

  void _deleteUser(int id) async {
    final isEleve = widget.type == 'eleve';
    if (isEleve) {
      await _service.supprimerEleve(widget.etabId, id);
    } else {
      await _service.supprimerEnseignant(widget.etabId, id);
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final isEleve = widget.type == 'eleve';
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEleve ? 'Gestion des élèves' : 'Gestion des enseignants',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text('Ajouter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _editUser(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<UtilisateurModele>>(
            future: _futureList,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final users = snap.data!;
              if (users.isEmpty) {
                return Center(child: Text('Aucun utilisateur trouvé.'));
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text('Nom complet')),
                    DataColumn(label: Text('Email')),
                    DataColumn(label: Text('Matricule')),
                    DataColumn(label: Text('Actif')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: users
                      .map((u) => DataRow(cells: [
                            DataCell(Text(u.nomComplet)),
                            DataCell(Text(u.email ?? '')),
                            DataCell(Text(u.matricule ?? '')),
                            DataCell(Icon(u.actif ? Icons.check : Icons.close,
                                color: u.actif ? Colors.green : Colors.red)),
                            DataCell(Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  tooltip: 'Modifier',
                                  onPressed: () => _editUser(context, u),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  tooltip: 'Supprimer',
                                  onPressed: () => _deleteUser(u.id),
                                ),
                              ],
                            )),
                          ]))
                      .toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _UserEditDialog extends StatefulWidget {
  final UtilisateurModele? user;
  final bool isEleve;
  const _UserEditDialog({this.user, required this.isEleve});

  @override
  State<_UserEditDialog> createState() => _UserEditDialogState();
}

class _UserEditDialogState extends State<_UserEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _emailController;
  late TextEditingController _matriculeController;
  bool _actif = true;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.user?.nomComplet ?? '');
    _emailController = TextEditingController(text: widget.user?.email ?? '');
    _matriculeController =
        TextEditingController(text: widget.user?.matricule ?? '');
    _actif = widget.user?.actif ?? true;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _matriculeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.user == null
                    ? (widget.isEleve
                        ? 'Ajouter un élève'
                        : 'Ajouter un enseignant')
                    : (widget.isEleve
                        ? 'Modifier un élève'
                        : 'Modifier un enseignant'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(labelText: 'Nom complet'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _matriculeController,
                decoration: const InputDecoration(labelText: 'Matricule'),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _actif,
                onChanged: (v) => setState(() => _actif = v),
                title: Text('Actif'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Annuler'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pop(
                          context,
                          UtilisateurModele(
                            id: widget.user?.id ?? 0,
                            nomComplet: _nomController.text,
                            email: _emailController.text,
                            matricule: _matriculeController.text,
                            role: widget.isEleve ? 'ELEVE' : 'ENSEIGNANT',
                            actif: _actif,
                            etablissementNom: null,
                          ),
                        );
                      }
                    },
                    child: Text('Enregistrer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
