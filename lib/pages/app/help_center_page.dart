import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final _searchController = TextEditingController();
  int? _expandedIndex;

  final _faqs = const [
    _Faq(
      category: 'Account',
      question: 'How do I verify my account?',
      answer:
      'Go to Settings → Security, or complete identity verification from the Referral Programme page by uploading a valid ID (NIN, voter\'s card, or passport).',
    ),
    _Faq(
      category: 'Account',
      question: 'I forgot my password. What should I do?',
      answer:
      'On the Login screen, tap Forgot Password, enter your registered phone number, verify the OTP, and create a new password.',
    ),
    _Faq(
      category: 'Community',
      question: 'How do I join my LGA community chat?',
      answer:
      'Open the drawer or Home Quick Actions and tap Join community chat. You\'ll be placed in the chat room for your selected LGA.',
    ),
    _Faq(
      category: 'Referrals',
      question: 'When do I receive referral rewards?',
      answer:
      'You earn ₦250 after the person you invited completes account verification. Withdrawals are available once you reach the ₦2,500 minimum.',
    ),
    _Faq(
      category: 'Marketplace',
      question: 'How do I post an item for sale?',
      answer:
      'Open Marketplace → Add Your Business, fill in product details, photos, price, and location, then publish your listing.',
    ),
    _Faq(
      category: 'Safety',
      question: 'How do I report a user or listing?',
      answer:
      'Open the profile or product, tap the menu (⋮), and choose Report. Our moderation team reviews reports within 24–48 hours.',
    ),
    _Faq(
      category: 'Technical',
      question: 'The app won\'t load news or reels.',
      answer:
      'Check your internet connection and pull to refresh. If the issue continues, force-close the app or reinstall. You can also contact support below.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? _faqs
        : _faqs
        .where((f) =>
    f.question.toLowerCase().contains(query) ||
        f.answer.toLowerCase().contains(query) ||
        f.category.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('Help Center', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          // Hero
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, Color(0xFF045C1B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How can we help?',
                  style: AppTextStyles.headlineMedium.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Search FAQs or contact our support team.',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white70),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search help articles...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Quick actions
          Text('Quick Actions', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _quickCard(
                  icon: Icons.mail_outline_rounded,
                  title: 'Email us',
                  subtitle: 'support@lagoskonect.com',
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _quickCard(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Live chat',
                  subtitle: '9am – 6pm WAT',
                  onTap: () {},
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          Text('Frequently Asked Questions', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),

          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No results for “${_searchController.text}”',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                ),
              ),
            )
          else
            ...List.generate(filtered.length, (i) {
              final faq = filtered[i];
              final expanded = _expandedIndex == i;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    key: ValueKey('${faq.question}-$expanded'),
                    initiallyExpanded: expanded,
                    onExpansionChanged: (open) => setState(() => _expandedIndex = open ? i : null),
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    leading: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary15,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        faq.category,
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary, fontSize: 10),
                      ),
                    ),
                    title: Text(
                      faq.question,
                      style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w600),
                    ),
                    children: [
                      Text(
                        faq.answer,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 28),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Still need help?', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  'Send us a message and we\'ll get back within one business day.',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                AppButton(
                  text: 'Contact Support',
                  leading: const Icon(Icons.support_agent_rounded, size: 18, color: Colors.white),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _quickCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.bg,
      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary15,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(height: 12),
              Text(title, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Faq {
  final String category;
  final String question;
  final String answer;

  const _Faq({
    required this.category,
    required this.question,
    required this.answer,
  });
}