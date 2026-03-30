import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:convert';

class OptionAnalysis {
  final String option;
  final List<String> pros;
  final List<String> cons;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> opportunities;
  final List<String> threats;

  OptionAnalysis({
    required this.option,
    required this.pros,
    required this.cons,
    required this.strengths,
    required this.weaknesses,
    required this.opportunities,
    required this.threats,
  });
}

class GeminiService {
  static const String _apiKey = 'PUT YOUR API KEY HERE'; // Replace with new API key
  late GenerativeModel _model;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  GeminiService() {
    _initialize();
  }

  void _initialize() {
    if (_apiKey.isNotEmpty) {
      _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );
      _isInitialized = true;
    }
  }

  Future<String> generateResponse(String prompt) async {
    if (!_isInitialized) {
      return 'Please set your Gemini API key in the gemini_service.dart file.';
    }

    try {
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      return response.text ?? 'No response received.';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  Future<List<String>> generateOptionsFromQuestion(String question) async {
    if (!_isInitialized) {
      return ['Please set your Gemini API key in the gemini_service.dart file.'];
    }

    try {
      final prompt = '''
Based on this question: "$question"

Generate 3-5 specific, practical options that would help answer this question.
Return ONLY the options, one per line, without numbering or extra text.
Make them diverse and actionable options.

Examples:
- For "what laptop to buy": MacBook Pro, Dell XPS, Lenovo ThinkPad
- For "where to eat dinner": Italian restaurant, Sushi bar, Mexican cantina
- For "what movie to watch": Action thriller, Romantic comedy, Sci-fi epic
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      final suggestions = response.text?.split('\n')
          .where((line) => line.trim().isNotEmpty)
          .map((line) => line.trim())
          .toList() ?? [];
      
      return suggestions.take(5).toList();
    } catch (e) {
      return ['Error generating options: ${e.toString()}'];
    }
  }

  Future<List<OptionAnalysis>> generateDetailedAnalysis(String question, List<String> options) async {
    if (!_isInitialized) {
      return [];
    }

    try {
      final optionsText = options.map((opt) => '- $opt').join('\n');
      final prompt = '''
For the decision: "$question"

Analyze these options:
$optionsText

For EACH option, provide:
1. **Pros**: 3-5 advantages
2. **Cons**: 3-5 disadvantages  
3. **SWOT**: Strengths, Weaknesses, Opportunities, Threats

Respond ONLY with JSON. No questions, no extra text.
Format:
[
  {
    "option": "Option name",
    "pros": ["advantage 1", "advantage 2"],
    "cons": ["disadvantage 1", "disadvantage 2"],
    "strengths": ["strength 1"],
    "weaknesses": ["weakness 1"],
    "opportunities": ["opportunity 1"],
    "threats": ["threat 1"]
  }
]
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      final responseText = response.text ?? '';

      print('Gemini response: $responseText');
      print('Response length: ${responseText.length}');

      try {
        final analyses = _parseAnalysisResponse(responseText);
        return analyses;
      } catch (e) {
        print('Parsing failed: $e');
        return options.map((option) => OptionAnalysis(
          option: option,
          pros: ['Analysis failed'],
          cons: ['Analysis failed'],
          strengths: ['Analysis failed'],
          weaknesses: ['Analysis failed'],
          opportunities: ['Analysis failed'],
          threats: ['Analysis failed'],
        )).toList();
      }
    } catch (e) {
      print('Analysis generation failed: $e');
      // Return fallback analysis instead of empty list
      return options.map((option) => OptionAnalysis(
        option: option,
        pros: ['API rate limit exceeded - analysis unavailable'],
        cons: ['Please wait 1 minute and try again'],
        strengths: ['Service temporarily unavailable'],
        weaknesses: ['API quota exceeded'],
        opportunities: ['Try again shortly'],
        threats: ['Rate limiting prevents analysis'],
      )).toList();
    }
  }

  List<OptionAnalysis> _parseAnalysisResponse(String responseText) {
    try {
      // Clean the response text to extract JSON
      final jsonStart = responseText.indexOf('[');
      final jsonEnd = responseText.lastIndexOf(']') + 1;
      
      if (jsonStart == -1 || jsonEnd == 0) {
        throw FormatException('No JSON found in response');
      }
      
      final jsonString = responseText.substring(jsonStart, jsonEnd);
      final List<dynamic> jsonData = json.decode(jsonString);
      
      final analyses = <OptionAnalysis>[];
      
      for (final item in jsonData) {
        analyses.add(OptionAnalysis(
          option: item['option'] ?? 'Unknown Option',
          pros: List<String>.from(item['pros'] ?? ['No pros available']).isEmpty 
              ? ['No pros provided'] 
              : List<String>.from(item['pros']),
          cons: List<String>.from(item['cons'] ?? ['No cons available']).isEmpty 
              ? ['No cons provided'] 
              : List<String>.from(item['cons']),
          strengths: List<String>.from(item['strengths'] ?? ['No strengths available']).isEmpty 
              ? ['No strengths provided'] 
              : List<String>.from(item['strengths']),
          weaknesses: List<String>.from(item['weaknesses'] ?? ['No weaknesses available']).isEmpty 
              ? ['No weaknesses provided'] 
              : List<String>.from(item['weaknesses']),
          opportunities: List<String>.from(item['opportunities'] ?? ['No opportunities available']).isEmpty 
              ? ['No opportunities provided'] 
              : List<String>.from(item['opportunities']),
          threats: List<String>.from(item['threats'] ?? ['No threats available']).isEmpty 
              ? ['No threats provided'] 
              : List<String>.from(item['threats']),
        ));
      }
      
      return analyses;
    } catch (e) {
      // If JSON parsing fails, create basic analysis for each option
      print('JSON parsing error: $e');
      print('Response text: $responseText');
      
      // Return empty list to trigger fallback
      return [];
    }
  }
}
