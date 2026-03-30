import 'package:flutter/material.dart';
import 'dart:math';
import 'gemini_service.dart';
import 'results_page.dart';

void main() {
  runApp(const TiebreakerApp());
}

class TiebreakerApp extends StatelessWidget {
  const TiebreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Tiebreaker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TiebreakerHomePage(),
    );
  }
}

class TiebreakerHomePage extends StatefulWidget {
  const TiebreakerHomePage({super.key});

  @override
  State<TiebreakerHomePage> createState() => _TiebreakerHomePageState();
}

class _TiebreakerHomePageState extends State<TiebreakerHomePage> {
  final TextEditingController _questionController = TextEditingController();
  final List<String> _options = [];
  final List<OptionAnalysis> _analyses = [];
  final GeminiService _geminiService = GeminiService();
  bool _isLoadingAi = false;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _getAiSuggestions() async {
    final question = _questionController.text.trim();
    if (question.isEmpty) return;

    setState(() {
      _isLoadingAi = true;
      _options.clear();
      _analyses.clear();
    });

    final extractedOptions = _extractOptionsFromQuestion(question);
    
    List<String> finalOptions;
    
    if (extractedOptions.length >= 2) {
      finalOptions = extractedOptions;
    } else {
      final aiGeneratedOptions = await _geminiService.generateOptionsFromQuestion(question);
      finalOptions = aiGeneratedOptions;
    }
    
    setState(() {
      _options.addAll(finalOptions);
      _isLoadingAi = false;
      _questionController.clear();
    });

    if (_options.isNotEmpty) {
      setState(() {
        _isLoadingAi = true;
      });
      
      try {
        final analyses = await _geminiService.generateDetailedAnalysis(question, _options)
            .timeout(const Duration(seconds: 30), onTimeout: () {
          // Return fallback analyses on timeout
          return _options.map((option) => OptionAnalysis(
            option: option,
            pros: ['Request timed out'],
            cons: ['Please try again'],
            strengths: ['Service slow'],
            weaknesses: ['Timeout occurred'],
            opportunities: ['Retry later'],
            threats: ['Network issue'],
          )).toList();
        });
        
        setState(() {
          _isLoadingAi = false;
        });
        
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ResultsPage(
                question: question,
                options: _options,
                analyses: analyses,
                geminiService: _geminiService,
              ),
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isLoadingAi = false;
        });
        // Show error message but still navigate with fallback data
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('API error: Using fallback analysis'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
          
          // Navigate with fallback data
          final fallbackAnalyses = _options.map((option) => OptionAnalysis(
            option: option,
            pros: ['API error occurred'],
            cons: ['Service unavailable'],
            strengths: ['Try again later'],
            weaknesses: ['API issue'],
            opportunities: ['Wait and retry'],
            threats: ['Service down'],
          )).toList();
          
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ResultsPage(
                question: question,
                options: _options,
                analyses: fallbackAnalyses,
                geminiService: _geminiService,
              ),
            ),
          );
        }
      }
    }
  }

  List<String> _extractOptionsFromQuestion(String question) {
    String cleaned = question
        .toLowerCase()
        .replaceAll(RegExp(r'[?.,!]'), ' ')
        .replaceAll(RegExp(r'\b(what|where|when|why|how|should|would|could|can|do|does|did|is|are|was|were|will|shall|may|might|must|need|want|like|prefer|think|know|have|has|had|get|got|buy|purchase|choose|pick|select|eat|go|to|the|a|an|i|you|he|she|it|we|they|me|him|her|us|them|my|your|his|her|its|our|their)\b'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    
    final rawOptions = cleaned
        .split(RegExp(r'\b(or|vs|versus)\b|,', caseSensitive: false))
        .map((opt) => opt.trim())
        .where((opt) => opt.isNotEmpty && opt.length >= 2)
        .toList();
    
    final cleanedOptions = rawOptions.map((opt) {
      return opt
          .trim()
          .split(' ')
          .where((word) => word.isNotEmpty)
          .map((word) => word[0].toUpperCase() + word.substring(1))
          .join(' ');
    }).where((opt) => opt.isNotEmpty).toList();
    
    return cleanedOptions.length >= 2 ? cleanedOptions : [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('The Tiebreaker'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.grey.shade900,
                Colors.black,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Having a hard time deciding?',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Let AI provide pros, cons, a comparison table, and a SWOT analysis.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade600),
                  ),
                  child: TextField(
                    controller: _questionController,
                    decoration: const InputDecoration(
                      labelText: 'What decision are you trying to make?',
                      labelStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isLoadingAi ? null : _getAiSuggestions,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF238636), // GitHub green
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoadingAi
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Help Me Decide',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
