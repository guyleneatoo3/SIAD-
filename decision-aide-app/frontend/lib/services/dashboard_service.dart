import 'dart:convert';

import '../modeles/dashboard_model.dart';
import 'api_service.dart';

class DashboardService {
  final ApiService _api = ApiService();

  Future<List<DashboardModel>> listerDashboards() async {
    final res = await _api.get('/api/dashboards');
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
      return data.map((e) => DashboardModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> creerDashboard(DashboardModel dashboard) async {
    final res = await _api.post('/api/dashboards', dashboard.toJson());
    return res.statusCode == 201 || res.statusCode == 200;
  }
}
