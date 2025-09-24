import 'dart:convert';
import 'dart:io';

import 'package:finance/definitions.dart';
import 'package:path_provider/path_provider.dart';

class SpendStorage {
  Future<String> _getFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/spends.json";
  }

  Future<List<Spend>> loadSpends() async {
    try {
      final file = File(await _getFilePath());
      if (!file.existsSync()) return [];
      final contents = await file.readAsString();
      final List data = jsonDecode(contents);
      return data.map((e) => Spend.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveSpends(List<Spend> spends) async {
    final file = File(await _getFilePath());
    final data = spends.map((s) => s.toJson()).toList();
    await file.writeAsString(jsonEncode(data));
  }
}
