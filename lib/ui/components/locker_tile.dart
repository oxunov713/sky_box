import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:skybox/l10n/app_localizations.dart';
import '../../models/locker_model.dart';
import '../../utils/app_colors.dart';

class LockerTile extends StatelessWidget {
  final LockerModel locker;
  final VoidCallback onTap;

  const LockerTile({Key? key, required this.locker, required this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isAvailable = locker.status == LockerStatus.available;
    final loc = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double height = constraints.maxHeight;

        // Responsive breakpointlar
        final bool isVerySmall = width < 120;
        final bool isSmall = width < 160;
        final bool isMedium = width < 200;

        // O'lchamlar va paddinglarni ekran o'lchamiga moslashtirish
        final double basePadding = isVerySmall
            ? 8
            : (isSmall ? 10 : (isMedium ? 12 : 16));
        final double buttonHeight = isVerySmall ? 28 : (isSmall ? 32 : 36);
        final double iconSize = isVerySmall ? 14 : (isSmall ? 16 : 18);

        return GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: locker.isPremium
                  ? AppColors.premiumGradient
                  : AppColors.cardGradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: locker.isPremium
                    ? AppColors.gold.withOpacity(0.4)
                    : AppColors.borderMedium,
                width: locker.isPremium ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(basePadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top: Status badge
                Align(
                  alignment: Alignment.centerLeft,
                  child: _buildStatusBadge(
                    isAvailable,
                    isVerySmall,
                    isSmall,
                    loc,
                  ),
                ),

                // Locker Number - Asosiy element
                Flexible(
                  child: _buildLockerNumber(
                    isVerySmall,
                    isSmall,
                    isMedium,
                    height,
                    loc,
                  ),
                ),

                // Bottom: Price yoki Button
                if (isAvailable)
                  _buildAvailableBottom(isVerySmall, isSmall, buttonHeight,loc)
                else
                  _buildOccupiedBottom(
                    isVerySmall,
                    isSmall,
                    buttonHeight,
                    iconSize,
                    loc,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(
    bool isAvailable,
    bool isVerySmall,
    bool isSmall,
    AppLocalizations loc,
  ) {
    final Color color = isAvailable ? AppColors.success : AppColors.occupied;

    final String text = isAvailable ? loc.statusAvailable : loc.statusOccupied;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isVerySmall ? 6 : (isSmall ? 8 : 10),
        vertical: isVerySmall ? 3 : (isSmall ? 4 : 5),
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isVerySmall ? 4 : 6,
            height: isVerySmall ? 4 : 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: isVerySmall ? 3 : 5),
          Text(
            text,
            style: TextStyle(
              fontSize: isVerySmall ? 9 : (isSmall ? 10 : 11),
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockerNumber(
    bool isVerySmall,
    bool isSmall,
    bool isMedium,
    double containerHeight,
    AppLocalizations loc,
  ) {
    // Container balandligiga qarab font o'lchamini hisoblash
    double getResponsiveFontSize() {
      if (containerHeight < 120) return 24;
      if (containerHeight < 140) return 28;
      if (containerHeight < 160) return 32;
      if (containerHeight < 180) return 36;
      if (containerHeight < 200) return 40;
      return 48;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Premium badge (agar premium bo'lsa)
        if (locker.isPremium) ...[
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isVerySmall ? 6 : 8,
              vertical: isVerySmall ? 2 : 3,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.25),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: AppColors.gold.withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Text(
              loc.premiumBadge,
              style: TextStyle(
                fontSize: isVerySmall ? 7 : (isSmall ? 8 : 9),
                fontWeight: FontWeight.w700,
                color: AppColors.gold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          SizedBox(height: isVerySmall ? 2 : 4),
        ],

        // Asosiy raqam
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              locker.number,
              style: TextStyle(
                fontSize: getResponsiveFontSize(),
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: locker.isPremium ? Colors.white : AppColors.textPrimary,
                shadows: locker.isPremium
                    ? [
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          offset: const Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),

        // Javon label - faqat katta o'lchamlarda ko'rsatish
        if (!isVerySmall && containerHeight > 100)
          Text(
            loc.lockerLabel,
            style: TextStyle(
              fontSize: isSmall ? 9 : 10,
              color: locker.isPremium
                  ? Colors.white.withOpacity(0.7)
                  : AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }

  Widget _buildAvailableBottom(
    bool isVerySmall,
    bool isSmall,
    double buttonHeight,
    AppLocalizations loc,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Narx - bir martalik to'lov
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _formatPriceCompact(locker.price, isVerySmall),
            style: TextStyle(
              fontSize: isVerySmall ? 11 : (isSmall ? 12 : 14),
              fontWeight: FontWeight.w700,
              color: locker.isPremium ? AppColors.gold : AppColors.accent,
            ),
          ),
        ),

        SizedBox(height: isVerySmall ? 6 : 8),

        // Button
        SizedBox(
          height: buttonHeight,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: locker.isPremium
                  ? AppColors.gold
                  : AppColors.accent,
              foregroundColor: locker.isPremium ? Colors.black : Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 8 : 12),
              minimumSize: Size(double.infinity, buttonHeight),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                loc.buyButton,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: isVerySmall ? 10 : (isSmall ? 11 : 12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOccupiedBottom(
    bool isVerySmall,
    bool isSmall,
    double buttonHeight,
    double iconSize,
    AppLocalizations loc,
  ) {
    return SizedBox(
      height: buttonHeight,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: locker.isPremium
                ? Colors.white.withOpacity(0.5)
                : AppColors.borderMedium,
          ),
          backgroundColor: locker.isPremium
              ? Colors.black.withOpacity(0.2)
              : Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 8 : 12),
          minimumSize: Size(double.infinity, buttonHeight),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.login_rounded,
              size: iconSize,
              color: locker.isPremium ? Colors.white : AppColors.textSecondary,
            ),
            SizedBox(width: isVerySmall ? 4 : 6),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  loc.enterButton,
                  style: TextStyle(
                    fontSize: isVerySmall ? 10 : (isSmall ? 11 : 12),
                    fontWeight: FontWeight.w600,
                    color: locker.isPremium
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Narxni kompakt formatlash: kichik ekranlarda "5k" ko'rinishi
  String _formatPriceCompact(double price, bool isVerySmall) {
    if (isVerySmall && price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)}k';
    }

    final formatter = NumberFormat('#,###', 'uz');
    final formatted = formatter.format(price.toInt());

    // Kichik ekranlarda so'zni qisqartirish
    if (isVerySmall) {
      return formatted;
    }

    return '$formatted so\'m';
  }
}
