import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../data/services/premium_service.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/premium_settings_widgets.dart';
import '../widgets/supporter_badge.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key, this.debugOffer, this.debugIsPremium});

  /// Renders the screen with a fixed offer instead of contacting the store.
  /// Used by tool entrypoints (e.g. App Review screenshots) and tests.
  final PremiumOffer? debugOffer;
  final bool? debugIsPremium;

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  final PremiumService _premiumService = PremiumService();
  bool _loading = true;
  bool _busy = false;
  bool _isPremium = false;
  PremiumOffer? _offer;

  static const Color _gold = Color(0xFFFFD98F);
  static const Color _paleGold = Color(0xFFFFE6A8);
  static const Color _bodyText = Color(0xB3D2DAF3);
  static const Color _titleText = Color(0xFFEFF3FF);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.debugOffer != null || widget.debugIsPremium != null) {
      setState(() {
        _isPremium = widget.debugIsPremium ?? false;
        _offer = widget.debugOffer;
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    final isPremium = await _premiumService.isPremium();
    final offer = isPremium ? null : await _premiumService.loadOffer();
    if (!mounted) {
      return;
    }
    setState(() {
      _isPremium = isPremium;
      _offer = offer;
      _loading = false;
    });
  }

  Future<void> _subscribe() async {
    final offer = _offer;
    if (offer == null) {
      return;
    }
    setState(() => _busy = true);
    final success = await _premiumService.purchase(offer);
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (success) {
        _isPremium = true;
      }
    });

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.purchaseDidNotComplete),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.thankYou),
        content: Text(AppLocalizations.of(ctx)!.premiumActiveMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(ctx)!.close),
          ),
        ],
      ),
    );
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final restored = await _premiumService.restore();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (restored) {
        _isPremium = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          restored
              ? AppLocalizations.of(context)!.restoreDone
              : AppLocalizations.of(context)!.restoreNone,
        ),
      ),
    );
  }

  Future<void> _manageSubscription() async {
    final url = Uri.parse(_premiumService.manageSubscriptionsUrl());
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    const bgGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF0B1A33), Color(0xFF16305A)],
      stops: <double>[0, 1],
    );
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: bgGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: _paleGold),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.premium,
                    style: GoogleFonts.cinzel(
                      color: _paleGold,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.premiumSubtitle,
                style: GoogleFonts.manrope(
                  color: _bodyText,
                  fontSize: 16,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_isPremium)
                _buildSupporterCard(l10n)
              else if (_offer == null)
                _buildUnavailableCard(l10n)
              else
                _buildOfferCard(l10n),
              if (!_loading) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: _busy ? null : _restore,
                      child: Text(
                        l10n.restorePurchases,
                        style: GoogleFonts.manrope(color: _bodyText),
                      ),
                    ),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _bodyText,
                      ),
                    ),
                    TextButton(
                      onPressed: _manageSubscription,
                      child: Text(
                        l10n.manageSubscription,
                        style: GoogleFonts.manrope(color: _bodyText),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => _openExternal(AppConstants.termsOfUseUrl),
                      child: Text(
                        l10n.termsOfUse,
                        style: GoogleFonts.manrope(
                          color: _bodyText,
                          fontSize: 13,
                          decoration: TextDecoration.underline,
                          decorationColor: _bodyText,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          _openExternal(AppConstants.privacyPolicyUrl),
                      child: Text(
                        l10n.privacyPolicy,
                        style: GoogleFonts.manrope(
                          color: _bodyText,
                          fontSize: 13,
                          decoration: TextDecoration.underline,
                          decorationColor: _bodyText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildOfferCard(AppLocalizations l10n) {
    return PremiumSettingsCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                  border: Border.all(color: _gold.withValues(alpha: 0.35)),
                ),
                child: const Icon(Icons.workspace_premium_rounded, color: _gold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.premium,
                      style: GoogleFonts.manrope(
                        color: _titleText,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.premiumPerYear(_offer!.priceLabel),
                      style: GoogleFonts.cinzel(
                        color: _gold,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.premiumExplanation,
            style: GoogleFonts.manrope(
              color: _bodyText,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _busy ? null : _subscribe,
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: const Color(0xFF1A1205),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      l10n.premiumJoin,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.premiumLegal,
            style: GoogleFonts.manrope(
              color: _bodyText.withValues(alpha: 0.5),
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupporterCard(AppLocalizations l10n) {
    return PremiumSettingsCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [SupporterBadge()]),
          const SizedBox(height: 12),
          Text(
            l10n.premiumActiveTitle,
            style: GoogleFonts.manrope(
              color: _titleText,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.premiumActiveMessage,
            style: GoogleFonts.manrope(
              color: _bodyText,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnavailableCard(AppLocalizations l10n) {
    return PremiumSettingsCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.premiumUnavailable,
            style: GoogleFonts.manrope(
              color: _titleText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _load,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _gold.withValues(alpha: 0.5)),
              foregroundColor: _gold,
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
