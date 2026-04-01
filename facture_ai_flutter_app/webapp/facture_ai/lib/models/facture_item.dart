class FactureItem {
  final String description;
  final double quantite;
  final double prixUnitaire;
  final double total;

  FactureItem({
    required this.description,
    required this.quantite,
    required this.prixUnitaire,
    required this.total,
  });

  factory FactureItem.fromJson(Map<String, dynamic> json) {
    final quantite = _parseDouble(json['quantite']);
    final prix = _parseDouble(json['prix_unitaire']);
    final total = quantite * prix;

    return FactureItem(
      description: json['description']?.toString() ?? 'Article',
      quantite: quantite,
      prixUnitaire: prix,
      total: total,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Gérer les virgules et points
      final cleaned = value.replaceAll(',', '.').replaceAll(' ', '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() => {
        'description': description,
        'quantite': quantite,
        'prix_unitaire': prixUnitaire,
        'total': total,
      };

  @override
  String toString() =>
      'FactureItem(desc: $description, qte: $quantite, prix: $prixUnitaire, total: $total)';
}

class FactureResult {
  final List<FactureItem> items;
  final double totalGlobal;
  final String? devise;
  final String? numeroFacture;
  final String? dateFacture;
  final String? fournisseur;
  final String rawResponse;

  FactureResult({
    required this.items,
    required this.totalGlobal,
    this.devise,
    this.numeroFacture,
    this.dateFacture,
    this.fournisseur,
    required this.rawResponse,
  });

  factory FactureResult.fromJson(Map<String, dynamic> json, String rawResponse) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];
    final items = itemsJson
        .map((item) => FactureItem.fromJson(item as Map<String, dynamic>))
        .toList();

    // Calculer le total global depuis les items
    final totalCalcule = items.fold(0.0, (sum, item) => sum + item.total);

    // Utiliser le total de l'API si disponible, sinon calculer
    double totalGlobal = totalCalcule;
    if (json['total_global'] != null) {
      final apiTotal = FactureItem._parseDouble(json['total_global']);
      if (apiTotal > 0) totalGlobal = apiTotal;
    }

    return FactureResult(
      items: items,
      totalGlobal: totalGlobal,
      devise: json['devise']?.toString() ?? 'MAD',
      numeroFacture: json['numero_facture']?.toString(),
      dateFacture: json['date']?.toString(),
      fournisseur: json['fournisseur']?.toString(),
      rawResponse: rawResponse,
    );
  }
}
