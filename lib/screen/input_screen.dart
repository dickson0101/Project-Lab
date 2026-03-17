import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:lee_wen_zhe_dickson_b250052a/screen/poster_screen.dart';
import 'package:lee_wen_zhe_dickson_b250052a/services/image_generation_services.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key, required this.title});

  final String title;

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();

  int _tripDuration = 3;
  int _participants = 2;
  String _travelType = 'Budget';

  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash-lite',
    generationConfig: GenerationConfig(
      temperature: 0.7,
    ),
  );

  @override
  void initState() {
    super.initState();
    _budgetController.text = '2000';
  }

  Future<void> _generatePosterAndSuggestion({
    required String imagePrompt,
    required String suggestionPrompt,
  }) async {
    try {
      Uint8List generatedPoster =
          await ImageGenerationService.generateImage(imagePrompt);

      final response = await model.generateContent([
        Content.text(suggestionPrompt),
      ]);

      final String suggestion = response.text ?? '{}';

      if (!mounted) return;

      Navigator.pop(context);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PosterScreen(
            image: generatedPoster,
            suggestion: suggestion,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.blue),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.blue, width: 1.5),
      ),
    );
  }

  Widget _buildStepperCard({
    required String title,
    required String valueText,
    required IconData icon,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: onMinus,
                icon: const Icon(Icons.remove),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.blue.shade50,
                  foregroundColor: Colors.blue,
                  padding: const EdgeInsets.all(14),
                ),
              ),
              Text(
                valueText,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                onPressed: onPlus,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _destinationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Plan Your Dream Trip',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Adjust your travel details and let AI generate a poster with personalised suggestions.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              _buildStepperCard(
                title: 'Trip Duration',
                valueText: '$_tripDuration days',
                icon: Icons.calendar_today,
                onMinus: () {
                  if (_tripDuration > 1) {
                    setState(() {
                      _tripDuration--;
                    });
                  }
                },
                onPlus: () {
                  setState(() {
                    _tripDuration++;
                  });
                },
              ),

              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _budgetController,
                  keyboardType: TextInputType.number,
                  decoration: _buildInputDecoration(
                    label: 'Travel Budget',
                    hint: 'Enter amount e.g. 2000',
                    icon: Icons.account_balance_wallet,
                  ).copyWith(
                    prefixText: 'RM ',
                  ),
                ),
              ),

              _buildStepperCard(
                title: 'Number of Participants',
                valueText: '$_participants',
                icon: Icons.people,
                onMinus: () {
                  if (_participants > 1) {
                    setState(() {
                      _participants--;
                    });
                  }
                },
                onPlus: () {
                  setState(() {
                    _participants++;
                  });
                },
              ),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _destinationController,
                      decoration: _buildInputDecoration(
                        label: 'Destination of Choice',
                        hint: 'Example: Tokyo, Japan',
                        icon: Icons.location_on,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _travelType,
                      decoration: _buildInputDecoration(
                        label: 'Type of Travel',
                        hint: 'Select travel type',
                        icon: Icons.flight_takeoff,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Budget',
                          child: Text('Budget'),
                        ),
                        DropdownMenuItem(
                          value: 'Mid-Range',
                          child: Text('Mid-Range'),
                        ),
                        DropdownMenuItem(
                          value: 'Luxury',
                          child: Text('Luxury'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _travelType = value;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () async {
                    final String destination =
                        _destinationController.text.trim();
                    final String budget = _budgetController.text.trim();

                    if (destination.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter your destination.'),
                        ),
                      );
                      return;
                    }

                    if (budget.isEmpty || int.tryParse(budget) == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a valid budget number.'),
                        ),
                      );
                      return;
                    }

                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );

                    final String tripDuration = '$_tripDuration days';
                    final String travelBudget = 'RM $budget';
                    final String participants = _participants.toString();

                    final String imagePrompt =
                        "Create a professional travel poster for a trip to $destination. "
                        "The trip duration is $tripDuration, "
                        "the budget is $travelBudget, "
                        "for $participants participants, "
                        "with a $_travelType travel style. "
                        "Make it attractive, modern, colorful, and suitable for a travel planner app.";

                    final String suggestionPrompt = """
A user is planning a trip with the following details:
Destination: $destination
Trip Duration: $tripDuration
Budget: $travelBudget
Participants: $participants
Type of Travel: $_travelType

Return ONLY valid JSON.

Structure:
{
  "summary": "",
  "places_to_visit": [],
  "activities": [],
  "budget_tips": [],
  "travel_tips": []
}

Do not include markdown.
Do not include extra explanation.
The response must start with { and end with }.
Use simple English.
""";

                    await _generatePosterAndSuggestion(
                      imagePrompt: imagePrompt,
                      suggestionPrompt: suggestionPrompt,
                    );
                  },
                  label: const Text(
                    'Generate Travel Plan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Center(
                child: Text(
                  'AI-generated poster + personalised travel suggestions',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}