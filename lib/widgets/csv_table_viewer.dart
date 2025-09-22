import 'package:flutter/material.dart';
import 'package:csv/csv.dart';

class CsvTableViewer extends StatelessWidget {
  final String csvString;
  final String title;

  const CsvTableViewer({
    super.key,
    required this.csvString,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    List<List<dynamic>> rows;
    try {
      rows = const CsvToListConverter().convert(csvString);
    } catch (e) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(
          child: Text(
            'Error parsing CSV data',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    if (rows.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: Text('No data to display')),
      );
    }

    final headers = rows.first.map((e) => e.toString()).toList();
    final dataRows = rows.skip(1).toList();

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DataTable(
              columns: headers.map((header) {
                return DataColumn(
                  label: Text(
                    header,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
              rows: dataRows.map((row) {
                return DataRow(
                  cells: row.map((cell) {
                    return DataCell(
                      Text(cell.toString()),
                    );
                  }).toList(),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

