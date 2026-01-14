import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/locker_cubit.dart';
import '../../cubits/storage_upgrade_cubit.dart';
import '../../services/payment_repository.dart';
import '../../services/storage_plan_service.dart';
import '../../services/supabase_api_service.dart';
import '../../utils/app_colors.dart';
import 'storage_upgrade_modal.dart';

class LockerStorageBar extends StatelessWidget {
  final String lockerId;
  final bool isMobile;

  const LockerStorageBar({
    Key? key,
    required this.lockerId,
    required this.isMobile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LockerCubit, LockerState>(
      builder: (context, state) {
        if (state is! LockerLoaded) {
          return const SizedBox.shrink();
        }

        final usedStorage = state.locker.usedGb;
        final totalStorage = state.locker.capacityGb;
        final percentage = totalStorage > 0 ? usedStorage / totalStorage : 0.0;

        return Container(
          padding: isMobile
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Xotira holati',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            fontSize: isMobile ? 12 : 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${usedStorage.toStringAsFixed(1)} GB / $totalStorage GB',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w800,
                            fontSize: isMobile ? 14 : 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildUpgradeButton(
                    context,
                    totalStorage.toDouble(),
                    isMobile,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: isMobile ? 10 : 12,
                  backgroundColor: AppColors.surface,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    percentage > 0.8 ? AppColors.error : AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${(percentage * 100).toStringAsFixed(0)}% ishlatilgan',
                    style: TextStyle(
                      fontSize: isMobile ? 11 : 13,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (percentage > 0.8)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_rounded,
                            color: AppColors.error,
                            size: 12,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Kam qoldi',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUpgradeButton(
    BuildContext context,
    double totalStorage,
    bool isMobile,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.accent, AppColors.accent.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final result = await showDialog(
              context: context,
              builder: (dialogContext) {
                // dialogContext hozirgi contextdan yuqorida, providersni ko‘radi
                return BlocBuilder<LockerCubit, LockerState>(
                  builder: (context, state) {
                    state as LockerLoaded;
                    return BlocProvider(
                      create: (_) => StorageUpgradeCubit(
                        planService: context.read<StoragePlanService>(),
                        paymentRepository: context.read<PaymentRepository>(),
                      ),
                      child: StorageUpgradeModal(
                        lockerId: state.locker.id,
                        currentCapacityGb: state.locker.usedGb.toInt(),
                      ),
                    );
                  },
                );
              },
            );

            if (result == true && context.mounted) {
              context.read<LockerCubit>().loadLocker(lockerId);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Xotira muvaffaqiyatli yangilandi!',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
          },

          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 16,
              vertical: isMobile ? 8 : 10,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.arrow_upward_rounded,
                  color: Colors.white,
                  size: isMobile ? 16 : 18,
                ),
                const SizedBox(width: 4),
                Text(
                  'Upgrade',
                  style: TextStyle(
                    fontSize: isMobile ? 13 : 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
