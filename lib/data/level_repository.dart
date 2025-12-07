import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/level_data.dart';

class LevelRepository {
  Future<List<LevelData>> loadLevels() async {
    final String response = await rootBundle.loadString('assets/levels.json');
    final List<dynamic> data = json.decode(response);
    return data.map((json) => LevelData.fromJson(json)).toList();
  }
}
