import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/decisions_result.dart';

class DecisionsService extends ChangeNotifier {
  DecisionsResult? currentResult;
  bool isloading = false;
  String? errorMessage;

  final String _apikey = "";

  Future<void> analyzeDecision(String decisionPrompt) async {
    isloading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final model = GenerativeModel(model: 'gemini 2.5-flash', apiKey: _apikey);
      final prompt = '''
you are an expert decision-maker assistant. the user trying to make a decision: "$decisionPrompt".
please provide exactly 3 sections using these specific headers:
#### Pros and Cons
Provide a detailed Pros and cons list.
#### Comparison Table
If applicable, provide a table comparing the main alternatives.
#### SWOT Analysis
Provide a SWOT (Strengths, Weaknesses, Opportunities, Threats) analysis of the decision.

Ensure the markdown is well-formatted and easy to read. Do not include extra text outside of these headers.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final responseText = response.text ?? '';
      
      currentResult = _parseResponse(responseText, decisionPrompt);
    } catch (e) {
      errorMessage = 'Failed: $e';
    } finally {
      isloading = false;
      notifyListeners();
    }
  }

  DecisionsResult _parseResponse(String text, String decision) {
    final parts = text.split('####');
    return DecisionsResult(
      decisions: decision,
      prosAndCons: parts.length > 1 ? parts[1].trim() : text,
      comparisonTable: parts.length > 2 ? parts[2].trim() : "No table provided",
      swotAnalysis: parts.length > 3 ? parts[3].trim() : "No SWOT analysis provided",
    );
  }
}
