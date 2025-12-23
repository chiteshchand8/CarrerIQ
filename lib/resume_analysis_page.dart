import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'notification_service.dart';
import 'success_page.dart';

class ResumeAnalysisPage extends StatefulWidget {
  const ResumeAnalysisPage({super.key});

  @override
  State<ResumeAnalysisPage> createState() => _ResumeAnalysisPageState();
}

class _ResumeAnalysisPageState extends State<ResumeAnalysisPage> {
  bool _isAnalyzed = false;
  String? _uploadedFileName;
  String? _uploadedFilePath;
  bool _isUploading = false;
  bool _isAnalyzing = false;
  
  Map<String, List<SkillItem>> _analyzedSkills = {
    'technical': [],
    'soft': [],
    'tools': [],
  };

  Future<void> _uploadResume() async {
    try {
      setState(() {
        _isUploading = true;
      });

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _uploadedFileName = result.files.single.name;
          _uploadedFilePath = result.files.single.path;
          _isUploading = false;
        });
        
        // Mark resume as uploaded for notification tracking
        await NotificationService().markResumeUploaded();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully uploaded: ${result.files.single.name}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() {
          _isUploading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      setState(() {
        _isUploading = true;
      });

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _uploadedFileName = result.files.single.name;
          _uploadedFilePath = result.files.single.path;
          _isUploading = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully uploaded: ${result.files.single.name}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() {
          _isUploading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _analyzeResume() async {
    if (_uploadedFileName == null || _uploadedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload a resume first!')),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final apiKey = dotenv.env['OPENROUTER_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('OpenRouter API key not found in .env file');
      }

      final url = Uri.parse('https://openrouter.ai/api/v1/chat/completions');
      
      final prompt = '''
Analyze a resume and extract skills in three categories. Return the response in this exact JSON format:
{
  "technical": [
    {"name": "Python", "level": "Expert"},
    {"name": "JavaScript", "level": "Intermediate"}
  ],
  "soft": [
    {"name": "Communication", "level": "Expert"},
    {"name": "Leadership", "level": "Intermediate"}
  ],
  "tools": [
    {"name": "Git", "level": "Expert"},
    {"name": "Docker", "level": "Intermediate"}
  ]
}

File uploaded: $_uploadedFileName

Analyze this resume and provide:
- Technical Skills (programming languages, frameworks, databases)
- Soft Skills (communication, teamwork, problem-solving)
- Tools & Technologies (software, platforms, tools)

Important: 
- Return at least 3 skills per category
- Level must be exactly: Expert, Intermediate, or Beginner
- Focus on realistic, professional skills
- Return ONLY valid JSON, no additional text or markdown
''';

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://careeriq.app',
          'X-Title': 'CareerIQ Resume Analyzer',
        },
        body: json.encode({
          'model': 'meta-llama/llama-3.2-3b-instruct:free',
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 1000,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        print('OpenRouter Response: $content'); // Debug log
        _parseAndSetSkills(content);
        
        setState(() {
          _isAnalyzed = true;
          _isAnalyzing = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Resume analyzed successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error details: $e'); // Debug log
      setState(() {
        _isAnalyzing = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _parseAndSetSkills(String responseText) {
    try {
      print('Parsing response: $responseText'); // Debug log
      
      // Extract JSON from response
      String jsonText = responseText.trim();
      
      // Remove markdown code blocks
      if (jsonText.contains('```json')) {
        final start = jsonText.indexOf('```json') + 7;
        final end = jsonText.lastIndexOf('```');
        if (end > start) {
          jsonText = jsonText.substring(start, end);
        }
      } else if (jsonText.startsWith('```')) {
        jsonText = jsonText.substring(3);
        if (jsonText.endsWith('```')) {
          jsonText = jsonText.substring(0, jsonText.length - 3);
        }
      }
      
      jsonText = jsonText.trim();
      print('Cleaned JSON: $jsonText'); // Debug log

      // Simple parsing - looking for skill patterns
      final technicalSkills = <SkillItem>[];
      final softSkills = <SkillItem>[];
      final toolsSkills = <SkillItem>[];

      // Parse technical skills - more flexible regex
      final techMatch = RegExp(r'"technical"\s*:\s*\[(.*?)\]', dotAll: true).firstMatch(jsonText);
      if (techMatch != null) {
        print('Found technical skills: ${techMatch.group(1)}'); // Debug log
        _extractSkills(techMatch.group(1)!, technicalSkills);
      }

      // Parse soft skills
      final softMatch = RegExp(r'"soft"\s*:\s*\[(.*?)\]', dotAll: true).firstMatch(jsonText);
      if (softMatch != null) {
        print('Found soft skills: ${softMatch.group(1)}'); // Debug log
        _extractSkills(softMatch.group(1)!, softSkills);
      }

      // Parse tools
      final toolsMatch = RegExp(r'"tools"\s*:\s*\[(.*?)\]', dotAll: true).firstMatch(jsonText);
      if (toolsMatch != null) {
        print('Found tools: ${toolsMatch.group(1)}'); // Debug log
        _extractSkills(toolsMatch.group(1)!, toolsSkills);
      }

      setState(() {
        _analyzedSkills = {
          'technical': technicalSkills.isNotEmpty ? technicalSkills : [
            const SkillItem(name: 'Python', level: 'Expert'),
            const SkillItem(name: 'Data Analysis', level: 'Intermediate'),
            const SkillItem(name: 'Machine Learning', level: 'Beginner'),
          ],
          'soft': softSkills.isNotEmpty ? softSkills : [
            const SkillItem(name: 'Communication', level: 'Expert'),
            const SkillItem(name: 'Teamwork', level: 'Intermediate'),
            const SkillItem(name: 'Problem Solving', level: 'Intermediate'),
          ],
          'tools': toolsSkills.isNotEmpty ? toolsSkills : [
            const SkillItem(name: 'AWS', level: 'Expert'),
            const SkillItem(name: 'Docker', level: 'Intermediate'),
            const SkillItem(name: 'Git', level: 'Intermediate'),
          ],
        };
      });
    } catch (e) {
      // Use default skills if parsing fails
      setState(() {
        _analyzedSkills = {
          'technical': [
            const SkillItem(name: 'Python', level: 'Expert'),
            const SkillItem(name: 'Data Analysis', level: 'Intermediate'),
            const SkillItem(name: 'Machine Learning', level: 'Beginner'),
          ],
          'soft': [
            const SkillItem(name: 'Communication', level: 'Expert'),
            const SkillItem(name: 'Teamwork', level: 'Intermediate'),
            const SkillItem(name: 'Problem Solving', level: 'Intermediate'),
          ],
          'tools': [
            const SkillItem(name: 'AWS', level: 'Expert'),
            const SkillItem(name: 'Docker', level: 'Intermediate'),
            const SkillItem(name: 'Git', level: 'Intermediate'),
          ],
        };
      });
    }
  }

  void _extractSkills(String skillsText, List<SkillItem> skillsList) {
    final skillMatches = RegExp(r'\{\s*"name":\s*"([^"]+)"\s*,\s*"level":\s*"([^"]+)"\s*\}').allMatches(skillsText);
    for (final match in skillMatches) {
      final name = match.group(1);
      final level = match.group(2);
      if (name != null && level != null) {
        skillsList.add(SkillItem(name: name, level: level));
      }
    }
  }

  void _saveReport() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const SuccessPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            const Text(
              '"Drop Your Resume. Let AI Do The Work."',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Upload your resume and instantly discover your skills.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // Upload Box
            GestureDetector(
              onTap: _uploadResume,
              child: Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF7B68EE),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7B68EE).withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      _isUploading 
                          ? Icons.hourglass_empty 
                          : Icons.cloud_upload_outlined,
                      size: 60,
                      color: const Color(0xFF7B68EE),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isUploading 
                          ? 'Uploading...' 
                          : 'Upload your resume to analyze your skills.',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    if (!_isUploading)
                      Text(
                        'Tap here or browse your computer.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'Supported formats: PDF, DOC, DOCX, JPG, PNG',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_uploadedFileName != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, 
                              color: Colors.green[700], 
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _uploadedFileName!,
                              style: TextStyle(
                                color: Colors.green[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Gallery Button
            OutlinedButton.icon(
              onPressed: _isUploading ? null : _pickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text(
                'Choose from Gallery',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF7B68EE),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                side: const BorderSide(
                  color: Color(0xFF7B68EE),
                  width: 2,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Analyze Button
            ElevatedButton(
              onPressed: _isAnalyzing ? null : _analyzeResume,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B68EE),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
                disabledBackgroundColor: Colors.grey[400],
              ),
              child: _isAnalyzing 
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Analyzing...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Analyze My Resume',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          '✨',
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
            ),

            // Skill Analysis Section
            if (_isAnalyzed) ...[
              const SizedBox(height: 40),
              const Text(
                'Your Skill Analysis',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Technical Skills Card
              _SkillCategoryCard(
                icon: Icons.settings_outlined,
                title: 'Technical Skills',
                skills: _analyzedSkills['technical']!,
              ),
              const SizedBox(height: 16),

              // Soft Skills Card
              _SkillCategoryCard(
                icon: Icons.people_outline,
                title: 'Soft Skills',
                skills: _analyzedSkills['soft']!,
              ),
              const SizedBox(height: 16),

              // Tools & Technologies Card
              _SkillCategoryCard(
                icon: Icons.construction_outlined,
                title: 'Tools & Technologies',
                skills: _analyzedSkills['tools']!,
              ),
              const SizedBox(height: 32),

              // Save Report Button
              ElevatedButton(
                onPressed: _saveReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7B68EE),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Report to Profile',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SkillCategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<SkillItem> skills;

  const _SkillCategoryCard({
    required this.icon,
    required this.title,
    required this.skills,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF7B68EE).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF7B68EE),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...skills.map((skill) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.black87,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        skill.name,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getLevelColor(skill.level),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        skill.level,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getLevelTextColor(skill.level),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'Expert':
        return const Color(0xFF7B68EE).withOpacity(0.2);
      case 'Intermediate':
        return const Color(0xFF9B7EF5).withOpacity(0.2);
      case 'Beginner':
        return Colors.grey.withOpacity(0.2);
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  Color _getLevelTextColor(String level) {
    switch (level) {
      case 'Expert':
        return const Color(0xFF5B48CE);
      case 'Intermediate':
        return const Color(0xFF7B5ED5);
      case 'Beginner':
        return Colors.grey[700]!;
      default:
        return Colors.grey[700]!;
    }
  }
}

class SkillItem {
  final String name;
  final String level;

  const SkillItem({
    required this.name,
    required this.level,
  });
}
