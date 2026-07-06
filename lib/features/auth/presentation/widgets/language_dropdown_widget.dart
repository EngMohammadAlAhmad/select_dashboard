import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:select_dashboard/core/databases/api/language_interpretation.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/language/presentation/blocs/language_bloc.dart';
import 'package:select_dashboard/features/language/domain/entities/language_entity.dart';
import 'package:select_dashboard/injection_locator.dart';

class LanguageDropdownButton extends StatefulWidget {
  final bool isCompact;

  const LanguageDropdownButton({
    super.key,
    this.isCompact = false,
  });

  @override
  State<LanguageDropdownButton> createState() => _LanguageDropdownButtonState();
}

class _LanguageDropdownButtonState extends State<LanguageDropdownButton> {
  bool _isExpanded = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isExpanded = false;
  }

  void _toggleDropdown(BuildContext context) {
    if (_isExpanded) {
      _removeOverlay();
    } else {
      _showOverlay(context);
    }
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _showOverlay(BuildContext context) {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: () {
          _removeOverlay();
          setState(() {});
        },
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            Positioned(
              left: offset.dx,
              top: offset.dy + size.height + 8.0,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0, size.height + 8.0),
                child: Material(
                  color: Colors.transparent,
                  child: _buildDropdownMenu(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _buildDropdownMenu(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLocale = context.locale.toString();

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.95 + (0.05 * value),
          alignment: Alignment.topCenter,
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        width: 200.0,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: AppRadius.medium,
          border: .all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
              blurRadius: 20.0,
              offset: const Offset(0.0, 8.0),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.medium,
          child: Column(
            mainAxisSize: .min,
            children: LanguageEntity.values.map((language) {
              final isSelected = currentLocale == language.code;
              return _buildLanguageOption(
                context,
                language,
                isSelected,
                isDark,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
      BuildContext context,
      LanguageEntity language,
      bool isSelected,
      bool isDark,
      ) {
    return InkWell(
      onTap: () {
        _changeLanguage(context, language.code);
        _removeOverlay();
        setState(() {});
      },
      child: Container(
        padding: const .symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.08))
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              width: 32.0,
              height: 32.0,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                borderRadius: AppRadius.small,
              ),
              alignment: Alignment.center,
              child: Text(
                _getFlagEmoji(language.code),
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    language.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? .w600 : .w500,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : (isDark ? Colors.white : const Color(0xFF1E293B)),
                    ),
                  ),
                  Text(
                    language.code.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                size: 20.0,
                color: Theme.of(context).colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  String _getFlagEmoji(String code) {
    switch (code) {
      case 'ar':
        return '🇸🇦';
      case 'en':
        return '🇬🇧';
      default:
        return '🌐';
    }
  }

  void _changeLanguage(BuildContext context, String languageCode) {
    context.read<LanguageBloc>().add(ChangeLanguageEvent(languageCode: languageCode));
    final locale = _getLocaleFromCode(languageCode);
    context.setLocale(locale);
    // 🔑 CRITICAL: Sync the API interceptor with the new language
    final languageInterceptor = sl<LanguageInterceptor>();
    languageInterceptor.setLanguage(languageCode);
  }

  Locale _getLocaleFromCode(String code) {
    switch (code) {
      case 'ar':
        return const Locale('ar');
      default:
        return const Locale('en');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLocale = context.locale.toString();
    final currentLanguage = LanguageEntity.values.firstWhere(
          (lang) => lang.code == currentLocale,
      orElse: () => LanguageEntity.values.first,
    );

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: () => _toggleDropdown(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: widget.isCompact
              ? const .symmetric(horizontal: 12.0, vertical: 8.0)
              : const .symmetric(horizontal: 16.0, vertical: 12.0),
          decoration: BoxDecoration(
            color: _isExpanded
                ? (isDark ? const Color(0xFF1E293B) : Colors.white)
                : (isDark
                ? const Color(0xFF1E293B).withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.9)),
            borderRadius: AppRadius.medium,
            border: .all(
              color: _isExpanded
                  ? Theme.of(context).colorScheme.primary
                  : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
              width: _isExpanded ? 2.0 : 1.0,
            ),
            boxShadow: _isExpanded
                ? [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                blurRadius: 12.0,
                offset: const Offset(0.0, 4.0),
              ),
            ]
                : [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 8.0,
                offset: const Offset(0.0, 2.0),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: .min,
            children: [
              Container(
                width: widget.isCompact ? 24.0 : 32.0,
                height: widget.isCompact ? 24.0 : 32.0,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                  borderRadius: AppRadius.small,
                ),
                alignment: Alignment.center,
                child: Text(
                  _getFlagEmoji(currentLanguage.code),
                  style: TextStyle(fontSize: widget.isCompact ? 14 : 18),
                ),
              ),
              if (!widget.isCompact) ...[
                const SizedBox(width: 10.0),
                Text(
                  currentLanguage.code.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: .w600,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
              const SizedBox(width: 8.0),
              AnimatedRotation(
                turns: _isExpanded ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 20.0,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}