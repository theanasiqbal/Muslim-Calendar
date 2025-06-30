import 'package:flutter/material.dart';
import 'package:muslim_calendar/commons.dart';

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({Key? key}) : super(key: key);

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  String? selectedLanguage;

  final List<String> languages = ['English', 'Indonesian', 'Malaysian'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor.fromHex('green'),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,

        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 80),

                  // Title
                  const Text(
                    'Help us personalise your experience',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Subtitle
                  const Text(
                    'We\'ll show prayer times, dates, and reminders in your preferred language.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                      height: 1.4,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 80),

                  // Tree with book illustration
                  getAssetImage('language_tree.png', height: 160),

                  const SizedBox(height: 20),

                  // Choose your language text
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Choose your language',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Language dropdown
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedLanguage,
                        hint: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Select',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                        icon: const Padding(
                          padding: EdgeInsets.only(right: 16),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey,
                            size: 24,
                          ),
                        ),
                        isExpanded: true,
                        items: languages.map((String language) {
                          return DropdownMenuItem<String>(
                            value: language,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                language,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedLanguage = newValue;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),

                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: selectedLanguage != null
                          ? () {
                              // Handle continue action
                              print('Selected language: $selectedLanguage');
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedLanguage != null
                            ? const Color(0xFF2E9B44)
                            : const Color(0xFF2E9B44).withOpacity(0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Skip button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () {
                        // Handle skip action
                        print('Skipped language selection');
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Skip for now',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Main trunk continuation
    path.moveTo(size.width / 2, size.height);
    path.lineTo(size.width / 2, size.height * 0.6);

    // Left main branch
    path.moveTo(size.width / 2, size.height * 0.7);
    path.lineTo(size.width * 0.2, size.height * 0.3);

    // Right main branch
    path.moveTo(size.width / 2, size.height * 0.7);
    path.lineTo(size.width * 0.8, size.height * 0.2);

    // Left sub-branches
    path.moveTo(size.width * 0.3, size.height * 0.4);
    path.lineTo(size.width * 0.1, size.height * 0.1);

    path.moveTo(size.width * 0.3, size.height * 0.4);
    path.lineTo(size.width * 0.4, size.height * 0.2);

    // Right sub-branches
    path.moveTo(size.width * 0.7, size.height * 0.3);
    path.lineTo(size.width * 0.9, size.height * 0.1);

    path.moveTo(size.width * 0.7, size.height * 0.3);
    path.lineTo(size.width * 0.6, size.height * 0.1);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
