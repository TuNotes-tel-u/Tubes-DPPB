import 'package:flutter/material.dart';
import '../models/reading.dart';
import '../theme/app_theme.dart';

class ReadingDetailScreen extends StatelessWidget {
  final Reading reading;

  const ReadingDetailScreen({
    super.key,
    required this.reading,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Detail Catatan Bacaan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reading.noteTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Kategori: ${reading.category}'),
              const SizedBox(height: 4),
              Text('Mata Kuliah: ${reading.course}'),
              const Divider(height: 30),
              Text('Status: ${reading.status}'),
              const SizedBox(height: 4),
              Text('Progress: ${reading.progress}%'),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: reading.progress / 100,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
