// lib/data_service.dart

import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'sync_site.dart';

class DataService {

  // NEW METHOD: Loads and returns the raw CSV rows.
  Future<List<List<dynamic>>> loadRawSyncData() async {
    try {
      final rawCsv = await rootBundle.loadString('assets/datas.csv');
      final List<List<dynamic>> listData =
      const CsvToListConverter(fieldDelimiter: ';').convert(rawCsv);

      if (listData.length < 2) return []; // No data rows
      return listData.sublist(1); // Return data rows, skipping the header
    } catch (e) {
      print('Error in DataService loading raw data: $e');
      throw Exception('Failed to load raw sync data from CSV.');
    }
  }

  // This method can still exist but is no longer used by the main screen.
  // It's inefficient for large datasets as it creates all objects at once.
  Future<List<SyncSite>> loadAllSyncSites() async {
    final dataRows = await loadRawSyncData();
    return dataRows.map((row) => SyncSite.fromCsvRow(row)).toList();
  }
}
