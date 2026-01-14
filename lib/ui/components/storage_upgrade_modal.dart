// lib/widgets/storage_modal.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;
import 'package:url_launcher/url_launcher.dart';
import '../../cubits/storage_upgrade_cubit.dart';
import '../../models/storage_plan_model.dart';
import '../../services/payment_repository.dart';

class StorageUpgradeModal extends StatefulWidget {
  final String lockerId;
  final int currentCapacityGb;


  const StorageUpgradeModal({
    Key? key,
    required this.lockerId,
    required this.currentCapacityGb,

  }) : super(key: key);

  @override
  State<StorageUpgradeModal> createState() => _StorageUpgradeModalState();
}

class _StorageUpgradeModalState extends State<StorageUpgradeModal> {
  StoragePlanModel? _selectedPlan;

  @override
  void initState() {
    super.initState();
    // Supabase dan rejalarni yuklash
    context.read<StorageUpgradeCubit>().loadPlans(
      currentLockerId: widget.lockerId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StorageUpgradeCubit, StorageUpgradeState>(
      listener: (context, state) async {
        if (state is StorageUpgradeSuccess) {
          Navigator.pop(context);
          _showSnackBar(context, state.message, true);
          // Locker ma'lumotlarini yangilash
        } else if (state is StorageUpgradeError) {
          _showSnackBar(context, state.message, false);
        } else if (state is StorageUpgradeCancelled) {
          _showSnackBar(context, 'To\'lov bekor qilindi', false);
        } else if (state is StorageUpgradePaymentProcessing) {
          // Payment URL ni ochish
          _openPaymentUrl(state.paymentUrl);
        }
      },
      builder: (context, state) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0E1A),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _buildContent(state),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF1A1F35), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5E72E4), Color(0xFF3FECF6)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.cloud_upload, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xotirani oshirish',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Yangi rejani tanlang',
                  style: TextStyle(color: Color(0xFF8B92B0), fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Color(0xFF8B92B0)),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(StorageUpgradeState state) {
    if (state is StorageUpgradeLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: Color(0xFF5E72E4)),
        ),
      );
    }

    if (state is StoragePlansLoaded) {
      return Column(
        children: [
          _buildCurrentPlanCard(state.currentPlan),
          const SizedBox(height: 24),
          _buildPlansList(state.plans, state.currentPlan),
          const SizedBox(height: 24),
          _buildUpgradeButton(state),
        ],
      );
    }

    if (state is StorageUpgradePaymentPolling) {
      return _buildPaymentPollingWidget(state);
    }

    if (state is StorageUpgradeProcessing) {
      return _buildProcessingWidget(state);
    }

    return const SizedBox.shrink();
  }

  Widget _buildCurrentPlanCard(StoragePlanModel? currentPlan) {
    if (currentPlan == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141829),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1A1F35)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF5E72E4).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.cloud_done,
              color: Color(0xFF5E72E4),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Joriy reja',
                  style: TextStyle(
                    color: Color(0xFF8B92B0),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${currentPlan.storageCapacityGb} GB',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF00D9A3).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'FAOL',
              style: TextStyle(
                color: Color(0xFF00D9A3),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlansList(
      List<StoragePlanModel> plans,
      StoragePlanModel? currentPlan,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mavjud rejalar',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        ...plans.map((plan) {
          final isCurrent = currentPlan?.storageCapacityGb == plan.storageCapacityGb;
          final isUpgrade = (currentPlan?.storageCapacityGb ?? 0) < plan.storageCapacityGb;
          final isSelected = _selectedPlan?.storageCapacityGb == plan.storageCapacityGb;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildPlanCard(
              plan: plan,
              isCurrent: isCurrent,
              isUpgrade: isUpgrade,
              isSelected: isSelected,
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildPlanCard({
    required StoragePlanModel plan,
    required bool isCurrent,
    required bool isUpgrade,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: isCurrent
          ? null
          : () {
        setState(() {
          _selectedPlan = plan;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
            colors: [
              const Color(0xFF5E72E4).withOpacity(0.2),
              const Color(0xFF3FECF6).withOpacity(0.1),
            ],
          )
              : null,
          color: isSelected ? null : const Color(0xFF141829),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF5E72E4)
                : (isCurrent ? const Color(0xFF00D9A3) : const Color(0xFF1A1F35)),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: (isSelected
                        ? const Color(0xFF5E72E4)
                        : (isCurrent
                        ? const Color(0xFF00D9A3)
                        : const Color(0xFF8B92B0)))
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    plan.icon,
                    color: isSelected
                        ? const Color(0xFF5E72E4)
                        : (isCurrent ? const Color(0xFF00D9A3) : const Color(0xFF8B92B0)),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // Plan info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${plan.storageCapacityGb} GB xotira',
                        style: const TextStyle(
                          color: Color(0xFF8B92B0),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatPrice(plan.price),
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF5E72E4)
                            : Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'so\'m',
                      style: TextStyle(
                        color: Color(0xFF8B92B0),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Status badge
            if (isCurrent || isUpgrade) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (isCurrent
                      ? const Color(0xFF00D9A3)
                      : const Color(0xFF5E72E4))
                      .withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCurrent ? Icons.check_circle : Icons.arrow_upward,
                      color: isCurrent
                          ? const Color(0xFF00D9A3)
                          : const Color(0xFF5E72E4),
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isCurrent ? 'JORIY REJA' : 'UPGRADE',
                      style: TextStyle(
                        color: isCurrent
                            ? const Color(0xFF00D9A3)
                            : const Color(0xFF5E72E4),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeButton(StoragePlansLoaded state) {
    final isProcessing = state is StorageUpgradePaymentProcessing ||
        state is StorageUpgradePaymentPolling;

    if (isProcessing) {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () => context.read<StorageUpgradeCubit>().cancelPayment(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF5252),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.close, size: 20),
              SizedBox(width: 8),
              Text(
                'To\'lovni bekor qilish',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _selectedPlan == null
            ? null
            : () => _handleUpgrade(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF5E72E4),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF1A1F35),
          disabledForegroundColor: const Color(0xFF8B92B0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment, size: 20),
            SizedBox(width: 8),
            Text(
              'To\'lovga o\'tish',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentPollingWidget(StorageUpgradePaymentPolling state) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF5E72E4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF5E72E4)),
            ),
            child: Column(
              children: [
                const SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Color(0xFF5E72E4),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _getStatusMessage(state.currentStatus),
                  style: const TextStyle(
                    color: Color(0xFF5E72E4),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'To\'lovni amalga oshiring va sahifaga qayting',
                  style: TextStyle(
                    color: Color(0xFF8B92B0),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => context.read<StorageUpgradeCubit>().cancelPayment(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5252),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.close, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Bekor qilish',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingWidget(StorageUpgradeProcessing state) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF5E72E4).withOpacity(0.2),
                  const Color(0xFF3FECF6).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload,
                  color: Color(0xFF5E72E4),
                  size: 60,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Xotira yangilanmoqda...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${state.selectedPlan.storageCapacityGb} GB',
                  style: const TextStyle(
                    color: Color(0xFF5E72E4),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: state.progress,
                  backgroundColor: const Color(0xFF1A1F35),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF5E72E4),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${(state.progress * 100).toInt()}%',
                  style: const TextStyle(
                    color: Color(0xFF8B92B0),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleUpgrade(BuildContext context) {
    if (_selectedPlan == null) return;

    context.read<StorageUpgradeCubit>().upgradePlanWithPayment(
      lockerId: widget.lockerId,
      plan: _selectedPlan!,

    );
  }

  Future<void> _openPaymentUrl(String url) async {
    try {
      print('🌐 Opening payment URL: $url');
      final uri = Uri.parse(url);

      // ============================================
      // WEB PLATFORM
      // ============================================
      if (kIsWeb) {
        final userAgent = html.window.navigator.userAgent.toLowerCase();
        final isIOS = userAgent.contains('iphone') ||
            userAgent.contains('ipad') ||
            userAgent.contains('ipod');
        final isSafari = userAgent.contains('safari') && !userAgent.contains('chrome');

        print('📱 Device: ${isIOS ? "iOS" : "Desktop/Android"}');
        print('🌐 Browser: ${isSafari ? "Safari" : "Chrome/Firefox/Other"}');

        if (isIOS || isSafari) {
          // Safari yoki iOS Safari uchun
          html.window.location.assign(url);
          print('✅ iOS/Safari: Redirecting with location.assign()');
        } else {
          // Desktop browserlar uchun
          final newWindow = html.window.open(url, '_blank');

          if (newWindow.closed == true) {
            print('⚠️ Popup blocked, using location.assign()');
            html.window.location.assign(url);
          } else {
            print('✅ Desktop: Opened in new tab');
          }
        }
        return;
      }

      // ============================================
      // MOBILE APP
      // ============================================
      final canOpen = await canLaunchUrl(uri);

      if (!canOpen) {
        print('❌ Cannot launch URL');
        if (mounted) {
          _showSnackBar(context, 'To\'lov sahifasini ochib bo\'lmadi', false);
        }
        return;
      }

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        print('✅ Mobile App: URL opened in external browser');
      } else {
        print('❌ Failed to launch URL');
        if (mounted) {
          _showSnackBar(context, 'To\'lov sahifasini ochib bo\'lmadi', false);
        }
      }

    } catch (e, stackTrace) {
      print('❌ Open URL error: $e');
      print('Stack: $stackTrace');
      if (mounted) {
        _showSnackBar(context, 'Xatolik yuz berdi', false);
      }
    }
  }


  void _showSnackBar(BuildContext context, String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess
            ? const Color(0xFF00D9A3)
            : const Color(0xFFFF5252),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    return NumberFormat('#,###', 'uz_UZ').format(price).replaceAll(',', ' ');
  }

  String _getStatusMessage(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return 'To\'lov kutilmoqda...';
      case PaymentStatus.processing:
        return 'To\'lov qayta ishlanmoqda...';
      case PaymentStatus.completed:
        return 'To\'lov muvaffaqiyatli!';
      case PaymentStatus.failed:
        return 'To\'lov muvaffaqiyatsiz';
      case PaymentStatus.cancelled:
        return 'To\'lov bekor qilindi';
    }
  }
}