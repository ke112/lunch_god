import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/menu_item.dart';
import '../models/history_record.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Future<List<MenuItem>> getMenus() async {
    final response = await http.get(Uri.parse(ApiConfig.menusEndpoint));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((e) => MenuItem.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load menus: ${response.statusCode}');
    }
  }

  Future<MenuItem> addMenu(String name) async {
    final response = await http.post(
      Uri.parse(ApiConfig.menusEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name}),
    );

    if (response.statusCode == 201) {
      return MenuItem.fromJson(json.decode(response.body));
    } else {
      final error = json.decode(response.body);
      throw Exception(error['error'] ?? 'Failed to add menu');
    }
  }

  Future<bool> deleteMenu(String id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.menusEndpoint}/$id'),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to delete menu: ${response.statusCode}');
    }
  }

  Future<DecideResponse> decide() async {
    final response = await http.post(
      Uri.parse(ApiConfig.decideEndpoint),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return DecideResponse.fromJson(json.decode(response.body));
    } else {
      final error = json.decode(response.body);
      throw Exception(error['error'] ?? 'Failed to make decision');
    }
  }

  Future<List<HistoryRecord>> getHistory({int days = 5}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.historyEndpoint}?days=$days'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((e) => HistoryRecord.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load history: ${response.statusCode}');
    }
  }
}
