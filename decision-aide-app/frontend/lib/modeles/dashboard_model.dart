class DashboardModel {
  final int id;
  final String titre;
  final String description;
  final String? auteurNom;
  final DateTime? dateCreation;

  DashboardModel({
    required this.id,
    required this.titre,
    required this.description,
    this.auteurNom,
    this.dateCreation,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) => DashboardModel(
        id: json['id'] as int,
        titre: json['titre'] as String? ?? '',
        description: json['description'] as String? ?? '',
        auteurNom: json['auteurNom'] as String?,
        dateCreation: json['dateCreation'] != null
            ? DateTime.parse(json['dateCreation'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'titre': titre,
        'description': description,
        'auteurNom': auteurNom,
        'dateCreation': dateCreation?.toIso8601String(),
      };
}
