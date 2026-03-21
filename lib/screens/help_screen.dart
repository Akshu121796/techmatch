import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  int? _openFaq;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        // Hero banner
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.greenBg, AppColors.blueBg],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: AppColors.greenMid),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('👋 How can we help?', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.text)),
            const SizedBox(height: 6),
            Text('Everything you need to know about using TechMatch', style: GoogleFonts.dmSans(fontSize: 13.5, color: AppColors.muted)),
            const SizedBox(height: 18),
            _ContactRow(icon: '📧', label: 'support@techmatch.io'),
            const SizedBox(height: 8),
            _ContactRow(icon: '💬', label: 'Live Chat (9am–6pm)'),
            const SizedBox(height: 8),
            _ContactRow(icon: '📖', label: 'Read the Docs'),
          ]),
        ),
        const SizedBox(height: 24),
        Text('Frequently Asked Questions', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.text)),
        const SizedBox(height: 14),
        ...AppData.faqs.asMap().entries.map((e) {
          final i = e.key;
          final faq = e.value;
          final isOpen = _openFaq == i;
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: GestureDetector(
              onTap: () => setState(() => _openFaq = isOpen ? null : i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: isOpen ? AppColors.greenMid : AppColors.border),
                  boxShadow: isOpen ? [BoxShadow(color: AppColors.green1.withOpacity(0.13), blurRadius: 8)] : null,
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
                    child: Row(children: [
                      Expanded(child: Text(faq['q']!, style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.text))),
                      const SizedBox(width: 12),
                      Text(isOpen ? '−' : '+', style: TextStyle(color: AppColors.green1, fontWeight: FontWeight.w700, fontSize: 18)),
                    ]),
                  ),
                  if (isOpen) Padding(
                    padding: const EdgeInsets.fromLTRB(17, 0, 17, 14),
                    child: Text(faq['a']!, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.muted, height: 1.65)),
                  ),
                ]),
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final String icon;
  final String label;
  const _ContactRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Text(icon, style: const TextStyle(fontSize: 15)),
        const SizedBox(width: 10),
        Text(label, style: GoogleFonts.dmSans(fontWeight: FontWeight.w500, fontSize: 12.5, color: AppColors.text)),
      ]),
    );
  }
}
