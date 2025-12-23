import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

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
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF7B68EE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.privacy_tip,
                    color: Color(0xFF7B68EE),
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Last updated: December 13, 2025',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            _buildSection(
              'Introduction',
              'Welcome to CareerIQ! We respect your privacy and are committed to protecting your personal data. This privacy policy explains how we collect, use, and safeguard your information when you use our mobile application.',
            ),
            
            _buildSection(
              'Information We Collect',
              'We collect information that you provide directly to us, including:\n\n'
              '• Personal details (name, email, phone number)\n'
              '• Resume and professional information\n'
              '• Job preferences and search history\n'
              '• Device information and usage data\n'
              '• Location data (with your permission)',
            ),
            
            _buildSection(
              'How We Use Your Information',
              'Your information is used to:\n\n'
              '• Provide personalized job recommendations\n'
              '• Analyze your resume using AI technology\n'
              '• Send notifications about job opportunities\n'
              '• Improve our services and user experience\n'
              '• Communicate with you about updates',
            ),
            
            _buildSection(
              'Data Security',
              'We implement industry-standard security measures to protect your data from unauthorized access, alteration, or disclosure. Your resume and personal information are encrypted and stored securely.',
            ),
            
            _buildSection(
              'Third-Party Services',
              'We use trusted third-party services for:\n\n'
              '• AI-powered resume analysis (OpenRouter)\n'
              '• Cloud storage and data processing\n'
              '• Analytics to improve app performance\n\n'
              'These services are bound by strict privacy agreements.',
            ),
            
            _buildSection(
              'Your Rights',
              'You have the right to:\n\n'
              '• Access your personal data\n'
              '• Update or correct your information\n'
              '• Delete your account and data\n'
              '• Opt-out of marketing communications\n'
              '• Export your data',
            ),
            
            _buildSection(
              'Data Retention',
              'We retain your information for as long as your account is active or as needed to provide services. You can request deletion of your data at any time through the app settings.',
            ),
            
            _buildSection(
              'Children\'s Privacy',
              'CareerIQ is not intended for users under 16 years of age. We do not knowingly collect personal information from children.',
            ),
            
            _buildSection(
              'Changes to This Policy',
              'We may update this privacy policy from time to time. We will notify you of any significant changes through the app or via email.',
            ),
            
            _buildSection(
              'Contact Us',
              'If you have questions about this privacy policy, please contact us at:\n\n'
              'Email: privacy@careeriq.app\n'
              'Phone: +1 (555) 123-4567\n'
              'Address: 123 Career Street, Tech City, TC 12345',
            ),
            
            const SizedBox(height: 32),
            
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7B68EE),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'I Understand',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            content,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[800],
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
