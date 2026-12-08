import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/widgets/custom_text_field.dart';
import 'package:viva/core/widgets/custom_dropdown_field.dart';
import 'package:viva/core/widgets/gradient_button.dart';

/// Screen implementing US28: Artist Verification & Badge System.
/// Allows artists to submit verification requests, view their verification status,
/// preview verification badges, and explore verification benefits.
class ArtistVerificationScreen extends StatefulWidget {
  const ArtistVerificationScreen({super.key});

  @override
  State<ArtistVerificationScreen> createState() => _ArtistVerificationScreenState();
}

class _ArtistVerificationScreenState extends State<ArtistVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _stageNameController = TextEditingController(text: 'Luna Rae');
  final _fullNameController = TextEditingController(text: 'Lunaora Rae');
  final _emailController = TextEditingController(text: 'luna.rae@music.com');
  final _socialUrlController = TextEditingController(text: 'instagram.com/lunaraemusic');
  final _musicUrlController = TextEditingController(text: 'spotify.com/artist/lunarae');
  final _reasonController = TextEditingController(text: 'Releasing my debut album and expanding my community on VIVA.');

  String? _selectedGenre = 'Pop / Indie';
  final List<String> _genres = [
    'Pop',
    'Hip-Hop',
    'Electronic',
    'R&B',
    'Rock',
    'Indie',
    'Jazz',
    'Classical',
    'Pop / Indie',
  ];

  String _verificationStatus = 'verified'; // 'pending', 'verified', 'rejected', 'unverified'
  String? _uploadedDocumentName;
  bool _isLoading = false;

  @override
  void dispose() {
    _stageNameController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _socialUrlController.dispose();
    _musicUrlController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _handleUploadDocument() {
    setState(() {
      _uploadedDocumentName = 'Artist_ID_Passport_2025.pdf';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Supporting document uploaded successfully.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _handleSubmitRequest() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _verificationStatus = 'pending';
        });

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.cardBackground,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: const [
                Icon(Icons.check_circle, color: AppColors.success),
                SizedBox(width: 10),
                Text('Request Submitted', style: TextStyle(color: AppColors.primaryText)),
              ],
            ),
            content: const Text(
              'Your artist verification request has been successfully submitted! Our moderation team will review your documents within 24-48 hours.',
              style: TextStyle(color: AppColors.secondaryText),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK', style: TextStyle(color: AppColors.accentCyan)),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.primaryText, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const Text(
                    'Artist Verification',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryPurple),
                    ),
                    child: const Text(
                      'ARTIST',
                      style: TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Simulator / Selector Bar for Testing
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Preview Status:',
                              style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                            ),
                            ToggleButtons(
                              borderRadius: BorderRadius.circular(8),
                              selectedColor: AppColors.primaryText,
                              fillColor: AppColors.primaryPurple.withValues(alpha: 0.5),
                              color: AppColors.secondaryText,
                              constraints: const BoxConstraints(minHeight: 28, minWidth: 64),
                              isSelected: [
                                _verificationStatus == 'verified',
                                _verificationStatus == 'pending',
                                _verificationStatus == 'rejected',
                              ],
                              onPressed: (index) {
                                setState(() {
                                  if (index == 0) _verificationStatus = 'verified';
                                  if (index == 1) _verificationStatus = 'pending';
                                  if (index == 2) _verificationStatus = 'rejected';
                                });
                              },
                              children: const [
                                Text('Verified', style: TextStyle(fontSize: 11)),
                                Text('Pending', style: TextStyle(fontSize: 11)),
                                Text('Rejected', style: TextStyle(fontSize: 11)),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // E. Verification Status Card
                      _buildStatusCard(),

                      const SizedBox(height: 20),

                      // B. Artist Profile Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.cardBorder, width: 1.2),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.asset(
                                'assets/images/artists/lana_del_rey.jpg',
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Image.asset(
                                  AppAssets.soundwaveLogo,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        'Luna Rae',
                                        style: TextStyle(
                                          color: AppColors.primaryText,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (_verificationStatus == 'verified') ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.verified,
                                          color: AppColors.accentCyan,
                                          size: 18,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Pop / Indie · 14.8K Followers',
                                    style: TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // F. Verified Badge Preview & Explanation
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.searchBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.verified, color: AppColors.accentCyan, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Verified Badge Preview',
                                  style: TextStyle(
                                    color: AppColors.primaryText,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'The VIVA verified badge confirms that an artist\'s identity has been reviewed and authenticated.',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // C. Verification Benefits ("Why get verified?")
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Why get verified?',
                              style: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildBenefitItem(Icons.verified_user_outlined, 'Official verified artist identity'),
                            _buildBenefitItem(Icons.trending_up, 'Increased audience trust & credibility'),
                            _buildBenefitItem(Icons.star_outline, 'Authentic artist profile placement'),
                            _buildBenefitItem(Icons.people_outline, 'Recognition across the VIVA community'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // D. Verification Request Form
                      const Text(
                        'Request Verification',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        labelText: 'Artist / Stage Name',
                        hintText: 'Enter your stage name',
                        controller: _stageNameController,
                        validator: (v) => v == null || v.isEmpty ? 'Please enter stage name' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        labelText: 'Full Legal Name',
                        hintText: 'Enter your full legal name',
                        controller: _fullNameController,
                        validator: (v) => v == null || v.isEmpty ? 'Please enter full name' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        labelText: 'Official Email',
                        hintText: 'Enter your official email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomDropdownField(
                        label: 'Music Genre',
                        hintText: 'Select your primary genre',
                        value: _selectedGenre,
                        items: _genres,
                        onChanged: (val) => setState(() => _selectedGenre = val),
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        labelText: 'Social Media Profile URL',
                        hintText: 'e.g. instagram.com/artistname',
                        controller: _socialUrlController,
                        validator: (v) => v == null || v.isEmpty ? 'Please enter social media link' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        labelText: 'Official Music / Artist Profile URL',
                        hintText: 'e.g. spotify.com/artist/id',
                        controller: _musicUrlController,
                        validator: (v) => v == null || v.isEmpty ? 'Please enter music profile link' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        labelText: 'Why do you want verification?',
                        hintText: 'Briefly explain your background and community presence...',
                        controller: _reasonController,
                        maxLines: 3,
                        validator: (v) => v == null || v.isEmpty ? 'Please provide a description' : null,
                      ),
                      const SizedBox(height: 20),

                      // Supporting Document Upload
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Supporting Identification Document',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _handleUploadDocument,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              backgroundColor: AppColors.searchBackground,
                              side: const BorderSide(color: AppColors.searchBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.upload_file, color: AppColors.accentCyan),
                            label: Text(
                              _uploadedDocumentName ?? 'Upload ID / Passport / Rights Document',
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // Submit Button
                      GradientButton(
                        text: 'Submit Verification Request',
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        isLoading: _isLoading,
                        onPressed: _handleSubmitRequest,
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    Color statusColor;
    IconData statusIcon;
    String statusTitle;
    String statusMessage;

    switch (_verificationStatus) {
      case 'verified':
        statusColor = AppColors.accentCyan;
        statusIcon = Icons.verified;
        statusTitle = 'Verified Artist';
        statusMessage = 'Your account is fully verified. Your verified badge is visible to all VIVA users.';
        break;
      case 'pending':
        statusColor = AppColors.warning;
        statusIcon = Icons.hourglass_top_rounded;
        statusTitle = 'Verification Pending';
        statusMessage = 'Your verification request is currently under review by our moderation team.';
        break;
      case 'rejected':
      default:
        statusColor = AppColors.error;
        statusIcon = Icons.error_outline;
        statusTitle = 'Verification Rejected';
        statusMessage = 'Your submission could not be verified. Please update your details and resubmit.';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusTitle,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  statusMessage,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentCyan, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
