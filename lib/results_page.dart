import 'package:flutter/material.dart';
import 'gemini_service.dart';

class ResultsPage extends StatefulWidget {
  final String question;
  final List<String> options;
  final List<OptionAnalysis> analyses;
  final GeminiService geminiService;

  const ResultsPage({
    super.key,
    required this.question,
    required this.options,
    required this.analyses,
    required this.geminiService,
  });

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  late List<bool> _expandedOptions;
  late List<Map<String, bool>> _expandedSections;

  @override
  void initState() {
    super.initState();
    // Default to expanded so users can see the analysis immediately
    _expandedOptions = List.filled(widget.options.length, true);
    _expandedSections = List.generate(
      widget.options.length,
      (index) => {
        'pros': true,
        'cons': true,
        'swot': true,
      },
    );
  }

  void _toggleOptionExpanded(int index) {
    setState(() {
      _expandedOptions[index] = !_expandedOptions[index];
    });
  }

  void _toggleSectionExpanded(int optionIndex, String sectionType) {
    setState(() {
      final currentValue = _expandedSections[optionIndex][sectionType] ?? true;
      _expandedSections[optionIndex][sectionType] = !currentValue;
    });
  }

  Widget _buildSection(String title, List<String> items, Color color, int optionIndex, String sectionType) {
    final isExpanded = _expandedSections[optionIndex][sectionType] ?? true;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with toggle button
          GestureDetector(
            onTap: () => _toggleSectionExpanded(optionIndex, sectionType),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: color,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: Colors.grey),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(color: Colors.white)),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSwotSection(OptionAnalysis analysis, int optionIndex) {
    final isExpanded = _expandedSections[optionIndex]['swot'] ?? true;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF238636).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF238636).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with toggle button
          GestureDetector(
            onTap: () => _toggleSectionExpanded(optionIndex, 'swot'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Text(
                    '📊 SWOT Analysis',
                    style: TextStyle(
                      color: Color(0xFF238636),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF238636),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: Colors.grey),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSwotItem('💪 Strengths', analysis.strengths),
                  const SizedBox(height: 8),
                  _buildSwotItem('⚠️ Weaknesses', analysis.weaknesses),
                  const SizedBox(height: 8),
                  _buildSwotItem('🌟 Opportunities', analysis.opportunities),
                  const SizedBox(height: 8),
                  _buildSwotItem('🚨 Threats', analysis.threats),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSwotItem(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 2, left: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(color: Colors.white)),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Analysis Results',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Container(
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Question display
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF238636).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF238636).withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Question:',
                        style: TextStyle(
                          color: const Color(0xFF238636),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.question,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Options with analysis
                ...widget.options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  final analysis = index < widget.analyses.length ? widget.analyses[index] : null;
                  final isExpanded = _expandedOptions[index];
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade800,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade600),
                    ),
                    child: Column(
                      children: [
                        // Option header - no arrow
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Analysis content - always show
                        const Divider(color: Colors.grey, height: 1),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Always show analysis with toggle buttons
                              _buildSection('✅ Pros', 
                                analysis?.pros ?? ['Loading analysis...'], 
                                Colors.green, index, 'pros'),
                              const SizedBox(height: 12),
                              _buildSection('❌ Cons', 
                                analysis?.cons ?? ['Loading analysis...'], 
                                Colors.red, index, 'cons'),
                              const SizedBox(height: 12),
                              _buildSwotSection(
                                analysis ?? OptionAnalysis(
                                  option: widget.options[index],
                                  pros: ['Loading...'],
                                  cons: ['Loading...'],
                                  strengths: ['Loading...'],
                                  weaknesses: ['Loading...'],
                                  opportunities: ['Loading...'],
                                  threats: ['Loading...'],
                                ), index),
                              const SizedBox(height: 16),
                              // Choose this option button
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () {
                                    Navigator.pop(context, option);
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF238636),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  child: Text('Choose $option'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                
                // Back button at bottom
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Make Another Decision'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF238636), // GitHub green
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
