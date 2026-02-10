import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:finsight/core/models/transaction_model.dart';
import 'package:finsight/core/utils/env.dart';

class GeminiService {
  static final GeminiService instance = GeminiService._();

  GeminiService._();

  Future<Map<String, dynamic>?> analyzeReceipt(XFile imageFile) async {
    final apiKey = Env.geminiKey;
    if (apiKey.isEmpty) {
      debugPrint("Gemini API Key is empty");
      return null;
    }

    try {
      // Use gemini-1.5-flash for speed and multimodal capabilities
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);
      final imageBytes = await imageFile.readAsBytes();
      final content = [
        Content.multi([
          TextPart(
            "Analyze this receipt and extract: total amount, date, merchant name, and likely category. Return ONLY JSON format: {\"amount\": 0.0, \"date\": \"YYYY-MM-DD\", \"merchant\": \"String\", \"category\": \"String\"}",
          ),
          DataPart('image/jpeg', imageBytes),
        ]),
      ];

      final response = await model.generateContent(content);
      final text = response.text;

      if (text != null) {
        // Clean markdown code blocks if any
        final cleanText = text
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
        return jsonDecode(cleanText);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Gemini Analysis Error: $e");
      }
    }
    return null;
  }

  Future<String?> generateInsight(
    List<TransactionModel> transactions, {
    String language = 'en',
  }) async {
    final apiKey = Env.geminiKey;
    if (apiKey.isEmpty) return "AI Configuration Error: API Key missing.";

    if (transactions.isEmpty) return "No transactions to analyze.";

    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);

      // Convert transactions to a structured JSON string for better AI understanding
      final transactionsJson = jsonEncode(
        transactions
            .map(
              (t) => {
                'date': t.date.toIso8601String().split('T')[0],
                'category': t.category,
                'amount': t.amount.toInt(),
                'type': t.type.toLowerCase(),
                'title': t.title,
              },
            )
            .toList(),
      );

      final promptLanguage = language == 'id' ? 'Indonesian' : 'English';
      final prompt =
          """
Analyze the following financial transactions provided in JSON format. 
Provide 3 short, actionable financial tips in $promptLanguage using bullet points. 
Be concise and focus on spending patterns or potential savings.

Transactions:
$transactionsJson
""";

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text;
    } catch (e) {
      if (kDebugMode) print("Gemini Insight Error: $e");
      return "Unable to generate insights at this time. Please check your internet connection and API Key.";
    }
  }
}
