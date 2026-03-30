import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/decisions_service.dart';
import 'results_screen.dart';

class ProcessingScreen extends StatefulWidget {
  final String searchTerm;
  const ProcessingScreen({super.key, required this.searchTerm});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ds = Provider.of<DecisionsService>(context, listen: false);

      await ds.analyzeDecision(widget.searchTerm);

      if (mounted) {
        if (ds.errorMessage == null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ResultsScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ds.errorMessage!)),
          );
          Navigator.pop(context);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
