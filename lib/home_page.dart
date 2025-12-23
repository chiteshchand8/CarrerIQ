import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'resume_analysis_page.dart';
import 'notifications_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> _searchResults = [];
  bool _isSearching = false;
  bool _showSearchResults = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchJobs(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _showSearchResults = false;
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _showSearchResults = true;
    });

    try {
      final apiKey = dotenv.env['OPENROUTER_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('OpenRouter API key not found');
      }

      final url = Uri.parse('https://openrouter.ai/api/v1/chat/completions');
      
      final prompt = '''
You are a job search assistant. Based on the search query: "$query", generate 5 relevant job listings.

Return the response in this exact JSON format:
{
  "jobs": [
    {
      "companyLogo": "🔷",
      "companyName": "TechCorp",
      "jobTitle": "Software Engineer",
      "location": "Remote",
      "salary": "\$80k - \$120k",
      "isTopPick": "false",
      "isNew": "true"
    }
  ]
}

Guidelines:
- Create realistic job titles and companies related to the search query
- Include appropriate emoji for companyLogo (🔷, 🌐, 💰, 📊, 💻, 🎨, 📱, etc.)
- Set isTopPick to "true" for 1-2 jobs, "false" for others
- Set isNew to "true" for 1-2 jobs, "false" for others
- Include realistic salary ranges
- Location can be: Remote, Hybrid, On-site, or city names
- Return ONLY valid JSON, no additional text
''';

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://careeriq.app',
          'X-Title': 'CareerIQ Job Search',
        },
        body: json.encode({
          'model': 'meta-llama/llama-3.2-3b-instruct:free',
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.8,
          'max_tokens': 2000,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        print('Job Search Response: $content');
        _parseJobResults(content);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Found ${_searchResults.length} jobs for "$query"'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Search error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error searching jobs: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  void _parseJobResults(String responseText) {
    try {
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
      final parsed = json.decode(jsonText);
      
      final jobs = parsed['jobs'] as List;
      setState(() {
        _searchResults = jobs.map((job) => {
          'companyLogo': job['companyLogo']?.toString() ?? '🔷',
          'companyName': job['companyName']?.toString() ?? 'Company',
          'jobTitle': job['jobTitle']?.toString() ?? 'Job Position',
          'location': job['location']?.toString() ?? 'Remote',
          'salary': job['salary']?.toString() ?? '',
          'isTopPick': job['isTopPick']?.toString() ?? 'false',
          'isNew': job['isNew']?.toString() ?? 'false',
        }).toList().cast<Map<String, String>>();
      });
    } catch (e) {
      print('Parse error: $e');
      // Fallback to default results
      setState(() {
        _searchResults = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8E4F3),
              Color(0xFFD4E9F7),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with notification and profile
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Profile Icon
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfilePage(),
                          ),
                        );
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF7B68EE),
                              Color(0xFF9B7EF5),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7B68EE).withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                    // Notification Icon
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationsPage(),
                          ),
                        );
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            const Center(
                              child: Icon(
                                Icons.notifications_outlined,
                                color: Colors.black87,
                                size: 26,
                              ),
                            ),
                            Positioned(
                              right: 12,
                              top: 10,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Welcome text
                const Text(
                  'Welcome Back 👋',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ready to find your next job?',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Search bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (value) => _searchJobs(value),
                    decoration: InputDecoration(
                      hintText: 'Search Jobs, Companies...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: _isSearching
                          ? Padding(
                              padding: const EdgeInsets.all(14),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.grey[400],
                                ),
                              ),
                            )
                          : Icon(Icons.search, color: Colors.grey[400], size: 28),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _showSearchResults = false;
                                  _searchResults = [];
                                });
                              },
                            )
                          : Container(
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                icon: Icon(Icons.search, color: Colors.grey[700]),
                                onPressed: () => _searchJobs(_searchController.text),
                              ),
                            ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Search Results or Recommended Jobs section
                Text(
                  _showSearchResults ? 'Search Results' : 'Recommended Jobs',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Job cards horizontal scroll
                SizedBox(
                  height: 250,
                  child: _showSearchResults && _searchResults.isNotEmpty
                      ? ListView(
                          scrollDirection: Axis.horizontal,
                          children: _searchResults.map((job) => JobCard(
                            companyLogo: job['companyLogo']!,
                            companyName: job['companyName']!,
                            jobTitle: job['jobTitle']!,
                            department: job['companyName']!,
                            location: job['location']!,
                            salary: job['salary']!,
                            isTopPick: job['isTopPick'] == 'true',
                            isNew: job['isNew'] == 'true',
                            backgroundColor: const Color(0xFFE8E4F3),
                          )).toList(),
                        )
                      : ListView(
                    scrollDirection: Axis.horizontal,
                    children: const [
                      JobCard(
                        companyLogo: '🔷',
                        companyName: 'TechNova',
                        jobTitle: 'Software Engineer',
                        department: 'TechNova',
                        location: 'Remote',
                        salary: '\$80k - \$120k',
                        isTopPick: false,
                        isNew: false,
                        backgroundColor: Color(0xFFE8E4F3),
                      ),
                      JobCard(
                        companyLogo: '🌐',
                        companyName: 'Global Marketing',
                        jobTitle: 'Digital Marketing Specialist',
                        department: 'Global Marketing',
                        location: '',
                        salary: '',
                        isTopPick: true,
                        isNew: false,
                        backgroundColor: Color(0xFFD4E4F7),
                      ),
                      JobCard(
                        companyLogo: '💰',
                        companyName: 'Finance Solutions',
                        jobTitle: 'Financial Analyst',
                        department: 'Finance Solutions',
                        location: '',
                        salary: '',
                        isTopPick: false,
                        isNew: true,
                        backgroundColor: Color(0xFFE8E4F3),
                      ),
                      JobCard(
                        companyLogo: '📊',
                        companyName: 'DataTech Inc',
                        jobTitle: 'Data Analyst',
                        department: 'DataTech Inc',
                        location: 'Hybrid',
                        salary: '\$70k - \$100k',
                        isTopPick: false,
                        isNew: false,
                        backgroundColor: Color(0xFFD4E4F7),
                      ),
                      JobCard(
                        companyLogo: '💻',
                        companyName: 'WebCraft Studio',
                        jobTitle: 'Web Developer',
                        department: 'WebCraft Studio',
                        location: 'Remote',
                        salary: '\$75k - \$110k',
                        isTopPick: true,
                        isNew: false,
                        backgroundColor: Color(0xFFE8E4F3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Categories section
                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Category chips
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: const [
                    CategoryChip(icon: Icons.computer, label: 'IT'),
                    CategoryChip(icon: Icons.campaign, label: 'Marketing'),
                    CategoryChip(icon: Icons.account_balance_wallet, label: 'Finance'),
                    CategoryChip(icon: Icons.handshake, label: 'Sales'),
                    CategoryChip(icon: Icons.account_balance, label: 'Government'),
                    CategoryChip(icon: Icons.location_on, label: 'Remote'),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Profile Strength section
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Profile Strength',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Progress bar
                      Stack(
                        children: [
                          Container(
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          Container(
                            height: 32,
                            width: MediaQuery.of(context).size.width * 0.55,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF6B9FF7),
                                  Color(0xFF9B7EF5),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Text(
                                '75%',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Action items
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF6B9FF7),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Add Skills',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.check,
                            color: Colors.green,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Upload Resume',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // Upload Resume Button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ResumeAnalysisPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.upload_file, size: 20),
                        label: const Text(
                          'Upload Resume',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B68EE),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  final String companyLogo;
  final String companyName;
  final String jobTitle;
  final String department;
  final String location;
  final String salary;
  final bool isTopPick;
  final bool isNew;
  final Color backgroundColor;

  const JobCard({
    super.key,
    required this.companyLogo,
    required this.companyName,
    required this.jobTitle,
    required this.department,
    required this.location,
    required this.salary,
    required this.isTopPick,
    required this.isNew,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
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
          // Company logo and name
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    companyLogo,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jobTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      companyName,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          
          // Location
          if (location.isNotEmpty)
            Text(
              location,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          if (location.isNotEmpty) const SizedBox(height: 8),
          
          // Salary
          if (salary.isNotEmpty)
            Text(
              salary,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          if (salary.isNotEmpty) const SizedBox(height: 16),
          
          // Top Pick or New badge
          if (isTopPick || isNew)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isTopPick ? Colors.yellow[100] : Colors.green[100],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isTopPick)
                    const Icon(Icons.star, size: 14, color: Colors.orange),
                  if (isTopPick) const SizedBox(width: 4),
                  Text(
                    isTopPick ? 'Top Pick' : 'New',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isTopPick ? Colors.orange[900] : Colors.green[900],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          
          // Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7B68EE),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    salary.isNotEmpty ? 'Apply' : 'Apply Now',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (salary.isNotEmpty)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Colors.grey[300]!),
                    ),
                    child: const Text(
                      'Details',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              if (salary.isEmpty)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.bookmark_border, color: Colors.black54),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const CategoryChip({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: Colors.black87),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
