import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/locker_model.dart';
import '../services/supabase_api_service.dart';
import '../utils/app_colors.dart';

class LockerAccessModal extends StatefulWidget {
  final LockerModel locker;

  const LockerAccessModal({Key? key, required this.locker}) : super(key: key);

  @override
  State<LockerAccessModal> createState() => _LockerAccessModalState();
}

class _LockerAccessModalState extends State<LockerAccessModal> {
  final _passwordController = TextEditingController();
  final _apiService = SupabaseApiService(Supabase.instance.client);
  bool _isLoading = false;
  String? _errorMessage;
  bool _isBlocked = false;
  DateTime? _blockedUntil;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderLight, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme, isMobile),
              SizedBox(height: isMobile ? 20 : 24),
              _buildLockerInfo(theme, isMobile),
              SizedBox(height: isMobile ? 20 : 24),

              // Agar bloklangan bo'lsa, parol kiritishni disable qilish
              _buildPasswordField(theme, isMobile),

              if (_errorMessage != null) _buildErrorText(theme, isMobile),

              SizedBox(height: isMobile ? 20 : 24),
              _buildAccessButton(theme, isMobile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isMobile) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 8 : 10),
          decoration: BoxDecoration(
            color: _isBlocked
                ? AppColors.error.withOpacity(0.15)
                : AppColors.accent.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _isBlocked ? Icons.block_rounded : Icons.lock_open_rounded,
            color: _isBlocked ? AppColors.error : AppColors.accent,
            size: isMobile ? 20 : 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isBlocked ? "Kirish bloklangan" : "Javon kirish",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontSize: isMobile ? 18 : 20,
                ),
              ),
              Text(
                _isBlocked
                    ? "Kutib turing..."
                    : "Parolingizni kiriting",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: isMobile ? 12 : 13,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(Icons.close_rounded, size: isMobile ? 20 : 24),
          onPressed: () => Navigator.of(context).pop(),
          color: AppColors.textMuted,
        ),
      ],
    );
  }

  Widget _buildLockerInfo(ThemeData theme, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 10 : 12,
              vertical: isMobile ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: widget.locker.isPremium
                  ? AppColors.gold.withOpacity(0.15)
                  : AppColors.accent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.locker.number,
              style: TextStyle(
                fontSize: isMobile ? 16 : 20,
                fontWeight: FontWeight.w900,
                color: widget.locker.isPremium ? AppColors.gold : AppColors.accent,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.locker.ownerName ?? 'Band javon',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
                Text(
                  '${widget.locker.capacityGb} GB',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: isMobile ? 11 : 12,
                  ),
                ),
              ],
            ),
          ),
          if (widget.locker.isPremium)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 6 : 8,
                vertical: isMobile ? 3 : 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.gold.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: AppColors.gold, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    'Premium',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(ThemeData theme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Parol",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontSize: isMobile ? 14 : 15,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _passwordController,
          obscureText: true,
          enabled: !_isBlocked && !_isLoading, // Bloklangan bo'lsa disable
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: isMobile ? 14 : 16,
          ),
          decoration: InputDecoration(
            hintText: _isBlocked
                ? "Bloklangan..."
                : "Javon parolini kiriting",
            prefixIcon: Icon(
              _isBlocked ? Icons.block_rounded : Icons.lock_outline_rounded,
              color: _isBlocked ? AppColors.error : AppColors.textMuted,
              size: isMobile ? 18 : 20,
            ),
            hintStyle: TextStyle(
              color: AppColors.textMuted,
              fontSize: isMobile ? 13 : 14,
            ),
            filled: true,
            fillColor: _isBlocked
                ? AppColors.error.withOpacity(0.05)
                : AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _isBlocked ? AppColors.error : AppColors.borderLight,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _isBlocked ? AppColors.error : AppColors.borderLight,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.error.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.accent, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 16,
              vertical: isMobile ? 12 : 14,
            ),
          ),
          onChanged: (value) {
            if (_errorMessage != null && !_isBlocked) {
              setState(() => _errorMessage = null);
            }
          },
          onFieldSubmitted: (_) {
            if (!_isBlocked) _handleAccess();
          },
        ),
      ],
    );
  }

  Widget _buildErrorText(ThemeData theme, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 10 : 12),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.error.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              _isBlocked ? Icons.timer_rounded : Icons.error_outline_rounded,
              color: AppColors.error,
              size: isMobile ? 14 : 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.error,
                  fontSize: isMobile ? 12 : 13,
                  fontWeight: _isBlocked ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessButton(ThemeData theme, bool isMobile) {
    return SizedBox(
      width: double.infinity,
      height: isMobile ? 48 : 52,
      child: ElevatedButton(
        onPressed: (_isLoading || _isBlocked) ? null : _handleAccess,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isBlocked
              ? AppColors.error.withOpacity(0.5)
              : AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          disabledBackgroundColor: _isBlocked
              ? AppColors.error.withOpacity(0.3)
              : AppColors.accent.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? SizedBox(
          height: isMobile ? 18 : 20,
          width: isMobile ? 18 : 20,
          child: const CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isBlocked ? Icons.block_rounded : Icons.arrow_forward_rounded,
              size: isMobile ? 18 : 20,
            ),
            const SizedBox(width: 8),
            Text(
              _isBlocked ? "Bloklangan" : "Javonga kirish",
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAccess() async {
    if (_passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Parolni kiriting');
      return;
    }

    if (_isBlocked) {
      setState(() => _errorMessage = 'Siz bloklangansiz. Kutib turing.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.verifyLockerPassword(
        widget.locker.id,
        _passwordController.text,
      );

      if (!mounted) return;

      // ✅ To'g'ri parol
      if (result['success'] == true) {
        Navigator.of(context).pop();
        context.go('/locker/${widget.locker.id}');
        return;
      }

      // 🚫 Bloklangan
      if (result['locked'] == true) {
        setState(() {
          _isLoading = false;
          _isBlocked = true;
          _errorMessage = result['message'] ?? 'Javon bloklangan';

          // Blocked until vaqtini parse qilish
          if (result['blocked_until'] != null) {
            try {
              _blockedUntil = DateTime.parse(result['blocked_until']);
            } catch (e) {
              print('⚠️ Failed to parse blocked_until: $e');
            }
          }
        });
        return;
      }

      // ❌ Noto'g'ri parol
      final attemptsLeft = result['attempts_left'] ?? 0;
      setState(() {
        _isLoading = false;
        _errorMessage = attemptsLeft > 0
            ? 'Noto\'g\'ri parol. $attemptsLeft ta urinish qoldi.'
            : 'Barcha urinishlar tugadi. 60 daqiqa kutishingiz kerak.';

        if (attemptsLeft == 0) {
          _isBlocked = true;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Xatolik: ${e.toString()}';
      });
    }
  }
}