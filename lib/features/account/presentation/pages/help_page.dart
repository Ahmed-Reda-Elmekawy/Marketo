import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_fields.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';

/// Help and support (screen 30): searchable bundled FAQ, one answer open at
/// a time, and the contact section (no store contact channels exist yet).
class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final TextEditingController _search = TextEditingController();
  int? _openIndex;
  String _query = '';

  static const List<List<String>> _faq = <List<String>>[
    <String>['help.q1', 'help.a1'],
    <String>['help.q2', 'help.a2'],
    <String>['help.q3', 'help.a3'],
    <String>['help.q4', 'help.a4'],
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<int> _visible(AppLocalizations l10n) {
    final String needle = _query.trim().toLowerCase();
    if (needle.isEmpty) {
      return List<int>.generate(_faq.length, (int i) => i);
    }
    return <int>[
      for (int i = 0; i < _faq.length; i++)
        if (l10n.t(_faq[i][0]).toLowerCase().contains(needle) ||
            l10n.t(_faq[i][1]).toLowerCase().contains(needle))
          i,
    ];
  }

  void _showUnavailable(AppLocalizations l10n) {
    showAppSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SheetTitle(title: l10n.t('help.contact')),
            const SizedBox(height: 6),
            Text(
              l10n.t('help.noContact'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 18),
            SecondaryButton(
              label: l10n.t('common.close'),
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<int> visible = _visible(l10n);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.account);
                }
              },
              title: l10n.t('help.title'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: <Widget>[
                  AppTextField(
                    controller: _search,
                    hint: l10n.t('help.search'),
                    prefixIcon: Icons.search_rounded,
                    onChanged: (String value) => setState(() {
                      _query = value;
                      _openIndex = null;
                    }),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.t('help.faq'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Column(
                        children: <Widget>[
                          Text(
                            l10n.t('help.noMatch'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ActionChip(
                            label: Text(l10n.t('help.clear')),
                            onPressed: () {
                              _search.clear();
                              setState(() {
                                _query = '';
                                _openIndex = null;
                              });
                            },
                          ),
                        ],
                      ),
                    )
                  else
                    AppCard(
                      radius: 16,
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          for (int s = 0; s < visible.length; s++) ...<Widget>[
                            if (s > 0)
                              const Divider(
                                height: 1,
                                indent: 14,
                                endIndent: 14,
                                color: AppColors.border,
                              ),
                            _FaqRow(
                              question: l10n.t(_faq[visible[s]][0]),
                              answer: l10n.t(_faq[visible[s]][1]),
                              open: _openIndex == visible[s],
                              onTap: () => setState(() {
                                _openIndex = _openIndex == visible[s]
                                    ? null
                                    : visible[s];
                              }),
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.t('help.contact'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppCard(
                    radius: 16,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        _ContactRow(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: l10n.t('help.whatsapp'),
                          onTap: () => _showUnavailable(l10n),
                        ),
                        const Divider(
                          height: 1,
                          indent: 14,
                          endIndent: 14,
                          color: AppColors.border,
                        ),
                        _ContactRow(
                          icon: Icons.call_outlined,
                          label: l10n.t('help.call'),
                          onTap: () => _showUnavailable(l10n),
                        ),
                        const Divider(
                          height: 1,
                          indent: 14,
                          endIndent: 14,
                          color: AppColors.border,
                        ),
                        _ContactRow(
                          icon: Icons.mail_outline_rounded,
                          label: l10n.t('help.email'),
                          onTap: () => _showUnavailable(l10n),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Banner(
                    message: l10n.t('help.noContact'),
                    tone: BannerTone.mute,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqRow extends StatelessWidget {
  const _FaqRow({
    required this.question,
    required this.answer,
    required this.open,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    question,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (open)
          Container(
            width: double.infinity,
            color: const Color(0xFF15211C),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Text(
              answer,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                height: 1.9,
              ),
            ),
          ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.soft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.inkSoft),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.subtle,
            ),
          ],
        ),
      ),
    );
  }
}
