import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skybox/l10n/app_localizations.dart';
import '../utils/app_colors.dart';
import '../models/order_model.dart';
import '../cubits/orders_cubit.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({Key? key}) : super(key: key);

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header with Create Order button
          SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;
                return Padding(
                  padding: EdgeInsets.all(isMobile ? 16 : 32),
                  child: Flex(
                    direction: isMobile ? Axis.vertical : Axis.horizontal,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: isMobile
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Text(
                        loc.ordersPageTitle,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12, width: 12),
                      ElevatedButton.icon(
                        onPressed: () => _showCreateOrderDialog(context),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(
                          isMobile ? loc.newOrderShort : loc.newOrder,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 24,
                            vertical: isMobile ? 12 : 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Orders Table
          BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              if (state is OrdersLoading) {
                return SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                );
              }

              if (state is OrdersError) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 64,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            context.read<OrdersCubit>().loadOrders();
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(loc.retryButton),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is OrdersLoaded) {
                if (state.orders.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 64,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            loc.noOrders,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            loc.createFirstOrder,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: _OrdersTable(orders: state.orders),
                  ),
                );
              }

              return const SliverToBoxAdapter(child: SizedBox.shrink());
            },
          ),
        ],
      ),
    );
  }

  void _showCreateOrderDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CreateOrderCubit>(),
        child: BlocProvider.value(
          value: context.read<MinimumPriceCubit>(),
          child: const _CreateOrderDialog(),
        ),
      ),
    );
  }
}

// ============================================
// ORDERS TABLE
// ============================================

class _OrdersTable extends StatelessWidget {
  final List<OrderModel> orders;

  const _OrdersTable({required this.orders});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1024;
    final loc = AppLocalizations.of(context)!;
    final headingFontSize = isMobile
        ? 12.0
        : isTablet
        ? 14.0
        : 16.0;
    final dataFontSize = isMobile
        ? 12.0
        : isTablet
        ? 14.0
        : 15.0;
    final paddingAll = isMobile
        ? 12.0
        : isTablet
        ? 16.0
        : 24.0;
    final rowHeight = isMobile ? 60.0 : 72.0;

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(paddingAll),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: size.width - (paddingAll * 4)),
          child: DataTable(
            headingRowHeight: rowHeight,
            dataRowHeight: rowHeight,
            headingRowColor: MaterialStateProperty.all(
              AppColors.surface.withOpacity(0.5),
            ),
            columns: [
              _buildColumn(loc.region, headingFontSize),
              _buildColumn(loc.number, headingFontSize),
              _buildColumn(loc.participant, headingFontSize),
              _buildColumn(loc.offer, headingFontSize),
              _buildColumn(loc.remainingTime, headingFontSize),
              _buildColumn(loc.status, headingFontSize),
            ],
            rows: orders.map((order) {
              return DataRow(
                cells: [
                  _buildCell(
                    order.region,
                    dataFontSize,
                    color: AppColors.bronze,
                    bold: true,
                  ),
                  _buildCell(
                    order.number,
                    dataFontSize,
                    color: AppColors.cyanLight,
                    bold: true,
                  ),
                  _buildCell(order.fullName, dataFontSize),
                  DataCell(
                    Row(
                      children: [
                        Icon(
                          Icons.payments_rounded,
                          size: dataFontSize + 3,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatPrice(order.amount),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                            fontSize: dataFontSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DataCell(
                    order.status == OrderStatus.pending
                        ? _buildCountdown(
                            order.secondsRemaining,
                            fontSize: dataFontSize,
                          )
                        : Text(
                            '-',
                            style: TextStyle(
                              fontSize: dataFontSize,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                  ),
                  DataCell(_StatusBadge(status: order.status)),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  DataColumn _buildColumn(String label, double fontSize) {
    return DataColumn(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          fontSize: fontSize,
        ),
      ),
    );
  }

  DataCell _buildCell(
    String text,
    double fontSize, {
    Color? color,
    bool bold = false,
  }) {
    return DataCell(
      Text(
        text,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w900 : FontWeight.w400,
          color: color ?? AppColors.textPrimary,
          fontSize: fontSize,
        ),
      ),
    );
  }

  Widget _buildCountdown(int secondsRemaining, {double fontSize = 16}) {
    final duration = Duration(seconds: secondsRemaining);
    final totalHours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    final timeText =
        '${totalHours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';

    return Text(
      timeText,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: Colors.red,
      ),
    );
  }

  String _formatPrice(double price) {
    final formatter = price.toInt().toString();
    final reversed = formatter.split('').reversed.toList();
    final List<String> parts = [];

    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) parts.add(' ');
      parts.add(reversed[i]);
    }

    return '${parts.reversed.join('')} so\'m';
  }
}

// ============================================
// STATUS BADGE
// ============================================

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;
    final loc = AppLocalizations.of(context)!;
    switch (status) {
      case OrderStatus.pending:
        color = AppColors.warning;
        label = loc.statusPending;
        icon = Icons.schedule_rounded;
        break;
      case OrderStatus.confirmed:
        color = AppColors.success;
        label = loc.statusConfirmed;
        icon = Icons.check_circle_rounded;
        break;
      case OrderStatus.expired:
        color = AppColors.error;
        label = loc.statusExpired;
        icon = Icons.timer_off_rounded;
        break;
      case OrderStatus.rejected:
        color = AppColors.error;
        label = loc.statusRejected;
        icon = Icons.cancel_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// CREATE ORDER DIALOG
// ============================================

class _CreateOrderDialog extends StatefulWidget {
  const _CreateOrderDialog();

  @override
  State<_CreateOrderDialog> createState() => _CreateOrderDialogState();
}

class _CreateOrderDialogState extends State<_CreateOrderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _telegramController = TextEditingController();
  String? selectedRegion;

  // Number picker values
  String letter1 = 'A';
  int digit1 = 0;
  int digit2 = 0;
  int digit3 = 0;
  String letter2 = 'A';
  String letter3 = 'A';

  final List<String> letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
  final List<int> digits = List.generate(10, (i) => i);
  final List<String> regions = [
    'Andijon viloyati',
    'Buxoro viloyati',
    'Fargʻona viloyati',
    'Jizzax viloyati',
    'Namangan viloyati',
    'Navoiy viloyati',
    'Qashqadaryo viloyati',
    'Qoraqalpogʻiston Respublikasi',
    'Samarqand viloyati',
    'Sirdaryo viloyati',
    'Surxondaryo viloyati',
    'Xorazm viloyati',
    'Toshkent viloyati',
    'Toshkent shahri',
  ];

  @override
  void initState() {
    super.initState();
    selectedRegion = regions.first;
    // Initial load minimum price
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MinimumPriceCubit>().loadMinimumPrice(plateNumber);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _telegramController.dispose();
    context.read<MinimumPriceCubit>().reset();
    super.dispose();
  }

  String get plateNumber => '$letter1$digit1$digit2$digit3$letter2$letter3';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;
    final loc = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: EdgeInsets.all(isMobile ? 20 : 28),
        child: BlocConsumer<CreateOrderCubit, CreateOrderState>(
          listener: (context, state) {
            if (state is CreateOrderSuccess) {
              context.read<OrdersCubit>().refreshOrders();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(loc.orderCreated),
                  backgroundColor: AppColors.success,
                ),
              );
            } else if (state is CreateOrderError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is CreateOrderLoading;

            return BlocBuilder<MinimumPriceCubit, MinimumPriceState>(
              builder: (context, priceState) {
                // 🔒 Agar javon band bo'lsa, barcha inputlar disable
                final isLockerReserved =
                    priceState.errorMessage != null &&
                    priceState.errorMessage!.contains('band');

                return Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Text(
                          loc.newOrder,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Number Picker
                        Text(
                          loc.plateNumber,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildNumberPicker(),
                        const SizedBox(height: 24),

                        // Minimum Price Display
                        _buildPriceIndicator(priceState),
                        const SizedBox(height: 16),

                        // Amount Field
                        _buildTextField(
                          controller: _amountController,
                          label: loc.offerAmount,
                          hint: isLockerReserved
                              ? loc.lockerBusy
                              : loc.offerHint,
                          icon: Icons.payments_rounded,
                          keyboardType: TextInputType.number,
                          enabled: !isLockerReserved && !priceState.isLoading,
                          validator: (value) {
                            if (isLockerReserved) {
                              return loc.lockerReserved;
                            }

                            if (value == null || value.isEmpty) {
                              return loc.requiredField("Summa");
                            }

                            final amount = double.tryParse(value);
                            if (amount == null || amount <= 0) {
                              return loc.invalidAmount;
                            }

                            // Minimal narxdan yuqori bo'lishi kerak
                            if (priceState.minimumPrice != null &&
                                amount <= priceState.minimumPrice!) {
                              return loc.amountTooLow(
                                _formatPrice(priceState.minimumPrice!),
                              );
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Name Field
                        _buildTextField(
                          controller: _nameController,
                          label: loc.fullName,
                          hint: isLockerReserved
                              ? loc.lockerBusy
                              : loc.fullNameHint,
                          icon: Icons.person_rounded,
                          enabled: !isLockerReserved && !priceState.isLoading,
                          validator: (value) {
                            if (isLockerReserved) return null;
                            if (value == null || value.trim().isEmpty) {
                              return loc.requiredField("Ism familiya");
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Phone Field
                        _buildTextField(
                          controller: _phoneController,
                          label: loc.phone,
                          hint: isLockerReserved
                              ? loc.lockerBusy
                              : loc.phoneHint,
                          icon: Icons.phone_rounded,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [PhoneNumberFormatter()],
                          enabled: !isLockerReserved && !priceState.isLoading,
                          validator: (value) {
                            if (isLockerReserved) return null;
                            if (value == null || value.trim().isEmpty) {
                              return loc.requiredField("Telefon raqam");
                            }
                            final digitsOnly = value.replaceAll(
                              RegExp(r'\D'),
                              '',
                            );
                            if (digitsOnly.length != 12) {
                              return loc.invalidPhone;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Telegram Field
                        _buildTextField(
                          controller: _telegramController,
                          label: loc.telegram,
                          hint: isLockerReserved
                              ? loc.lockerBusy
                              : loc.telegramHint,
                          icon: Icons.telegram,
                          enabled: !isLockerReserved && !priceState.isLoading,
                          validator: (value) {
                            if (isLockerReserved) return null;
                            if (value == null || value.trim().isEmpty) {
                              return loc.requiredField("Telegram");
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Region Dropdown
                        _buildRegionDropdown(
                          enabled: !isLockerReserved && !priceState.isLoading,
                        ),
                        const SizedBox(height: 28),

                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isLoading
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  side: BorderSide(
                                    color: AppColors.borderMedium,
                                  ),
                                ),
                                child: Text(loc.cancel),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed:
                                    (isLoading ||
                                        isLockerReserved ||
                                        priceState.isLoading)
                                    ? null
                                    : _submitOrder,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  disabledBackgroundColor: AppColors.textMuted
                                      .withOpacity(0.3),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isLockerReserved
                                            ? loc.lockerBusy
                                            : loc.create,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildPriceIndicator(MinimumPriceState priceState) {
    final loc = AppLocalizations.of(context)!;
    if (priceState.isLoading) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              loc.checking,
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    // 🔒 JAVON BAND
    if (priceState.errorMessage != null &&
        priceState.errorMessage!.contains('band')) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.error.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_rounded, size: 20, color: AppColors.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                loc.lockerReserved,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ✅ MINIMAL NARX
    if (priceState.minimumPrice != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.success.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: AppColors.success,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                loc.minPrice(_formatPrice(priceState.minimumPrice!)),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildNumberPicker() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderMedium),
      ),
      child: Row(
        children: [
          _buildScrollPicker(
            items: letters,
            value: letter1,
            onChanged: (value) {
              setState(() => letter1 = value);
              context.read<MinimumPriceCubit>().loadMinimumPrice(plateNumber);
            },
          ),
          _buildScrollPicker(
            items: digits.map((e) => e.toString()).toList(),
            value: digit1.toString(),
            onChanged: (value) {
              setState(() => digit1 = int.parse(value));
              context.read<MinimumPriceCubit>().loadMinimumPrice(plateNumber);
            },
          ),
          _buildScrollPicker(
            items: digits.map((e) => e.toString()).toList(),
            value: digit2.toString(),
            onChanged: (value) {
              setState(() => digit2 = int.parse(value));
              context.read<MinimumPriceCubit>().loadMinimumPrice(plateNumber);
            },
          ),
          _buildScrollPicker(
            items: digits.map((e) => e.toString()).toList(),
            value: digit3.toString(),
            onChanged: (value) {
              setState(() => digit3 = int.parse(value));
              context.read<MinimumPriceCubit>().loadMinimumPrice(plateNumber);
            },
          ),
          _buildScrollPicker(
            items: letters,
            value: letter2,
            onChanged: (value) {
              setState(() => letter2 = value);
              context.read<MinimumPriceCubit>().loadMinimumPrice(plateNumber);
            },
          ),
          _buildScrollPicker(
            items: letters,
            value: letter3,
            onChanged: (value) {
              setState(() => letter3 = value);
              context.read<MinimumPriceCubit>().loadMinimumPrice(plateNumber);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScrollPicker({
    required List<String> items,
    required String value,
    required Function(String) onChanged,
  }) {
    final controller = FixedExtentScrollController(
      initialItem: items.indexOf(value),
    );

    void changeItem(bool next) {
      final currentIndex = controller.selectedItem;
      int newIndex;
      if (next) {
        newIndex = (currentIndex + 1) % items.length;
      } else {
        newIndex = (currentIndex - 1 + items.length) % items.length;
      }
      controller.jumpToItem(newIndex);
      onChanged(items[newIndex]);
    }

    return Expanded(
      child: Column(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_up, size: 28),
            onPressed: () => changeItem(true),
          ),
          Expanded(
            child: ListWheelScrollView.useDelegate(
              itemExtent: 50,
              perspective: 0.005,
              diameterRatio: 1.2,
              physics: const FixedExtentScrollPhysics(),
              controller: controller,
              onSelectedItemChanged: (index) => onChanged(items[index]),
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: items.length,
                builder: (context, index) {
                  final isSelected = items[index] == value;
                  return Center(
                    child: Text(
                      items[index],
                      style: TextStyle(
                        fontSize: isSelected ? 32 : 20,
                        fontWeight: isSelected
                            ? FontWeight.w900
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.accent
                            : AppColors.textMuted.withOpacity(0.5),
                        letterSpacing: 2,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, size: 28),
            onPressed: () => changeItem(false),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: enabled
                ? AppColors.textSecondary
                : AppColors.textMuted.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: TextStyle(
            color: enabled
                ? AppColors.textPrimary
                : AppColors.textMuted.withOpacity(0.5),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textMuted.withOpacity(enabled ? 0.7 : 0.4),
            ),
            prefixIcon: Icon(
              icon,
              color: enabled
                  ? AppColors.textMuted
                  : AppColors.textMuted.withOpacity(0.3),
            ),
            filled: true,
            fillColor: enabled
                ? AppColors.surface.withOpacity(0.5)
                : AppColors.surface.withOpacity(0.2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderMedium),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderMedium),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.borderMedium.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.accent, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegionDropdown({required bool enabled}) {
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.region,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: enabled
                ? AppColors.textSecondary
                : AppColors.textMuted.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedRegion,
          items: regions.map((region) {
            return DropdownMenuItem(
              value: region,
              child: Text(
                region,
                style: TextStyle(
                  color: enabled
                      ? AppColors.textPrimary
                      : AppColors.textMuted.withOpacity(0.5),
                ),
              ),
            );
          }).toList(),
          onChanged: enabled
              ? (value) => setState(() => selectedRegion = value)
              : null,
          validator: (value) {
            if (!enabled) return null;
            if (value == null || value.isEmpty) {
              return loc.selectRegion;
            }
            return null;
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled
                ? AppColors.surface.withOpacity(0.5)
                : AppColors.surface.withOpacity(0.2),
            prefixIcon: Icon(
              Icons.location_on_rounded,
              color: enabled
                  ? AppColors.textMuted
                  : AppColors.textMuted.withOpacity(0.3),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderMedium),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderMedium),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.borderMedium.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.accent, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  void _submitOrder() {
    if (_formKey.currentState!.validate()) {
      context.read<CreateOrderCubit>().createOrder(
        number: plateNumber,
        amount: double.parse(_amountController.text),
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        telegram: _telegramController.text.trim(),
        region: selectedRegion!,
      );
    }
  }

  String _formatPrice(double price) {
    final formatter = price.toInt().toString();
    final reversed = formatter.split('').reversed.toList();
    final List<String> parts = [];

    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) parts.add(' ');
      parts.add(reversed[i]);
    }

    return '${parts.reversed.join('')} so\'m';
  }
}

// ============================================
// PHONE NUMBER FORMATTER
// ============================================

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    String digitsOnly = text.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.isEmpty) {
      return TextEditingValue(
        text: '+998 ',
        selection: TextSelection.collapsed(offset: 5),
      );
    }

    if (!digitsOnly.startsWith('998')) {
      digitsOnly = '998$digitsOnly';
    }

    if (digitsOnly.length > 12) {
      digitsOnly = digitsOnly.substring(0, 12);
    }

    String formatted = '+998';

    if (digitsOnly.length > 3) {
      formatted +=
          ' ${digitsOnly.substring(3, digitsOnly.length > 5 ? 5 : digitsOnly.length)}';
    }

    if (digitsOnly.length > 5) {
      formatted +=
          ' ${digitsOnly.substring(5, digitsOnly.length > 8 ? 8 : digitsOnly.length)}';
    }

    if (digitsOnly.length > 8) {
      formatted +=
          '-${digitsOnly.substring(8, digitsOnly.length > 10 ? 10 : digitsOnly.length)}';
    }

    if (digitsOnly.length > 10) {
      formatted += '-${digitsOnly.substring(10)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
