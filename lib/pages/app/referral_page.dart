import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class ReferralPage extends StatelessWidget {
  const ReferralPage({super.key});

  static const _link = 'https://lagoskonect.com/sign';
  static const _code = 'LK3BF4ACDC';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('Referral Programme', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          Text(
            'Invite neighbors and friends to join LagosKonect. Every successful referral earns you ₦250.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(child: _statCard('5', 'REFERRED')),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                  ),
                  child: Column(
                    children: [
                      Text('₦1,250', style: AppTextStyles.headlineSmall.copyWith(color: AppColors.white)),
                      const SizedBox(height: 4),
                      Text('EARNED', style: AppTextStyles.overline.copyWith(color: AppColors.white70)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _statCard('5', 'CONFIRMED')),
            ],
          ),

          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary15,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
            ),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: Text('₦', style: AppTextStyles.titleSmall.copyWith(color: AppColors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('₦250 per successful referral', style: AppTextStyles.titleSmall),
                      Text(
                        'Referrals count after the person you invited completes account verification.',
                        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text('Your Referral Link', style: AppTextStyles.titleMedium),
          const SizedBox(height: 4),
          Text('Share this link with your friends to track rewards',
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(_link, style: AppTextStyles.bodySmall, overflow: TextOverflow.ellipsis),
                ),
                TextButton(
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: _link));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link copied'), behavior: SnackBarBehavior.floating),
                    );
                  },
                  child: Text('Copy', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text('Code: $_code', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _shareBtn(Icons.chat, 'WhatsApp', const Color(0xFF25D366), () {})),
              const SizedBox(width: 8),
              Expanded(child: _shareBtn(Icons.close, 'Twitter / X', Colors.black, () {})),
              const SizedBox(width: 8),
              Expanded(child: _shareBtn(Icons.email_outlined, 'Email', AppColors.primary, () {})),
            ],
          ),

          const SizedBox(height: 24),
          _earningsCard(),
          const SizedBox(height: 16),
          _payoutCard(),
          const SizedBox(height: 16),
          _identityCard(),
          const SizedBox(height: 16),
          _historyCard(),
          const SizedBox(height: 24),
          AppButton(text: 'Load more (showing 1 of 9)', onPressed: () {}),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.headlineSmall),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _shareBtn(IconData icon, String label, Color bg, VoidCallback onTap) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(height: 4),
              Text(label, style: AppTextStyles.labelSmall.copyWith(color: Colors.white, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _earningsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Referral earnings', style: AppTextStyles.titleSmall),
              const Spacer(),
              Text('₦0.00', style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary)),
            ],
          ),
          Text('AVAILABLE', style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text('21 referrals at ₦250.00 each.', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _miniStat('EARNED', '₦1,250.00')),
              Expanded(child: _miniStat('PAID OUT', '₦1,250.00')),
              Expanded(child: _miniStat('AWAITING', '₦0.00')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String l, String v) {
    return Column(
      children: [
        Text(l, style: AppTextStyles.overline.copyWith(color: AppColors.textMuted, fontSize: 9)),
        Text(v, style: AppTextStyles.labelMedium),
      ],
    );
  }

  Widget _payoutCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Palmpay', style: AppTextStyles.titleSmall),
                Text('8061439025 · John Doe', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text('Change', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _identityCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('IDENTITY VERIFICATION', style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderLight),
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Document on file', style: AppTextStyles.bodySmall),
                  ),
                  Text('View uploaded document',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 12),
              Text('ID type', style: AppTextStyles.labelMedium),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                items: const [
                  DropdownMenuItem(value: 'nin', child: Text('NIN')),
                  DropdownMenuItem(value: 'voters', child: Text("Voter's Card")),
                  DropdownMenuItem(value: 'passport', child: Text('Passport')),
                ],
                onChanged: (_) {},
                decoration: const InputDecoration(hintText: 'Select...'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Choose File'),
              ),
              const SizedBox(height: 12),
              AppButton(text: 'Update identification', variant: AppButtonVariant.outline, onPressed: () {}),
              const SizedBox(height: 8),
              Text(
                'The minimum withdrawal is ₦2,500.00. Keep referring to reach it.',
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _historyCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('WITHDRAWAL HISTORY', style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: 10),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('₦1,250.00', style: AppTextStyles.titleSmall),
          subtitle: Text('14 August 2026', style: AppTextStyles.caption),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successBg,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
            ),
            child: Text('Paid', style: AppTextStyles.labelSmall.copyWith(color: AppColors.success)),
          ),
        ),
        const Divider(),
        Row(
          children: [
            Text('Referral History', style: AppTextStyles.titleSmall),
            const Spacer(),
            Text('10 total', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
          ],
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Mautin Ife', style: AppTextStyles.titleSmall),
          subtitle: Text('2 weeks ago', style: AppTextStyles.caption),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary15,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
            ),
            child: Text('Confirmed', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
          ),
        ),
      ],
    );
  }
}